import '../../../health/domain/entities/sleep_session.dart';
import '../../../workouts/domain/entities/workout_enums.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/entities/workout_set.dart';
import '../entities/exercise_progress.dart';
import 'sleep_analytics_calculator.dart';

class ExerciseProgressCalculator {
  /// Витягує унікальні силові вправи (Назва + Обладнання), де є хоча б 1 робочий підхід
  static List<ExerciseKey> extractAvailableExercises(List<WorkoutSession> workouts) {
    final Map<String, _ExerciseAccum> map = {};

    for (final session in workouts) {
      if (session is! StrengthWorkoutSession) continue;

      for (final ex in session.exercises) {
        final hasWorking = ex.sets.any(
          (s) => s.category == SetCategory.working && s.reps > 0,
        );
        if (!hasWorking) continue;

        final normalizedName = ex.name.trim().toLowerCase();
        final keyId = '$normalizedName|${ex.equipment.name}';
        final existing = map[keyId];

        if (existing == null) {
          map[keyId] = _ExerciseAccum(
            name: ex.name.trim(),
            equipment: ex.equipment,
            workoutIds: {session.id},
            lastPerformed: session.date,
          );
        } else {
          existing.workoutIds.add(session.id);
          if (session.date.isAfter(existing.lastPerformed)) {
            existing.lastPerformed = session.date;
          }
        }
      }
    }

    final result = map.values
        .map(
          (acc) => ExerciseKey(
            name: acc.name,
            equipment: acc.equipment,
            sessionsCount: acc.workoutIds.length,
            lastPerformed: acc.lastPerformed,
          ),
        )
        .toList();

    result.sort((a, b) {
      final dateCmp = b.lastPerformed.compareTo(a.lastPerformed);
      if (dateCmp != 0) return dateCmp;
      return b.sessionsCount.compareTo(a.sessionsCount);
    });

    return result;
  }

