import 'dart:math' as math;
import '../../../../core/utils/date_formatter.dart';
import '../../../health/domain/entities/sleep_session.dart';
import '../../../workouts/domain/entities/workout_enums.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../entities/exercise_progress.dart';
import '../entities/readiness_acwr.dart';
import 'sleep_analytics_calculator.dart';

class ReadinessAcwrCalculator {
  static const int minWorkoutsForAcwr = 3;
  static const double minChronicLoadForAcwr = 8.0;
  static const double defaultRestingHr = 62.0;
  static const double defaultMaxHr = 190.0;

  static const String methodologyText =
      '• Готовність до навантаження (Readiness Score 0–100%): поєднує якість і борг сну за останні 3 ночі, відхилення нічного пульсу від вашої 14–30-денної норми та залишкову втому від тренувань і високих кроків за останні 48 годин.\n'
      '• Контроль темпу прогресії (ACWR — Acute:Chronic Workload Ratio, зчеплена модель Тіма Габбетта): порівнює гостре навантаження за 7 днів із хронічним середнім за 28 днів. Діапазон 0.8–1.3 є орієнтовним коридором помірного нарощування навантаження.\n'
      '• Застереження: показники готовності та ACWR мають інформаційний характер, не є медичною оцінкою і не гарантують відсутності ризику перевантаження або травмування. У процесі реабілітації орієнтуйтеся на самопочуття та рекомендації лікаря чи реабілітолога.';

  static ReadinessAcwrAnalytics analyze({
    required List<WorkoutSession> workouts,
    required List<SleepSession> sleepSessions,
    required Map<DateTime, int> stepsByDay,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);

    // 1. Групуємо сон і визначаємо особисту норму нічного пульсу (RHR / baseline)
    final nightByDay = SleepAnalyticsCalculator.groupNightSessionsByDay(sleepSessions);
    final baselineNightHr = SleepAnalyticsCalculator.computeBaselineNightHr(nightByDay.values);

    // 2. Агрегуємо тренувальне навантаження по днях за останні 56 днів (для ковзного вікна 28+28)
    final Map<DateTime, List<WorkoutSession>> workoutsByDay = {};
    final Map<DateTime, double> loadByDay = {};

    for (final w in workouts) {
      final day = DateTime(w.date.year, w.date.month, w.date.day);
      if (day.isAfter(today)) continue;
      workoutsByDay.putIfAbsent(day, () => []).add(w);
      final load = computeSessionLoad(w, baselineNightHr: baselineNightHr);
      loadByDay[day] = (loadByDay[day] ?? 0.0) + load;
    }

    // 3. Будуємо 28-денну таймлайн-криву ACWR (день за днем)
    final List<DailyAcwrPoint> timeline28d = [];
    for (int offset = 27; offset >= 0; offset--) {
      final d = today.subtract(Duration(days: offset));

      double acuteSum = 0.0;
      for (int i = 0; i < 7; i++) {
        acuteSum += loadByDay[d.subtract(Duration(days: i))] ?? 0.0;
      }
      final double acuteAvg = acuteSum / 7.0;

      double chronicSum = 0.0;
      int workoutsIn28d = 0;
      for (int i = 0; i < 28; i++) {
        final cur = d.subtract(Duration(days: i));
        chronicSum += loadByDay[cur] ?? 0.0;
        workoutsIn28d += workoutsByDay[cur]?.length ?? 0;
      }
      final double chronicAvg = chronicSum / 28.0;

      double? acwr;
      if (workoutsIn28d >= minWorkoutsForAcwr && chronicAvg >= minChronicLoadForAcwr) {
        acwr = ((acuteAvg / chronicAvg) * 100).round() / 100.0;
      }

      final dayWorkouts = workoutsByDay[d] ?? const [];
      timeline28d.add(
        DailyAcwrPoint(
          date: d,
          dayLoad: _round1(loadByDay[d] ?? 0.0),
          acuteLoad7d: _round1(acuteAvg),
          chronicLoad28d: _round1(chronicAvg),
          acwr: acwr,
          workoutsCount: dayWorkouts.length,
          workoutTitles: dayWorkouts.map((w) => w.title).toList(),
        ),
      );
    }

    final DailyAcwrPoint latestPoint = timeline28d.last;
    final AcwrZone acwrZone = classifyAcwrZone(latestPoint.acwr);

    int workoutsLast7Days = 0;
    for (int i = 0; i < 7; i++) {
      workoutsLast7Days += workoutsByDay[today.subtract(Duration(days: i))]?.length ?? 0;
    }
    int workoutsLast28Days = 0;
    for (int i = 0; i < 28; i++) {
      workoutsLast28Days += workoutsByDay[today.subtract(Duration(days: i))]?.length ?? 0;
    }

    // 4. Розраховуємо індекс Готовності (Readiness) на сьогодні
    final readiness = _computeReadiness(
      today: today,
      nightByDay: nightByDay,
      baselineNightHr: baselineNightHr,
      loadByDay: loadByDay,
      workoutsByDay: workoutsByDay,
      stepsByDay: stepsByDay,
      currentAcwr: latestPoint.acwr,
      acwrZone: acwrZone,
    );

    // 5. Формуємо практичні висновки
    final insights = _buildInsights(
      readiness: readiness,
      acute7d: latestPoint.acuteLoad7d,
      chronic28d: latestPoint.chronicLoad28d,
      acwr: latestPoint.acwr,
      zone: acwrZone,
      workoutsLast7Days: workoutsLast7Days,
      workoutsLast28Days: workoutsLast28Days,
    );

    return ReadinessAcwrAnalytics(
      readiness: readiness,
      currentAcute7d: latestPoint.acuteLoad7d,
      currentChronic28d: latestPoint.chronicLoad28d,
      currentAcwr: latestPoint.acwr,
      acwrZone: acwrZone,
      timeline28d: timeline28d,
      workoutsLast7Days: workoutsLast7Days,
      workoutsLast28Days: workoutsLast28Days,
      insights: insights,
    );
  }

