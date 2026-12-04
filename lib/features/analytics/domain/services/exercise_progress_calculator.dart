import 'dart:math' as math;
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

  /// Формула Еплі: при reps == 1 повертає саму вагу; при reps > 1 -> вага * (1 + повтори / 30)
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
      double tonnage = 0.0;
      double maxWeight = 0.0;
      int maxReps = 0;
      int totalReps = 0;

      for (final s in workingSets) {
        final oneRm = calculateEpley1Rm(s.weight, s.reps);
        if (oneRm > best1Rm) best1Rm = oneRm;
        if (s.weight > maxWeight) maxWeight = s.weight;
        if (s.reps > maxReps) maxReps = s.reps;
        tonnage += s.weight * s.reps;
        totalReps += s.reps;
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
          estimated1Rm: (best1Rm * 10).round() / 10.0,
          tonnage: (tonnage * 10).round() / 10.0,
          maxWeight: (maxWeight * 10).round() / 10.0,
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
    double runningBestScore = -1.0;

    for (final raw in rawPoints) {
      if (raw.estimated1Rm > allTimeBest1Rm) allTimeBest1Rm = raw.estimated1Rm;
      if (raw.maxWeight > allTimeBestWeight) allTimeBestWeight = raw.maxWeight;
      if (raw.maxReps > allTimeBestReps) allTimeBestReps = raw.maxReps;

      final double prCriterion = isBodyweightMode ? raw.maxReps.toDouble() : raw.estimated1Rm;
      final bool isPr = prCriterion > 0 && prCriterion > runningBestScore;
      if (isPr) runningBestScore = prCriterion;

      allPoints.add(
        ExerciseSessionPoint(
          date: raw.session.date,
          workoutId: raw.session.id,
          workoutTitle: raw.session.title,
          workingSets: raw.workingSets,
          estimated1Rm: raw.estimated1Rm,
          tonnage: raw.tonnage,
          maxWeight: raw.maxWeight,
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
      avgSleepScore: avgSleepScore,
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
    required double? avgSleepScore,
  }) {
    if (points.isEmpty) {
      return [
        ExerciseInsight(
          title: 'Немає тренувань за період',
          description:
              'За період «${period.label}» робочі підходи у цій вправі не знайдено. Спробуйте обрати ширший період (90 днів або Весь час).',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    if (points.length == 1) {
      return const [
        ExerciseInsight(
          title: 'Початкова точка зафіксована',
          description:
              'Поки є 1 тренування з цією вправою. Проведіть ще 1–2 сесії, щоб графік і система проаналізували динаміку прогресії.',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    final List<ExerciseInsight> list = [];
    final first = points.first;
    final last = points.last;

    if (isBodyweightMode) {
      final deltaReps = last.maxReps - first.maxReps;
      final pct = first.maxReps > 0 ? (deltaReps / first.maxReps) * 100.0 : 0.0;
      if (deltaReps > 0) {
        list.add(
          ExerciseInsight(
            title: 'Прогрес витривалості та сили (+$deltaReps повт.)',
            description:
                'За ${period.label.toLowerCase()} ваш максимум повторень у робочому сеті виріс на +${pct.toStringAsFixed(1)}% (з ${first.maxReps} до ${last.maxReps}).',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaReps == 0 && last.totalReps > first.totalReps) {
        final volDiff = last.totalReps - first.totalReps;
        list.add(
          ExerciseInsight(
            title: 'Росте сумарний об\'єм (+$volDiff повт.)',
            description:
                'Максимум в одному підході стабільний (${last.maxReps} повт.), але сумарна кількість повторень за тренування зросла з ${first.totalReps} до ${last.totalReps}.',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (deltaReps < 0) {
        list.add(
          ExerciseInsight(
            title: 'Невеликий спад повторень ($deltaReps)',
            description:
                'Останній результат (${last.maxReps} повт.) нижчий за старт періоду (${first.maxReps} повт.). Перевірте рівень втоми та сон перед залом.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      } else {
        list.add(
          ExerciseInsight(
            title: 'Стабільний результат (${last.maxReps} повт.)',
            description:
                'Показник повторень тримається на одному рівні. Спробуйте додати 1–2 повтори в першому робочому сеті або додатковий підхід.',
            severity: ExerciseInsightSeverity.info,
          ),
        );
      }
    } else {
      final delta1Rm = last.estimated1Rm - first.estimated1Rm;
      final pct = first.estimated1Rm > 0 ? (delta1Rm / first.estimated1Rm) * 100.0 : 0.0;

      if (delta1Rm >= 0.5) {
        list.add(
          ExerciseInsight(
            title: 'Прогресія навантаження (+${pct.toStringAsFixed(1)}%)',
            description:
                'За ${period.label.toLowerCase()} ваш розрахунковий 1ПМ зріс на +${delta1Rm.toStringAsFixed(1)} кг (з ${first.estimated1Rm.toStringAsFixed(1)} до ${last.estimated1Rm.toStringAsFixed(1)} кг).',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (delta1Rm <= -1.0) {
        list.add(
          ExerciseInsight(
            title: 'Тимчасове зниження 1ПМ (${delta1Rm.toStringAsFixed(1)} кг)',
            description:
                'Розрахунковий максимум знизився з ${first.estimated1Rm.toStringAsFixed(1)} до ${last.estimated1Rm.toStringAsFixed(1)} кг. Можливо, накопичилася втома або був легкий розвантажувальний день.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      } else {
        list.add(
          ExerciseInsight(
            title: 'Силове плато (~${last.estimated1Rm.toStringAsFixed(1)} кг 1ПМ)',
            description:
                'Силові показники останнім часом стабільні. Для прориву спробуйте додати +1–2 повторення або +1.25–2.5 кг на першому робочому підході.',
            severity: ExerciseInsightSeverity.info,
          ),
        );
      }

      // Перевірка "прихованого прогресу" (вага та сама, але ростуть повтори / тоннаж / 1ПМ)
      if ((last.maxWeight - first.maxWeight).abs() < 0.1 && last.estimated1Rm > first.estimated1Rm + 0.4) {
        list.add(
          ExerciseInsight(
            title: 'Прихований ріст за рахунок повторень',
            description:
                'Вага снаряда лишилась незмінною (${last.maxWeight.toStringAsFixed(1).replaceAll('.0', '')} кг), але за рахунок більшої кількості повторів 1ПМ виріс.',
            severity: ExerciseInsightSeverity.good,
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
          : last.estimated1Rm >= first.estimated1Rm;

      if (hasProgressed && recentAvg >= 75) {
        list.add(
          ExerciseInsight(
            title: 'Здорова прогресія без перевтоми',
            description:
                'Останні тренування проходять на тлі якісного відновлення (середня оцінка сну перед ними: ${recentAvg.round()}/100).',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      } else if (recentAvg < 65) {
        list.add(
          ExerciseInsight(
            title: 'Сон обмежує силовий потенціал',
            description:
                'Перед останніми ${recentWithSleep.length} тренуваннями середній бал сну був лише ${recentAvg.round()}/100. Покращення сну допоможе швидше додати робочу вагу.',
            severity: ExerciseInsightSeverity.warning,
          ),
        );
      }
    } else if (avgSleepScore == null) {
      // Якщо немає даних сну — коротке нейтральне нагадування не потрібне, або залишаємо чистим
      final maxTonnage = points.map((p) => p.tonnage).reduce(math.max);
      if (!isBodyweightMode && maxTonnage > 0) {
        list.add(
          ExerciseInsight(
            title: 'Піковий тоннаж у періоді: ${maxTonnage.toStringAsFixed(0)} кг',
            description:
                'Синхронізуйте сон у вкладці «Здоров\'я», щоб бачити вплив відновлення на силову прогресію.',
            severity: ExerciseInsightSeverity.info,
          ),
        );
      }
    }

    return list;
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
  final double estimated1Rm;
  final double tonnage;
  final double maxWeight;
  final int maxReps;
  final int totalReps;
  final int? sleepScore;
  final Duration? sleepDuration;

  const _RawSessionData({
    required this.session,
    required this.workingSets,
    required this.estimated1Rm,
    required this.tonnage,
    required this.maxWeight,
    required this.maxReps,
    required this.totalReps,
    this.sleepScore,
    this.sleepDuration,
  });
}