  /// Можливий максимум ваги на 1 раз (1ПМ за Еплі):
  /// при reps == 1 повертає саму вагу; при reps > 1 -> вага * (1 + повтори / 30)
  static double calculateEpley1Rm(double weight, int reps) {
    if (weight <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weight;
    return weight * (1.0 + reps / 30.0);
  }

  static ExerciseProgressAnalytics analyze({
    required ExerciseKey exerciseKey,
    required ExerciseProgressPeriod period,
    required List<WorkoutSession> workouts,
    required List<SleepSession> sleepSessions,
    required DateTime now,
  }) {
    final targetName = exerciseKey.name.trim().toLowerCase();
    final targetEquipment = exerciseKey.equipment;

    // 1. Збираємо всі силові сесії з обраною вправою (хронологічно від найдавнішої)
    final strengthSessions = workouts
        .whereType<StrengthWorkoutSession>()
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Готуємо нічний сон по днях для кореляції з відновленням
    final nightByDay = SleepAnalyticsCalculator.groupNightSessionsByDay(sleepSessions);
    final baselineNightHr = SleepAnalyticsCalculator.computeBaselineNightHr(nightByDay.values);

    final List<_RawSessionData> rawPoints = [];
    bool anyPositiveWeight = false;

    for (final session in strengthSessions) {
      final List<WorkoutSet> workingSets = [];
      for (final ex in session.exercises) {
        if (ex.name.trim().toLowerCase() == targetName && ex.equipment == targetEquipment) {
          for (final s in ex.sets) {
            if (s.category == SetCategory.working && s.reps > 0) {
              workingSets.add(s);
              if (s.weight > 0) anyPositiveWeight = true;
            }
          }
        }
      }
      if (workingSets.isEmpty) continue;

      double best1Rm = 0.0;
      double maxWeight = 0.0;
      int maxReps = 0;
      int totalReps = 0;

      for (final s in workingSets) {
        final oneRm = calculateEpley1Rm(s.weight, s.reps);
        if (oneRm > best1Rm) best1Rm = oneRm;
        if (s.weight > maxWeight) maxWeight = s.weight;
        if (s.reps > maxReps) maxReps = s.reps;
        totalReps += s.reps;
      }

      // Найкращий підхід дня: при найбільшій вазі (а за рівної ваги — найбільше повторів)
      WorkoutSet bestSet = workingSets.first;
      for (final s in workingSets.skip(1)) {
        if (s.weight > bestSet.weight ||
            (s.weight == bestSet.weight && s.reps > bestSet.reps)) {
          bestSet = s;
        }
      }

      final workoutDay = DateTime(session.date.year, session.date.month, session.date.day);
      final sleep = nightByDay[workoutDay];
      final sleepAnalysis = sleep != null
          ? SleepAnalyticsCalculator.evaluateSingleNight(
              session: sleep,
              explicitDay: workoutDay,
              baselineNightHr: baselineNightHr,
            )
          : null;

      rawPoints.add(
        _RawSessionData(
          session: session,
          workingSets: workingSets,
          bestSet: bestSet,
          estimated1Rm: (best1Rm * 10).round() / 10.0,
          maxWeight: (maxWeight * 10).round() / 10.0,
          repsAtMaxWeight: bestSet.reps,
          maxReps: maxReps,
          totalReps: totalReps,
          sleepScore: sleepAnalysis?.breakdown.totalScore,
          sleepDuration: sleep?.asleepDuration,
        ),
      );
    }

    final bool isBodyweightMode =
        targetEquipment == EquipmentType.bodyweight && !anyPositiveWeight;

    // 2. Визначаємо all-time рекорди та позначаємо PR по хронології
    double allTimeBest1Rm = 0.0;
    double allTimeBestWeight = 0.0;
    int allTimeBestReps = 0;

    final List<ExerciseSessionPoint> allPoints = [];
    double runningBestWeight = -1.0;
    int runningBestRepsAtBestWeight = -1;
    int runningBestReps = -1;

    for (final raw in rawPoints) {
      if (raw.estimated1Rm > allTimeBest1Rm) allTimeBest1Rm = raw.estimated1Rm;
      if (raw.maxWeight > allTimeBestWeight) allTimeBestWeight = raw.maxWeight;
      if (raw.maxReps > allTimeBestReps) allTimeBestReps = raw.maxReps;

      final bool isPr;
      if (isBodyweightMode) {
        isPr = raw.maxReps > runningBestReps;
        if (isPr) runningBestReps = raw.maxReps;
      } else {
        isPr = raw.maxWeight > runningBestWeight ||
            (raw.maxWeight == runningBestWeight &&
                raw.repsAtMaxWeight > runningBestRepsAtBestWeight);
        if (isPr) {
          runningBestWeight = raw.maxWeight;
          runningBestRepsAtBestWeight = raw.repsAtMaxWeight;
        }
      }

      allPoints.add(
        ExerciseSessionPoint(
          date: raw.session.date,
          workoutId: raw.session.id,
          workoutTitle: raw.session.title,
          workingSets: raw.workingSets,
          bestSet: raw.bestSet,
          estimated1Rm: raw.estimated1Rm,
          maxWeight: raw.maxWeight,
          repsAtMaxWeight: raw.repsAtMaxWeight,
          maxReps: raw.maxReps,
          totalReps: raw.totalReps,
          sleepScore: raw.sleepScore,
          sleepDuration: raw.sleepDuration,
          isPersonalRecord: isPr,
        ),
      );
    }

    // 3. Фільтрація за обраним періодом
    final List<ExerciseSessionPoint> filteredPoints;
    if (period == ExerciseProgressPeriod.allTime) {
      filteredPoints = allPoints;
    } else {
      final todayStart = DateTime(now.year, now.month, now.day);
      final cutoff = todayStart.subtract(Duration(days: period.days - 1));
      filteredPoints = allPoints.where((p) => !p.date.isBefore(cutoff)).toList();
    }

    final sleepScores = filteredPoints
        .where((p) => p.sleepScore != null)
        .map((p) => p.sleepScore!)
        .toList();
    final double? avgSleepScore = sleepScores.isEmpty
        ? null
        : sleepScores.reduce((a, b) => a + b) / sleepScores.length;

    final insights = _buildInsights(
      points: filteredPoints,
      period: period,
      isBodyweightMode: isBodyweightMode,
    );

    return ExerciseProgressAnalytics(
      exerciseKey: exerciseKey,
      period: period,
      isBodyweightMode: isBodyweightMode,
      points: filteredPoints,
      allTimeBest1Rm: allTimeBest1Rm,
      allTimeBestWeight: allTimeBestWeight,
      allTimeBestReps: allTimeBestReps,
      avgSleepScore: avgSleepScore,
      insights: insights,
    );
  }

  static List<ExerciseInsight> _buildInsights({
    required List<ExerciseSessionPoint> points,
    required ExerciseProgressPeriod period,
    required bool isBodyweightMode,
  }) {
    if (points.isEmpty) {
      return [
        ExerciseInsight(
          title: 'Немає тренувань за період',
          description:
              'За період «${period.label}» робочі підходи у цій вправі не знайдено. Спробуйте обрати 90 днів або Весь час.',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    final List<ExerciseInsight> list = [];
    final last = points.last;

    // 1. Практична порада про збільшення ваги (діапазон 8-12+ повторів)
    if (!isBodyweightMode && last.repsAtMaxWeight >= 8) {
      final weightStr = _formatNum(last.maxWeight);
      final inTargetRange = last.repsAtMaxWeight <= 12;
      list.add(
        ExerciseInsight(
          title: inTargetRange
              ? 'Можна підвищувати робочу вагу'
              : 'Вагу точно пора збільшувати',
          description:
              'З вагою $weightStr кг ви вже робите ${last.repsAtMaxWeight} повт. '
              '${inTargetRange ? "(ви досягли цілі 8–12 повторів)" : "(ви перевищили 12 повторів)"}. '
              'Наступного тренування спробуйте додати +1.25–2.5 кг.',
          severity: ExerciseInsightSeverity.good,
        ),
      );
    }

    if (points.length == 1) {
      list.add(
        const ExerciseInsight(
          title: 'Початкова точка зафіксована',
          description:
              'Поки є 1 тренування з цією вправою. Проведіть ще 1–2 сесії, щоб побачити динаміку росту ваги та повторень.',
          severity: ExerciseInsightSeverity.info,
        ),
      );
      return list;
    }

    final first = points.first;

    if (isBodyweightMode) {
      final deltaReps = last.maxReps - first.maxReps;
      if (deltaReps > 0) {
        list.add(
          ExerciseInsight(
            title: 'Ріст повторень (+$deltaReps повт.)',
            description:
                'За ${period.label.toLowerCase()} ваш максимум повторень у робочому сеті виріс з ${first.maxReps} до ${last.maxReps}.',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaReps == 0 && last.totalReps > first.totalReps) {
        final volDiff = last.totalReps - first.totalReps;
        list.add(
          ExerciseInsight(
            title: 'Більше сумарних повторень (+$volDiff повт.)',
            description:
                'Максимум в одному підході стабільний (${last.maxReps} повт.), але за тренування ви робите більше повторень (${first.totalReps} → ${last.totalReps}).',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaReps < 0) {
        list.add(
          ExerciseInsight(
            title: 'Невеликий спад повторень ($deltaReps)',
            description:
                'Останній результат (${last.maxReps} повт.) нижчий за старт періоду (${first.maxReps} повт.). Перевірте відновлення та сон.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      } else {
        list.add(
          ExerciseInsight(
            title: 'Стабільні повторення (${last.maxReps} повт.)',
            description:
                'Показник тримається на одному рівні. Спробуйте додати +1–2 повторення в першому робочому підході.',
            severity: ExerciseInsightSeverity.info,
          ),
        );
      }
    } else {
      final deltaWeight = last.maxWeight - first.maxWeight;
      final deltaRepsAtBest = last.repsAtMaxWeight - first.repsAtMaxWeight;

      if (deltaWeight >= 0.5) {
        list.add(
          ExerciseInsight(
            title: 'Робоча вага зросла (+${_formatNum(deltaWeight)} кг)',
            description:
                'За ${period.label.toLowerCase()} максимальна робоча вага збільшилася з ${_formatNum(first.maxWeight)} до ${_formatNum(last.maxWeight)} кг.',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaWeight.abs() < 0.5 && deltaRepsAtBest > 0) {
        list.add(
          ExerciseInsight(
            title: 'Прогрес у повтореннях (+$deltaRepsAtBest повт.)',
            description:
                'Вага лишилася ${_formatNum(last.maxWeight)} кг, але кількість повторень зросла з ${first.repsAtMaxWeight} до ${last.repsAtMaxWeight}!',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaWeight <= -1.0) {
        list.add(
          ExerciseInsight(
            title: 'Зниження робочої ваги (${_formatNum(deltaWeight)} кг)',
            description:
                'Робоча вага знизилась із ${_formatNum(first.maxWeight)} до ${_formatNum(last.maxWeight)} кг. Можливо, варто виспатися й зробити легке відновлення.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      } else {
        list.add(
          ExerciseInsight(
            title: 'Стабільна робоча вага (${_formatNum(last.maxWeight)} кг)',
            description:
                'Вага зараз тримається на одному рівні. Додавайте по 1 повторенню в кожному підході, поки не вийдете на 8–12.',
            severity: ExerciseInsightSeverity.info,
          ),
        );
      }
    }

    // Кореляція зі сном (останні до 3 тренувань)
    final recentWithSleep = points.reversed
        .where((p) => p.sleepScore != null)
        .take(3)
        .toList();
    if (recentWithSleep.isNotEmpty) {
      final recentAvg =
          recentWithSleep.map((p) => p.sleepScore!).reduce((a, b) => a + b) / recentWithSleep.length;
      final bool hasProgressed = isBodyweightMode
          ? last.maxReps >= first.maxReps
          : (last.maxWeight > first.maxWeight || last.repsAtMaxWeight >= first.repsAtMaxWeight);

      if (hasProgressed && recentAvg >= 70) {
        list.add(
          ExerciseInsight(
            title: 'Здорова прогресія без перевтоми',
            description:
                'Останні тренування проходять на тлі нормального відновлення (середня оцінка сну перед ними: ${recentAvg.round()}/100).',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (recentAvg < 65) {
        list.add(
          ExerciseInsight(
            title: 'Сон обмежує силовий потенціал',
            description:
                'Перед останніми ${recentWithSleep.length} тренуваннями середній бал сну був ${recentAvg.round()}/100. Покращення сну допоможе легше додавати вагу чи повтори.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      }
    }

    return list;
  }

  static String _formatNum(double val) {
    if (val == val.roundToDouble()) return val.round().toString();
    return val.toStringAsFixed(1);
  }
}

class _ExerciseAccum {
  final String name;
  final EquipmentType equipment;
  final Set<String> workoutIds;
  DateTime lastPerformed;

  _ExerciseAccum({
    required this.name,
    required this.equipment,
    required this.workoutIds,
    required this.lastPerformed,
  });
}

class _RawSessionData {
  final StrengthWorkoutSession session;
  final List<WorkoutSet> workingSets;
  final WorkoutSet bestSet;
  final double estimated1Rm;
  final double maxWeight;
  final int repsAtMaxWeight;
  final int maxReps;
  final int totalReps;
  final int? sleepScore;
  final Duration? sleepDuration;

  const _RawSessionData({
    required this.session,
    required this.workingSets,
    required this.bestSet,
    required this.estimated1Rm,
    required this.maxWeight,
    required this.repsAtMaxWeight,
    required this.maxReps,
    required this.totalReps,
    this.sleepScore,
    this.sleepDuration,
  });
}