  /// Оцінює тренувальне навантаження однієї сесії в умовних одиницях (AU = Інтенсивність × Тривалість)
  static double computeSessionLoad(
    WorkoutSession session, {
    double? baselineNightHr,
  }) {
    final int durMin = _resolveDurationMinutes(session);
    final double intensity;

    if (session.avgHeartRate != null && session.avgHeartRate! > 40) {
      final double rhr = baselineNightHr ?? defaultRestingHr;
      final double denom = math.max(40.0, defaultMaxHr - rhr);
      final double hrr = ((session.avgHeartRate! - rhr) / denom).clamp(0.12, 1.0);
      intensity = 1.5 + hrr * 8.5;
    } else if (session.caloriesBurned != null && session.caloriesBurned! > 0) {
      final double kcalPerMin = session.caloriesBurned! / durMin;
      intensity = (1.5 + (kcalPerMin / 12.0) * 7.5).clamp(2.0, 9.5);
    } else {
      switch (session) {
        case StrengthWorkoutSession s:
          final int workingSets = s.exercises.fold<int>(
            0,
            (sum, ex) =>
                sum +
                ex.sets.where((set) => set.category == SetCategory.working && set.reps > 0).length,
          );
          intensity = (4.2 + workingSets * 0.16).clamp(3.0, 8.2);
        case CardioWorkoutSession c:
          final double speedKmPerHour =
              durMin > 0 ? (c.distanceInKm / (durMin / 60.0)) : 0.0;
          intensity = (4.8 + (speedKmPerHour / 12.0) * 3.0).clamp(4.0, 8.8);
        case StretchingWorkoutSession _:
          intensity = 2.2;
      }
    }

    return intensity * durMin;
  }

  static int _resolveDurationMinutes(WorkoutSession session) {
    final explicit = session.sessionDurationMinutes;
    if (explicit != null && explicit > 0) {
      return explicit.clamp(10, 180);
    }
    if (session is StrengthWorkoutSession) {
      final int totalSets = session.exercises.fold<int>(0, (sum, ex) => sum + ex.sets.length);
      return math.max(20, totalSets * 3).clamp(20, 120);
    }
    return 45;
  }

