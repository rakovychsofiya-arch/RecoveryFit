import 'dart:math' as math;
import '../../../health/domain/entities/sleep_session.dart';
import '../entities/sleep_analytics.dart';

class SleepAnalyticsCalculator {
  static const String methodologyNote =
      'Оцінка (0–100) базується на 4 наукових критеріях: '
      '1) Тривалість (оптимум 7.5–9 год); '
      '2) Архітектура стадій — Глибокий сон (15–20% для фізичного відновлення м\'язів) та REM (20–25% для відновлення нервової системи); '
      '3) Ефективність (частка часу без нічних пробуджень, норма ≥ 90%); '
      '4) Стабільність часу засинання (відхилення ±30 хв від вашого середнього графіка) та поправка по нічному пульсу відносно вашої особистої 14–30-денної норми. '
      'Якщо фази сну не передались, формула автоматично перераховує бали лише за доступними метриками.';

  /// Визначає "ніч" за датою пробудження (наприклад, сон з 23:30 04.12 по 07:15 05.12 належить 05.12).
  /// Для сну, що закінчився до 18:00, це його день закінчення; якщо пізніше 18:00 — наступна календарна доба.
  static DateTime resolveSleepNightDay(SleepSession session) {
    final end = session.endTime;
    if (end.hour >= 18) {
      final next = end.add(const Duration(days: 1));
      return DateTime(next.year, next.month, next.day);
    }
    return DateTime(end.year, end.month, end.day);
  }

  /// Перетворює час доби у хвилини відносно півночі (18:00..23:59 -> -360..-1; 00:00..17:59 -> 0..1079)
  static int minutesFromMidnight(DateTime dt) {
    if (dt.hour >= 18) {
      return (dt.hour - 24) * 60 + dt.minute;
    }
    return dt.hour * 60 + dt.minute;
  }