  static AcwrZone classifyAcwrZone(double? acwr) {
    if (acwr == null) return AcwrZone.insufficientData;
    if (acwr < 0.8) return AcwrZone.underload;
    if (acwr <= 1.3) return AcwrZone.sweetSpot;
    if (acwr <= 1.5) return AcwrZone.caution;
    return AcwrZone.highRisk;
  }

  static ReadinessSummary _computeReadiness({
    required DateTime today,
    required Map<DateTime, SleepSession> nightByDay,
    required double? baselineNightHr,
    required Map<DateTime, double> loadByDay,
    required Map<DateTime, List<WorkoutSession>> workoutsByDay,
    required Map<DateTime, int> stepsByDay,
    required double? currentAcwr,
    required AcwrZone acwrZone,
  }) {
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    // Останній доступний сон: сьогоднішня ніч або вчорашня (якщо сьогодні ще не синхронізовано)
    final SleepSession? latestSleep = nightByDay[today] ?? nightByDay[yesterday];
    final DateTime? latestSleepDay =
        nightByDay[today] != null ? today : (nightByDay[yesterday] != null ? yesterday : null);

    int? latestSleepScore;
    int? latestNightHr;
    double? nightHrDelta;

    if (latestSleep != null) {
      final int? refBed = nightByDay.isNotEmpty
          ? (nightByDay.values
                      .map((s) => SleepAnalyticsCalculator.minutesFromMidnight(s.startTime))
                      .reduce((a, b) => a + b) /
                  nightByDay.length)
              .round()
          : null;

      final evaluated = SleepAnalyticsCalculator.evaluateSingleNight(
        session: latestSleep,
        explicitDay: latestSleepDay,
        referenceBedtimeMinutes: refBed,
        baselineNightHr: baselineNightHr,
      );
      latestSleepScore = evaluated.breakdown.totalScore;
      latestNightHr = latestSleep.avgHeartRate;
      if (latestNightHr != null && baselineNightHr != null) {
        nightHrDelta = latestNightHr - baselineNightHr;
      }
    }

    // Борг сну за останні 3 ночі (дефіцит відносно 7 год = 420 хв)
    int sleepDebtMinutes = 0;
    for (int i = 0; i < 3; i++) {
      final night = nightByDay[today.subtract(Duration(days: i))];
      if (night != null && night.asleepDuration.inMinutes < 420) {
        sleepDebtMinutes += 420 - night.asleepDuration.inMinutes;
      }
    }

    // Навантаження за останні 48 годин (вчора + сьогодні з вагою 1.0, позавчора 0.5)
    final double loadToday = loadByDay[today] ?? 0.0;
    final double loadYesterday = loadByDay[yesterday] ?? 0.0;
    final double loadTwoDaysAgo = loadByDay[twoDaysAgo] ?? 0.0;
    final double recentLoad48h = _round1(loadToday + loadYesterday);
    final double weightedFatigueLoad = loadToday + loadYesterday + loadTwoDaysAgo * 0.5;

    final int yesterdaySteps = _stepsFor(stepsByDay, yesterday);
    final int todaySteps = _stepsFor(stepsByDay, today);
    final List<String> yesterdayWorkouts =
        (workoutsByDay[yesterday] ?? const []).map((w) => w.title).toList();

    final bool hasAnyWorkoutHistory = loadByDay.isNotEmpty;
    if (latestSleep == null && !hasAnyWorkoutHistory && yesterdaySteps == 0 && todaySteps == 0) {
      return const ReadinessSummary(
        score: null,
        level: null,
        sleepDebtMinutes: 0,
        recentLoad48h: 0,
        yesterdaySteps: 0,
        yesterdayWorkouts: [],
        recommendationTitle: 'Немає даних для оцінки готовності',
        recommendationBody:
            'Підключіть дані сну в розділі «Здоров\'я» (або увімкніть демо-режим) та додайте тренування, щоб система оцінила ресурс організму.',
        factors: [],
      );
    }

    // Розрахунок балу готовності (0..100)
    double scoreRaw;
    if (latestSleepScore != null) {
      scoreRaw = latestSleepScore * 0.85 + 14.0;
    } else {
      // Fallback без даних сну (лише за тренувальною втомою)
      scoreRaw = 82.0;
    }

    // 1. Корекція по 3-денному боргу сну
    if (sleepDebtMinutes > 0) {
      final debtPenalty = (sleepDebtMinutes / 18.0).clamp(0.0, 14.0);
      scoreRaw -= debtPenalty;
    }

    // 2. Корекція по нічному пульсу відносно особистої бази
    if (nightHrDelta != null) {
      if (nightHrDelta <= -2.0) {
        scoreRaw += 5.0;
      } else if (nightHrDelta < 2.0) {
        scoreRaw += 2.0;
      } else if (nightHrDelta < 4.0) {
        scoreRaw -= 6.0;
      } else if (nightHrDelta < 7.0) {
        scoreRaw -= 14.0;
      } else {
        scoreRaw -= 22.0;
      }
    }

    // 3. Корекція по втомі за останні 48 год
    if (weightedFatigueLoad <= 180) {
      scoreRaw += 4.0;
    } else if (weightedFatigueLoad <= 380) {
      scoreRaw -= 2.0;
    } else if (weightedFatigueLoad <= 620) {
      scoreRaw -= 9.0;
    } else {
      scoreRaw -= 16.0;
    }

    if (yesterdaySteps >= 12000) {
      scoreRaw -= 4.0;
    }

    if (acwrZone == AcwrZone.highRisk) {
      scoreRaw -= 8.0;
    } else if (acwrZone == AcwrZone.caution) {
      scoreRaw -= 4.0;
    }

    final int finalScore = scoreRaw.round().clamp(10, 100);
    final ReadinessLevel level = finalScore >= 75
        ? ReadinessLevel.high
        : (finalScore >= 45 ? ReadinessLevel.moderate : ReadinessLevel.low);

    // Побудова пояснювальних факторів
    final List<ReadinessFactor> factors = [];

    if (latestSleep != null && latestSleepScore != null) {
      final durText = DateFormatter.formatDuration(latestSleep.asleepDuration);
      final sleepStatus = (latestSleepScore >= 78 && sleepDebtMinutes <= 45)
          ? ReadinessFactorStatus.good
          : (latestSleepScore >= 60 && sleepDebtMinutes <= 120
              ? ReadinessFactorStatus.neutral
              : ReadinessFactorStatus.warning);
      factors.add(
        ReadinessFactor(
          title: 'Сон',
          valueText: '$durText ($latestSleepScore/100)',
          detailText: sleepDebtMinutes > 45
              ? 'Накопичений недосип за 3 ночі: $sleepDebtMinutes хв'
              : 'Достатня база відновлення сну',
          status: sleepStatus,
        ),
      );
    } else {
      factors.add(
        const ReadinessFactor(
          title: 'Сон',
          valueText: 'Немає даних',
          detailText: 'Оцінено лише за навантаженням — синхронізуйте сон у «Здоров\'я»',
          status: ReadinessFactorStatus.neutral,
        ),
      );
    }

    if (latestNightHr != null) {
      final String deltaStr = nightHrDelta != null
          ? '${nightHrDelta >= 0 ? '+' : ''}${nightHrDelta.toStringAsFixed(1)} bpm від норми'
          : 'Базова норма формується (потрібно 3+ ночі)';
      final hrStatus = nightHrDelta == null
          ? ReadinessFactorStatus.neutral
          : (nightHrDelta >= 3.5
              ? ReadinessFactorStatus.warning
              : (nightHrDelta <= 1.5 ? ReadinessFactorStatus.good : ReadinessFactorStatus.neutral));
      factors.add(
        ReadinessFactor(
          title: 'Нічний пульс',
          valueText: '$latestNightHr bpm',
          detailText: deltaStr,
          status: hrStatus,
        ),
      );
    }

    final loadStatus = weightedFatigueLoad <= 380
        ? ReadinessFactorStatus.good
        : (weightedFatigueLoad <= 620
            ? ReadinessFactorStatus.neutral
            : ReadinessFactorStatus.warning);
    factors.add(
      ReadinessFactor(
        title: 'Навантаження (48 год)',
        valueText: recentLoad48h > 0 ? '${recentLoad48h.round()} AU' : 'Відпочинок',
        detailText: yesterdayWorkouts.isNotEmpty
            ? 'Вчора: ${yesterdayWorkouts.join(', ')}'
            : (yesterdaySteps > 0 ? 'Вчора пройдено $yesterdaySteps кроків' : 'Без важких сесій за 48 год'),
        status: loadStatus,
      ),
    );

    final (recTitle, recBody) = _buildRecommendation(
      level: level,
      score: finalScore,
      acwrZone: acwrZone,
      currentAcwr: currentAcwr,
      nightHrDelta: nightHrDelta,
      sleepDebtMinutes: sleepDebtMinutes,
      hasSleep: latestSleep != null,
    );

    return ReadinessSummary(
      score: finalScore,
      level: level,
      latestSleepScore: latestSleepScore,
      latestSleepDuration: latestSleep?.asleepDuration,
      sleepDebtMinutes: sleepDebtMinutes,
      latestNightHr: latestNightHr,
      baselineNightHr: baselineNightHr,
      nightHrDelta: nightHrDelta,
      recentLoad48h: recentLoad48h,
      yesterdaySteps: yesterdaySteps,
      yesterdayWorkouts: yesterdayWorkouts,
      recommendationTitle: recTitle,
      recommendationBody: recBody,
      factors: factors,
    );
  }

  static (String, String) _buildRecommendation({
    required ReadinessLevel level,
    required int score,
    required AcwrZone acwrZone,
    required double? currentAcwr,
    required double? nightHrDelta,
    required int sleepDebtMinutes,
    required bool hasSleep,
  }) {
    if (level == ReadinessLevel.high && acwrZone != AcwrZone.highRisk) {
      return (
        'Можна планувати основне тренування',
        hasSleep
            ? 'Готовність $score%: сон і нічний пульс стабільні, запас відновлення достатній для силового або кардіо заняття за планом.'
            : 'Орієнтовна готовність $score% за навантаженням: м\'язи не перевантажені. Підключіть сон для точнішої оцінки ЦНС.',
      );
    }

    if (level == ReadinessLevel.high && acwrZone == AcwrZone.highRisk) {
      return (
        'Свіжість є, але темп тижня зависокий (ACWR ${currentAcwr?.toStringAsFixed(2)})',
        'Самопочуття сьогодні добре, однак сумарне навантаження за останні 7 днів різко випередило 28-денну базу. Краще знизити обсяг на 20%, щоб уникнути перевантаження зв\'язок.',
      );
    }

    if (level == ReadinessLevel.moderate) {
      final List<String> reasons = [];
      if (sleepDebtMinutes > 60) reasons.add('накопичений недосип ($sleepDebtMinutes хв)');
      if (nightHrDelta != null && nightHrDelta >= 3.0) reasons.add('підвищений нічний пульс');
      if (reasons.isEmpty) reasons.add('залишкова втома після попередніх занять');
      return (
        'Помірне навантаження або -20% обсягу',
        'Готовність $score% (${reasons.join(', ')}). Найкраще підійде технічна робота з помірною вагою, легке кардіо або мобільність без відмовних підходів.',
      );
    }

    return (
      'Пріоритет — відновлення та розвантаження',
      'Готовність знижена до $score%. Організм сигналізує про втому чи стрес. Замініть важке тренування на розтяжку, дихальні практики, спокійну прогулянку або день відпочинку.',
    );
  }