  static String formatMinutesFromMidnight(int minutes) {
    int normalized = minutes % (24 * 60);
    if (normalized < 0) normalized += 24 * 60;
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Групує сирі сесії по днях, обираючи головний нічний сон кожного дня (найтриваліший >= 90 хв)
  static Map<DateTime, SleepSession> groupNightSessionsByDay(List<SleepSession> allSessions) {
    final Map<DateTime, SleepSession> nightByDay = {};
    for (final session in allSessions) {
      if (session.totalDuration.inMinutes < 90) continue;
      final day = resolveSleepNightDay(session);
      final existing = nightByDay[day];
      if (existing == null || session.totalDuration > existing.totalDuration) {
        nightByDay[day] = session;
      }
    }
    return nightByDay;
  }

  /// Обчислює особисту базову норму нічного пульсу за пулом сесій (14-30 днів)
  static double? computeBaselineNightHr(Iterable<SleepSession> sessions) {
    final hrs = sessions
        .where((s) => s.avgHeartRate != null && s.avgHeartRate! > 30)
        .map((s) => s.avgHeartRate!.toDouble())
        .toList();
    if (hrs.length < 3) return null;
    return hrs.reduce((a, b) => a + b) / hrs.length;
  }

  /// Оцінює одну нічну сесію (може викликатися і для окремої денної картки на сторінці Здоров'я)
  static NightSleepAnalysis evaluateSingleNight({
    required SleepSession session,
    DateTime? explicitDay,
    int? referenceBedtimeMinutes,
    double? baselineNightHr,
  }) {
    final day = explicitDay ?? resolveSleepNightDay(session);
    final asleepMin = session.asleepDuration.inMinutes;
    final totalMin = math.max(1, session.totalDuration.inMinutes);
    final efficiency = session.efficiencyPercent;
    final hasStages = session.hasStageData;

    final double deepPct = (session.deepSleep.inMinutes / totalMin) * 100.0;
    final double remPct = (session.remSleep.inMinutes / totalMin) * 100.0;
    final double lightPct = (session.lightSleep.inMinutes / totalMin) * 100.0;

    // 1. Оцінка тривалості (нормалізована частка 0.0 - 1.0)
    // Ідеал: 7.5 - 9.0 год (450 - 540 хв)
    double durationRatio;
    if (asleepMin >= 450 && asleepMin <= 540) {
      durationRatio = 1.0;
    } else if (asleepMin >= 420 && asleepMin < 450) {
      durationRatio = 0.88 + ((asleepMin - 420) / 30.0) * 0.12;
    } else if (asleepMin > 540 && asleepMin <= 600) {
      durationRatio = 0.88;
    } else if (asleepMin < 420) {
      durationRatio = (asleepMin / 420.0 * 0.85).clamp(0.15, 0.85);
    } else {
      durationRatio = 0.80;
    }

    // 2. Оцінка стадій сну (Deep: 15-20%, REM: 20-25%)
    double deepRatio = 0.0;
    double remRatio = 0.0;
    if (hasStages) {
      if (deepPct >= 15 && deepPct <= 22) {
        deepRatio = 1.0;
      } else if (deepPct >= 12 && deepPct < 15) {
        deepRatio = 0.72 + ((deepPct - 12) / 3.0) * 0.28;
      } else if (deepPct > 22 && deepPct <= 30) {
        deepRatio = 0.90;
      } else if (deepPct < 12) {
        deepRatio = (deepPct / 12.0 * 0.7).clamp(0.15, 0.7);
      } else {
        deepRatio = 0.8;
      }

      if (remPct >= 20 && remPct <= 26) {
        remRatio = 1.0;
      } else if (remPct >= 16 && remPct < 20) {
        remRatio = 0.74 + ((remPct - 16) / 4.0) * 0.26;
      } else if (remPct > 26 && remPct <= 32) {
        remRatio = 0.9;
      } else if (remPct < 16) {
        remRatio = (remPct / 16.0 * 0.72).clamp(0.15, 0.72);
      } else {
        remRatio = 0.8;
      }
    }
    final double stagesRatio = hasStages ? (deepRatio * 0.5 + remRatio * 0.5) : 0.0;

    // 3. Ефективність сну (норма >= 90%)
    final double efficiencyRatio = efficiency >= 92
        ? 1.0
        : (efficiency >= 85
            ? 0.8 + ((efficiency - 85) / 7.0) * 0.2
            : (efficiency / 85.0 * 0.78).clamp(0.2, 0.78));

    // 4. Регулярність і час засинання
    final int bedtimeMin = minutesFromMidnight(session.startTime);
    double timingRatio = 1.0;
    int? deviationMin;
    if (referenceBedtimeMinutes != null) {
      deviationMin = (bedtimeMin - referenceBedtimeMinutes).abs();
      if (deviationMin <= 30) {
        timingRatio = 1.0;
      } else if (deviationMin <= 60) {
        timingRatio = 0.85;
      } else if (deviationMin <= 120) {
        timingRatio = 0.65;
      } else {
        timingRatio = 0.40;
      }
    }
    // Штраф за дуже пізнє засинання (після 00:45 ночі -> циркадний зсув)
    if (bedtimeMin > 45) {
      final latePenalty = ((bedtimeMin - 45) / 150.0).clamp(0.0, 0.35);
      timingRatio = (timingRatio - latePenalty).clamp(0.25, 1.0);
    }

    // Розподіл максимумів: якщо є фази (35 / 30 / 15 / 20), якщо немає фаз — перерозподіл (50 / 0 / 22 / 28)
    final int maxDur = hasStages ? 35 : 50;
    final int maxStages = hasStages ? 30 : 0;
    final int maxEff = hasStages ? 15 : 22;
    final int maxReg = hasStages ? 20 : 28;

    final int durScore = (durationRatio * maxDur).round();
    final int stagesScore = hasStages ? (stagesRatio * maxStages).round() : 0;
    final int effScore = (efficiencyRatio * maxEff).round();
    final int regScore = (timingRatio * maxReg).round();

    // 5. Фізіологічна поправка по нічному пульсу
    int hrAdjustment = 0;
    if (session.avgHeartRate != null && baselineNightHr != null) {
      final delta = session.avgHeartRate! - baselineNightHr;
      if (delta >= 5.0) {
        hrAdjustment = -8;
      } else if (delta >= 3.0) {
        hrAdjustment = -4;
      } else if (delta <= -2.0) {
        hrAdjustment = 2;
      }
    }

    final int totalScore = (durScore + stagesScore + effScore + regScore + hrAdjustment).clamp(15, 100);
    final String ratingLabel = _ratingForScore(totalScore);

    // Пояснення та підказки
    final List<String> positives = [];
    final List<String> tips = [];

    if (asleepMin >= 420) {
      positives.add('Оптимальна тривалість сну (${(asleepMin / 60).toStringAsFixed(1)} год)');
    } else {
      final deficitMin = 450 - asleepMin;
      tips.add('Недосип ~$deficitMin хв до норми 7.5 год — спробуйте лягти раніше');
    }

    if (hasStages) {
      if (deepPct >= 14) {
        positives.add('Достатній глибокий сон (${deepPct.toStringAsFixed(0)}%) для фізичного відновлення');
      } else {
        tips.add('Мало глибокого сну (${deepPct.toStringAsFixed(0)}% при нормі 15–20%) — уникайте важкої їжі та гаджетів за 1 год до сну');
      }
      if (remPct >= 18) {
        positives.add('Хороший швидкий REM-сон (${remPct.toStringAsFixed(0)}%) для нервової системи');
      } else {
        tips.add('Знижений REM-сон (${remPct.toStringAsFixed(0)}% при нормі 20–25%) — часто виникає при ранньому пробудженні або пізньому засинанні');
      }
    } else {
      tips.add('Оцінено за доступними метриками без фаз сну (годинник не передав деталізацію стадій)');
    }

    if (efficiency >= 90) {
      positives.add('Висока безперервність сну (${efficiency.toStringAsFixed(0)}%)');
    } else {
      tips.add('Знижена ефективність (${efficiency.toStringAsFixed(0)}%) через нічні пробудження');
    }

    if (bedtimeMin > 45) {
      tips.add('Пізнє засинання (${_hhmm(session.startTime)}) знижує ранню фазу глибокого сну');
    } else if (deviationMin != null && deviationMin > 45) {
      tips.add('Час засинання зсунувся на $deviationMin хв від вашого середнього графіка');
    } else if (bedtimeMin <= 15) {
      positives.add('Своєчасне засинання (${_hhmm(session.startTime)})');
    }

    if (hrAdjustment <= -4 && session.avgHeartRate != null && baselineNightHr != null) {
      final delta = (session.avgHeartRate! - baselineNightHr).round();
      tips.add('Нічний пульс (${session.avgHeartRate} bpm) вищий за норму на +$delta уд/хв — ознака стресу або втоми після навантаження');
    } else if (session.avgHeartRate != null && hrAdjustment >= 0) {
      positives.add('Спокійний нічний пульс (${session.avgHeartRate} bpm)');
    }

    final explanation = _buildNightExplanation(
      score: totalScore,
      hasStages: hasStages,
      positives: positives,
      tips: tips,
    );

    return NightSleepAnalysis(
      day: day,
      session: session,
      breakdown: SleepScoreBreakdown(
        totalScore: totalScore,
        ratingLabel: ratingLabel,
        durationScore: durScore,
        maxDurationScore: maxDur,
        stagesScore: stagesScore,
        maxStagesScore: maxStages,
        efficiencyScore: effScore,
        maxEfficiencyScore: maxEff,
        regularityScore: regScore,
        maxRegularityScore: maxReg,
        heartRateAdjustment: hrAdjustment,
        hasStageData: hasStages,
        deepPercent: deepPct,
        remPercent: remPct,
        lightPercent: lightPct,
        positiveFactors: positives,
        improvementTips: tips,
        explanationText: explanation,
      ),
      efficiencyPercent: efficiency,
      baselineNightHr: baselineNightHr,
    );
  }

  /// Повна аналітика за обраний період (7 / 14 / 30 днів)
  static SleepPeriodAnalytics analyzePeriod({
    required AnalyticsPeriod period,
    required List<SleepSession> allSessionsIn30Days,
    required DateTime now,
  }) {
    final nightByDay = groupNightSessionsByDay(allSessionsIn30Days);
    final baselineNightHr = computeBaselineNightHr(nightByDay.values);

    // Середній час засинання за всі доступні дні як референс стабільності
    final allBedtimes = nightByDay.values.map((s) => minutesFromMidnight(s.startTime)).toList();
    final int? referenceBedtime = allBedtimes.isNotEmpty
        ? (allBedtimes.reduce((a, b) => a + b) / allBedtimes.length).round()
        : null;

    final today = DateTime(now.year, now.month, now.day);
    final startDay = today.subtract(Duration(days: period.days - 1));

    final List<DailySleepChartPoint> dailyPoints = [];
    final List<NightSleepAnalysis> analyzedNights = [];

    for (int i = 0; i < period.days; i++) {
      final day = DateTime(startDay.year, startDay.month, startDay.day + i);
      final session = nightByDay[day];
      if (session != null) {
        final analysis = evaluateSingleNight(
          session: session,
          explicitDay: day,
          referenceBedtimeMinutes: referenceBedtime,
          baselineNightHr: baselineNightHr,
        );
        analyzedNights.add(analysis);
        dailyPoints.add(DailySleepChartPoint(day: day, analysis: analysis));
      } else {
        dailyPoints.add(DailySleepChartPoint(day: day, analysis: null));
      }
    }

    if (analyzedNights.isEmpty) {
      return SleepPeriodAnalytics(
        period: period,
        dailyPoints: dailyPoints,
        nights: const [],
        averageScore: 0,
        averageDuration: Duration.zero,
        insights: const [
          SleepInsight(
            title: 'Недостатньо даних про сон',
            description: 'Спіть із годинником та перевірте синхронізацію в Apple Health / Health Connect за обраний період.',
            severity: SleepInsightSeverity.warning,
          ),
        ],
        summaryExplanation: 'За останні ${period.days} днів не знайдено жодної нічної сесії сну.',
        methodologyDescription: methodologyNote,
      );
    }

    final avgScore = (analyzedNights.map((n) => n.breakdown.totalScore).reduce((a, b) => a + b) /
            analyzedNights.length)
        .round();
    final avgMinutes = (analyzedNights.map((n) => n.session.asleepDuration.inMinutes).reduce((a, b) => a + b) /
            analyzedNights.length)
        .round();
    final avgEff = analyzedNights.map((n) => n.efficiencyPercent).reduce((a, b) => a + b) /
        analyzedNights.length;

    final periodBedtimes = analyzedNights.map((n) => minutesFromMidnight(n.session.startTime)).toList();
    final avgBedtime = (periodBedtimes.reduce((a, b) => a + b) / periodBedtimes.length).round();

    // Індекс стабільності часу засинання за стандартним відхиленням (спрощена метрика, відмінна від епохального SRI)
    double? sri;
    double? bedtimeStdDev;
    if (periodBedtimes.length >= 2) {
      final mean = periodBedtimes.reduce((a, b) => a + b) / periodBedtimes.length;
      final variance = periodBedtimes
              .map((b) => math.pow(b - mean, 2))
              .reduce((a, b) => a + b) /
          periodBedtimes.length;
      bedtimeStdDev = math.sqrt(variance);
      // <= 30 хв = 100%, 180 хв = ~20%
      if (bedtimeStdDev <= 30) {
        sri = 100.0;
      } else {
        sri = (100.0 - ((bedtimeStdDev - 30) / 150.0) * 80.0).clamp(15.0, 100.0);
      }
    }

    final periodHrs = analyzedNights
        .where((n) => n.session.avgHeartRate != null)
        .map((n) => n.session.avgHeartRate!.toDouble())
        .toList();
    final double? periodAvgHr =
        periodHrs.isNotEmpty ? (periodHrs.reduce((a, b) => a + b) / periodHrs.length) : null;

    final stagedNights = analyzedNights.where((n) => n.breakdown.hasStageData).toList();
    final double? avgDeepPct = stagedNights.isNotEmpty
        ? stagedNights.map((n) => n.breakdown.deepPercent).reduce((a, b) => a + b) / stagedNights.length
        : null;
    final double? avgRemPct = stagedNights.isNotEmpty
        ? stagedNights.map((n) => n.breakdown.remPercent).reduce((a, b) => a + b) / stagedNights.length
        : null;

    // 4. Соціальний джетлаг (зсув середини сну та часу засинання між буднями Пн-Пт та вихідними Сб-Нд)
    final weekdayNights = analyzedNights
        .where((n) => n.day.weekday >= DateTime.monday && n.day.weekday <= DateTime.friday)
        .toList();
    final weekendNights = analyzedNights
        .where((n) => n.day.weekday == DateTime.saturday || n.day.weekday == DateTime.sunday)
        .toList();

    int? socialJetlagMinutes;
    int? weekendBedtimeShiftMinutes;
    if (weekdayNights.length >= 2 && weekendNights.isNotEmpty) {
      double avgMidpoint(List<NightSleepAnalysis> list) {
        final mids = list.map((n) {
          final mid = n.session.startTime.add(
            Duration(minutes: n.session.totalDuration.inMinutes ~/ 2),
          );
          return minutesFromMidnight(mid).toDouble();
        }).toList();
        return mids.reduce((a, b) => a + b) / mids.length;
      }

      double avgBed(List<NightSleepAnalysis> list) {
        final beds = list.map((n) => minutesFromMidnight(n.session.startTime).toDouble()).toList();
        return beds.reduce((a, b) => a + b) / beds.length;
      }

      socialJetlagMinutes = (avgMidpoint(weekendNights) - avgMidpoint(weekdayNights)).abs().round();
      weekendBedtimeShiftMinutes = (avgBed(weekendNights) - avgBed(weekdayNights)).round();
    }

    final insights = _buildPeriodInsights(
      period: period,
      nights: analyzedNights,
      avgDurationMinutes: avgMinutes,
      avgBedtimeMin: avgBedtime,
      bedtimeStdDev: bedtimeStdDev,
      sri: sri,
      avgDeepPct: avgDeepPct,
      avgRemPct: avgRemPct,
      periodAvgHr: periodAvgHr,
      baselineNightHr: baselineNightHr,
      socialJetlagMinutes: socialJetlagMinutes,
      weekendBedtimeShiftMinutes: weekendBedtimeShiftMinutes,
    );

    final summaryExplanation = _buildPeriodExplanation(
      period: period,
      avgScore: avgScore,
      avgMinutes: avgMinutes,
      avgBedtimeMin: avgBedtime,
      sri: sri,
      hasAnyStages: stagedNights.isNotEmpty,
      avgDeepPct: avgDeepPct,
      avgRemPct: avgRemPct,
      socialJetlagMinutes: socialJetlagMinutes,
    );

    return SleepPeriodAnalytics(
      period: period,
      dailyPoints: dailyPoints,
      nights: analyzedNights,
      averageScore: avgScore,
      averageDuration: Duration(minutes: avgMinutes),
      averageEfficiency: avgEff,
      averageBedtimeMinutesFromMidnight: avgBedtime,
      sleepRegularityIndex: sri,
      baselineNightHr: baselineNightHr,
      periodAvgNightHr: periodAvgHr,
      avgDeepPercent: avgDeepPct,
      avgRemPercent: avgRemPct,
      socialJetlagMinutes: socialJetlagMinutes,
      weekendBedtimeShiftMinutes: weekendBedtimeShiftMinutes,
      insights: insights,
      summaryExplanation: summaryExplanation,
      methodologyDescription: methodologyNote,
    );
  }

  static List<SleepInsight> _buildPeriodInsights({
    required AnalyticsPeriod period,
    required List<NightSleepAnalysis> nights,
    required int avgDurationMinutes,
    required int avgBedtimeMin,
    required double? bedtimeStdDev,
    required double? sri,
    required double? avgDeepPct,
    required double? avgRemPct,
    required double? periodAvgHr,
    required double? baselineNightHr,
    required int? socialJetlagMinutes,
    required int? weekendBedtimeShiftMinutes,
  }) {
    final List<SleepInsight> insights = [];
    final shortNights = nights.where((n) => n.session.asleepDuration.inMinutes < 420).length;

    // 1. Тривалість
    if (avgDurationMinutes < 420) {
      final avgHours = (avgDurationMinutes / 60).toStringAsFixed(1);
      insights.add(SleepInsight(
        title: 'Хронічний недосип за ${period.label}',
        description:
            'Середня тривалість сну $avgHours год при рекомендованих 7–9 год ($shortNights з ${nights.length} ночей менше 7 год). Організм не встигає повноцінно відновлюватися.',
        severity: SleepInsightSeverity.alert,
      ));
    } else if (shortNights >= (nights.length / 2).ceil() && nights.length >= 3) {
      insights.add(SleepInsight(
        title: 'Нестабільна тривалість',
        description:
            'У $shortNights із ${nights.length} ночей ви спали менше 7 годин, хоча середній показник вирівнявся довшими вихідними.',
        severity: SleepInsightSeverity.warning,
      ));
    } else {
      insights.add(SleepInsight(
        title: 'Достатня база тривалості сну',
        description:
            'Середній сон ${(avgDurationMinutes / 60).toStringAsFixed(1)} год відповідає фізіологічній нормі для відновлення.',
        severity: SleepInsightSeverity.good,
      ));
    }

    // 2. Пізній сон
    if (avgBedtimeMin > 30) {
      insights.add(SleepInsight(
        title: 'Зсув до пізнього засинання',
        description:
            'Середній час засинання ${formatMinutesFromMidnight(avgBedtimeMin)}. Засинання після 00:30 обмежує перші цикли глибокого сну та знижує секрецію гормону росту.',
        severity: SleepInsightSeverity.warning,
      ));
    }

    // 3. Стабільність часу засинання
    if (sri != null && bedtimeStdDev != null) {
      if (sri < 70) {
        insights.add(SleepInsight(
          title: 'Нестабільний графік засинання (індекс стабільності ${sri.round()}%)',
          description:
              'Час засинання «плаває» приблизно на ±${bedtimeStdDev.round()} хв. Дослідження показують, що коливання понад 60 хв погіршують відновлення навіть при 8 год сну.',
          severity: SleepInsightSeverity.alert,
        ));
      } else if (sri >= 85) {
        insights.add(SleepInsight(
          title: 'Стабільний графік засинання (індекс стабільності ${sri.round()}%)',
          description:
              'Відхилення часу засинання в межах ±${bedtimeStdDev.round()} хв — чудовий стабільний ритм для ЦНС і серця.',
          severity: SleepInsightSeverity.good,
        ));
      }
    }

    // 3b. Соціальний джетлаг (будні vs вихідні — Тілль Рьоннеберг)
    if (socialJetlagMinutes != null && weekendBedtimeShiftMinutes != null) {
      if (socialJetlagMinutes >= 60 || weekendBedtimeShiftMinutes.abs() >= 60) {
        final shiftMin = weekendBedtimeShiftMinutes.abs() >= 60
            ? weekendBedtimeShiftMinutes.abs()
            : socialJetlagMinutes;
        final direction = weekendBedtimeShiftMinutes >= 0 ? 'пізніше' : 'раніше';
        final formattedShift = _formatMinutesPhrase(shiftMin);
        final timezones = (socialJetlagMinutes / 60.0).clamp(1.0, 6.0).toStringAsFixed(1);
        insights.add(SleepInsight(
          title: 'Соціальний джетлаг (${_formatMinutesPhrase(socialJetlagMinutes)})',
          description:
              'У вихідні ви лягаєте в середньому на $formattedShift $direction, ніж у будні (зсув середини сну ${_formatMinutesPhrase(socialJetlagMinutes)}). Це створює ефект перельоту через ~$timezones час. пояси, через що в понеділок–вівторок знижується концентрація та сила.',
          severity: SleepInsightSeverity.alert,
        ));
      } else if (socialJetlagMinutes <= 35) {
        insights.add(SleepInsight(
          title: 'Низький соціальний джетлаг ($socialJetlagMinutes хв)',
          description:
              'Різниця середини сну між буднями та вихідними мінімальна — циркадний ритм стабільний протягом усього тижня.',
          severity: SleepInsightSeverity.good,
        ));
      }
    }

    // 4. Архітектура фаз (Deep & REM)
    if (avgDeepPct != null && avgDeepPct < 14) {
      insights.add(SleepInsight(
        title: 'Дефіцит глибокого сну (${avgDeepPct.toStringAsFixed(0)}%)',
        description:
            'Норма глибокого сну — 15–20%. Саме у цій фазі відновлюються м\'язи після силових тренувань та поповнюється глікоген.',
        severity: SleepInsightSeverity.warning,
      ));
    }
    if (avgRemPct != null && avgRemPct < 18) {
      insights.add(SleepInsight(
        title: 'Недостатня фаза REM (${avgRemPct.toStringAsFixed(0)}%)',
        description:
            'Норма REM — 20–25%. Знижений показник свідчить про втому нервової системи або занадто ранній будильник.',
        severity: SleepInsightSeverity.warning,
      ));
    }

    // 5. Нічний пульс vs особиста норма
    if (periodAvgHr != null && baselineNightHr != null) {
      final delta = periodAvgHr - baselineNightHr;
      if (delta >= 3.0) {
        insights.add(SleepInsight(
          title: 'Підвищений нічний пульс (+${delta.toStringAsFixed(1)} bpm)',
          description:
              'Середній пульс уві сні ${periodAvgHr.round()} bpm при вашій нормі ${baselineNightHr.round()} bpm — ознака недовідновлення, стресу або надмірного тренувального навантаження.',
          severity: SleepInsightSeverity.alert,
        ));
      }
    }

    return insights;
  }

  static String _buildNightExplanation({
    required int score,
    required bool hasStages,
    required List<String> positives,
    required List<String> tips,
  }) {
    final buffer = StringBuffer();
    buffer.write('Оцінка $score/100 (${_ratingForScore(score)})');
    if (!hasStages) {
      buffer.write(' розрахована за доступними метриками без фаз сну');
    }
    buffer.write('. ');
    if (positives.isNotEmpty) {
      buffer.write('Сильні сторони: ${positives.first}. ');
    }
    if (tips.isNotEmpty) {
      buffer.write('Що покращити: ${tips.first}.');
    }
    return buffer.toString().trim();
  }

  static String _buildPeriodExplanation({
    required AnalyticsPeriod period,
    required int avgScore,
    required int avgMinutes,
    required int avgBedtimeMin,
    required double? sri,
    required bool hasAnyStages,
    required double? avgDeepPct,
    required double? avgRemPct,
    required int? socialJetlagMinutes,
  }) {
    final parts = <String>[
      'За останні ${period.days} днів середня оцінка склала $avgScore/100 (${_ratingForScore(avgScore)}) при середній тривалості ${(avgMinutes / 60).toStringAsFixed(1)} год і засинанні близько ${formatMinutesFromMidnight(avgBedtimeMin)}.',
    ];
    if (sri != null) {
      parts.add('Індекс стабільності засинання: ${sri.round()}%.');
    }
    if (socialJetlagMinutes != null) {
      parts.add('Соціальний джетлаг (будні ↔ вихідні): ${_formatMinutesPhrase(socialJetlagMinutes)}.');
    }
    if (hasAnyStages && avgDeepPct != null && avgRemPct != null) {
      parts.add('Середня частка глибокого сну — ${avgDeepPct.toStringAsFixed(0)}%, швидкого (REM) — ${avgRemPct.toStringAsFixed(0)}%.');
    } else {
      parts.add('Окремі ночі оцінено без деталізації фаз сну (за тривалістю, регулярністю та пульсом).');
    }
    return parts.join(' ');
  }

  static String _formatMinutesPhrase(int totalMinutes) {
    final absMin = totalMinutes.abs();
    final h = absMin ~/ 60;
    final m = absMin % 60;
    if (h == 0) return '$m хв';
    if (m == 0) return '$h год';
    return '$h год $m хв';
  }

  static String _ratingForScore(int score) {
    if (score >= 85) return 'Відмінно';
    if (score >= 70) return 'Добре';
    if (score >= 55) return 'Задовільно';
    return 'Потрібен відпочинок';
  }

  static String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