  static List<ExerciseInsight> _buildInsights({
    required ReadinessSummary readiness,
    required double acute7d,
    required double chronic28d,
    required double? acwr,
    required AcwrZone zone,
    required int workoutsLast7Days,
    required int workoutsLast28Days,
  }) {
    final List<ExerciseInsight> list = [];

    if (acwr == null) {
      list.add(
        ExerciseInsight(
          title: 'Формується 28-денна база ACWR',
          description:
              'За останні 28 днів зафіксовано $workoutsLast28Days тренувань (для стабільного розрахунку потрібно мінімум $minWorkoutsForAcwr тренування). Продовжуйте фіксувати силові, кардіо або розтяжку.',
          severity: ExerciseInsightSeverity.info,
        ),
      );
    } else {
      switch (zone) {
        case AcwrZone.sweetSpot:
          list.add(
            ExerciseInsight(
              title: 'Оптимальний темп прогресу (ACWR ${acwr.toStringAsFixed(2)})',
              description:
                  'Гостре 7-денне навантаження (${acute7d.toStringAsFixed(0)} AU/день) узгоджується з 28-денною базою (${chronic28d.toStringAsFixed(0)} AU/день). Це орієнтовний коридор 0.8–1.3 помірного нарощування навантаження (показник має інформаційний характер і не гарантує відсутності травм).',
              severity: ExerciseInsightSeverity.good,
            ),
          );
        case AcwrZone.underload:
          list.add(
            ExerciseInsight(
              title: 'Низький тижневий темп (ACWR ${acwr.toStringAsFixed(2)})',
              description:
                  'За останні 7 днів виконано $workoutsLast7Days тренувань (${acute7d.toStringAsFixed(0)} AU/день проти бази ${chronic28d.toStringAsFixed(0)} AU/день). Якщо це не плановий розвантажувальний тиждень, можна поступово повернутися до 2–3 помірних занять.',
              severity: ExerciseInsightSeverity.info,
            ),
          );
        case AcwrZone.caution:
          list.add(
            ExerciseInsight(
              title: 'Прискорений набір навантаження (ACWR ${acwr.toStringAsFixed(2)})',
              description:
                  'Тижневе навантаження на ${((acwr - 1.0) * 100).round()}% вище за вашу місячну норму. Не додавайте вагу та інтенсивність найближчі 3–5 днів, щоб адаптація суглобів і зв\'язок встигала за м\'язами.',
              severity: ExerciseInsightSeverity.warning,
            ),
          );
        case AcwrZone.highRisk:
          list.add(
            ExerciseInsight(
              title: 'Різкий стрибок навантаження (ACWR ${acwr.toStringAsFixed(2)} > 1.5)',
              description:
                  'Гостре навантаження за 7 днів (${acute7d.toStringAsFixed(0)} AU/день) перевищує 28-денну базу (${chronic28d.toStringAsFixed(0)} AU/день) у ${acwr.toStringAsFixed(2)} раза. Це зона підвищеного темпу навантаження — варто запланувати 1–2 дні легкого відновлення та орієнтуватися на самопочуття і рекомендації фахівця.',
              severity: ExerciseInsightSeverity.warning,
            ),
          );
        case AcwrZone.insufficientData:
          break;
      }
    }

    if (readiness.nightHrDelta != null && readiness.nightHrDelta! >= 4.0) {
      list.add(
        ExerciseInsight(
          title: 'Підвищений нічний пульс (+${readiness.nightHrDelta!.toStringAsFixed(1)} bpm)',
          description:
              'Останній нічний пульс (${readiness.latestNightHr} bpm) помітно вищий за вашу базову норму (${readiness.baselineNightHr!.round()} bpm). Це ранній маркер накопиченого стресу, недосипу або початку нездужання.',
          severity: ExerciseInsightSeverity.warning,
        ),
      );
    }

    return list;
  }

  static int _stepsFor(Map<DateTime, int> map, DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    for (final entry in map.entries) {
      final k = DateTime(entry.key.year, entry.key.month, entry.key.day);
      if (k == target) return entry.value;
    }
    return 0;
  }

  static double _round1(double v) => (v * 10).round() / 10.0;
}
