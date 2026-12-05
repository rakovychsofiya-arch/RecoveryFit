import '../../../workouts/domain/entities/exercise.dart';
import '../../../workouts/domain/entities/muscle_taxonomy.dart';
import '../../../workouts/domain/entities/workout_enums.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../entities/exercise_progress.dart';
import '../entities/workout_efficiency.dart';

class WorkoutEfficiencyCalculator {
  static const String scientificBasisText =
      '• Cardiac Cost (Пер-Олоф Остранд, Едвард Койл): при адаптації серцево-судинної системи зростає ударний об\'єм серця — щоб перемістити той самий тоннаж за хвилину, серцю потрібно менше скорочень.\n'
      '• Efficiency Factor (Joe Friel, адаптовано під силові тренування): EF = (Тоннаж / Тривалість у хв) / ЧСС_сер. Що вищий EF в одній категорії (Ноги чи Верх), то вища економічність організму.\n'
      '• Наукове підтвердження (João et al., 2021; Foster et al., 2001): поєднання зовнішнього об\'єму (External Load — тоннаж) та внутрішньої реакції (Internal Load — пульс) дозволяє вчасно помітити адаптацію або приховану перевтому.';

  static Map<String, Exercise> indexCatalogByName(List<Exercise> catalog) {
    final Map<String, Exercise> map = {};
    for (final ex in catalog) {
      map[ex.name.trim().toLowerCase()] = ex;
    }
    return map;
  }

  /// Класифікує силове тренування на Ноги / Верх / Верх + Низ
  static WorkoutFocusCategory classifyWorkoutFocus(
    StrengthWorkoutSession session,
    Map<String, Exercise> catalogByName,
  ) {
    int lowerSets = 0;
    int upperSets = 0;

    for (final wEx in session.exercises) {
      final workingCount = wEx.sets
          .where((s) => s.category == SetCategory.working && s.reps > 0)
          .length;
      if (workingCount == 0) continue;

      final catalogEx = catalogByName[wEx.name.trim().toLowerCase()];
      final region = _resolveExerciseBodyRegion(wEx.name, catalogEx);

      if (region == BodyRegion.lower) {
        lowerSets += workingCount;
      } else if (region == BodyRegion.upper) {
        upperSets += workingCount;
      } else {
        // Вправи на прес/кор вважаємо частиною верхньої половини або нейтральними;
        // якщо в тренуванні немає ніг, вони природно лишаються у категорії Верх
        upperSets += workingCount;
      }
    }

    final total = lowerSets + upperSets;
    if (total == 0) return WorkoutFocusCategory.upper;

    final lowerRatio = lowerSets / total;
    if (lowerRatio >= 0.75) return WorkoutFocusCategory.legs;
    if (lowerRatio <= 0.25) return WorkoutFocusCategory.upper;
    return WorkoutFocusCategory.mixed;
  }

  static BodyRegion _resolveExerciseBodyRegion(String name, Exercise? catalogEx) {
    if (catalogEx != null) {
      if (catalogEx.category == 'Ноги') return BodyRegion.lower;
      if (catalogEx.primaryMuscles.isNotEmpty) {
        final hasLower = catalogEx.primaryMuscles
            .any((m) => MuscleTaxonomy.regionForMuscle(m) == BodyRegion.lower);
        final hasUpper = catalogEx.primaryMuscles
            .any((m) => MuscleTaxonomy.regionForMuscle(m) == BodyRegion.upper);
        if (hasLower && !hasUpper) return BodyRegion.lower;
        if (hasUpper && !hasLower) return BodyRegion.upper;
      }
      if (catalogEx.category == 'Кор') return BodyRegion.core;
      return BodyRegion.upper;
    }

    // Fallback за ключовими словами для кастомних вправ
    final lower = name.toLowerCase();
    const legKeywords = [
      'присід',
      'присед',
      'румунськ',
      'станова',
      'сіднич',
      'стегн',
      'ніг',
      'ногами',
      'ногу',
      'випад',
      'ікр',
      'гіперекстензі',
      'квадрицепс',
    ];
    for (final kw in legKeywords) {
      if (lower.contains(kw)) return BodyRegion.lower;
    }
    return BodyRegion.upper;
  }

  /// Обирає категорію за замовчуванням: та, де найбільше тренувань із годинником (або взагалі тренувань)
  static WorkoutFocusCategory pickDefaultCategory({
    required List<WorkoutSession> workouts,
    required List<Exercise> catalog,
  }) {
    final catalogMap = indexCatalogByName(catalog);
    final strength = workouts.whereType<StrengthWorkoutSession>().toList();
    if (strength.isEmpty) return WorkoutFocusCategory.legs;

    final Map<WorkoutFocusCategory, int> watchCounts = {
      for (final c in WorkoutFocusCategory.values) c: 0,
    };
    final Map<WorkoutFocusCategory, int> totalCounts = {
      for (final c in WorkoutFocusCategory.values) c: 0,
    };

    for (final s in strength) {
      final point = _buildPoint(s, catalogMap);
      if (point == null) continue;
      totalCounts[point.focus] = (totalCounts[point.focus] ?? 0) + 1;
      if (point.hasWatchMetrics) {
        watchCounts[point.focus] = (watchCounts[point.focus] ?? 0) + 1;
      }
    }

    WorkoutFocusCategory best = WorkoutFocusCategory.legs;
    int bestWatch = -1;
    int bestTotal = -1;

    for (final cat in WorkoutFocusCategory.values) {
      final w = watchCounts[cat] ?? 0;
      final t = totalCounts[cat] ?? 0;
      if (w > bestWatch || (w == bestWatch && t > bestTotal)) {
        bestWatch = w;
        bestTotal = t;
        best = cat;
      }
    }
    return best;
  }

  static WorkoutEfficiencyAnalytics analyze({
    required WorkoutFocusCategory category,
    required ExerciseProgressPeriod period,
    required List<WorkoutSession> workouts,
    required List<Exercise> catalog,
    required DateTime now,
  }) {
    final catalogMap = indexCatalogByName(catalog);
    final strength = workouts.whereType<StrengthWorkoutSession>().toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Фільтрація по періоду
    final List<StrengthWorkoutSession> inPeriod;
    if (period == ExerciseProgressPeriod.allTime) {
      inPeriod = strength;
    } else {
      final todayStart = DateTime(now.year, now.month, now.day);
      final cutoff = todayStart.subtract(Duration(days: period.days - 1));
      inPeriod = strength.where((s) => !s.date.isBefore(cutoff)).toList();
    }

    final Map<WorkoutFocusCategory, int> categoryWorkoutCounts = {
      for (final c in WorkoutFocusCategory.values) c: 0,
    };
    final Map<WorkoutFocusCategory, int> categoryWatchCounts = {
      for (final c in WorkoutFocusCategory.values) c: 0,
    };

    final List<WorkoutEfficiencyPoint> pointsInCategory = [];
    for (final session in inPeriod) {
      final point = _buildPoint(session, catalogMap);
      if (point == null) continue;

      categoryWorkoutCounts[point.focus] = (categoryWorkoutCounts[point.focus] ?? 0) + 1;
      if (point.hasWatchMetrics) {
        categoryWatchCounts[point.focus] = (categoryWatchCounts[point.focus] ?? 0) + 1;
      }

      if (point.focus == category) {
        pointsInCategory.add(point);
      }
    }

    final watchEfPoints = pointsInCategory.where((p) => p.hasWatchMetrics).toList();

    final double totalTonnage = pointsInCategory.fold<double>(
      0.0,
      (sum, p) => sum + p.totalTonnage,
    );

    final double? averageEf = watchEfPoints.isEmpty
        ? null
        : watchEfPoints.map((p) => p.efficiencyFactor!).reduce((a, b) => a + b) /
            watchEfPoints.length;

    final double? averageDensity = watchEfPoints.isEmpty
        ? null
        : watchEfPoints.map((p) => p.tonnageDensity!).reduce((a, b) => a + b) /
            watchEfPoints.length;

    final double? averageHeartRate = watchEfPoints.isEmpty
        ? null
        : watchEfPoints.map((p) => p.avgHeartRate!).reduce((a, b) => a + b) /
            watchEfPoints.length;

    double? efDeltaPercent;
    if (watchEfPoints.length >= 2) {
      final firstEf = watchEfPoints.first.efficiencyFactor!;
      final lastEf = watchEfPoints.last.efficiencyFactor!;
      if (firstEf > 0) {
        efDeltaPercent = ((lastEf - firstEf) / firstEf) * 100.0;
      }
    }

    final insights = _buildInsights(
      category: category,
      period: period,
      pointsInCategory: pointsInCategory,
      watchEfPoints: watchEfPoints,
      efDeltaPercent: efDeltaPercent,
      averageEf: averageEf,
    );

    return WorkoutEfficiencyAnalytics(
      selectedCategory: category,
      period: period,
      categoryWorkoutCounts: categoryWorkoutCounts,
      categoryWatchCounts: categoryWatchCounts,
      pointsInCategory: pointsInCategory,
      watchEfPoints: watchEfPoints,
      averageEf: averageEf,
      averageDensity: averageDensity,
      averageHeartRate: averageHeartRate,
      totalTonnage: (totalTonnage * 10).round() / 10.0,
      efDeltaPercent: efDeltaPercent,
      insights: insights,
    );
  }

  static WorkoutEfficiencyPoint? _buildPoint(
    StrengthWorkoutSession session,
    Map<String, Exercise> catalogMap,
  ) {
    double totalTonnage = 0.0;
    int workingSetsCount = 0;

    for (final ex in session.exercises) {
      for (final s in ex.sets) {
        if (s.category == SetCategory.working && s.reps > 0) {
          workingSetsCount++;
          if (s.weight > 0) {
            totalTonnage += s.weight * s.reps;
          }
        }
      }
    }

    if (workingSetsCount == 0) return null;

    final focus = classifyWorkoutFocus(session, catalogMap);
    final duration = session.durationMinutes;
    final hr = session.avgHeartRate;

    double? density;
    double? ef;
    if (totalTonnage > 0 && duration != null && duration > 0) {
      density = totalTonnage / duration;
      if (hr != null && hr > 0) {
        ef = density / hr;
      }
    }

    return WorkoutEfficiencyPoint(
      workoutId: session.id,
      title: session.title,
      date: session.date,
      focus: focus,
      totalTonnage: (totalTonnage * 10).round() / 10.0,
      workingSetsCount: workingSetsCount,
      durationMinutes: duration,
      avgHeartRate: hr,
      caloriesBurned: session.caloriesBurned,
      tonnageDensity: density != null ? (density * 10).round() / 10.0 : null,
      efficiencyFactor: ef != null ? (ef * 100).round() / 100.0 : null,
    );
  }

  static List<ExerciseInsight> _buildInsights({
    required WorkoutFocusCategory category,
    required ExerciseProgressPeriod period,
    required List<WorkoutEfficiencyPoint> pointsInCategory,
    required List<WorkoutEfficiencyPoint> watchEfPoints,
    required double? efDeltaPercent,
    required double? averageEf,
  }) {
    if (pointsInCategory.isEmpty) {
      return [
        ExerciseInsight(
          title: 'Немає тренувань у категорії «${category.label}»',
          description:
              'За період «${period.label}» не знайдено силових тренувань цього типу. Оберіть іншу категорію або розширте період.',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    if (watchEfPoints.isEmpty) {
      return [
        ExerciseInsight(
          title: 'Немає даних пульсу з годинника',
          description:
              'У категорії «${category.label}» є ${pointsInCategory.length} тренувань, але без середнього пульсу або тривалості. Натисніть синхронізацію в «Історії», щоб побачити графік Efficiency Factor.',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    final List<ExerciseInsight> list = [];

    if (watchEfPoints.length == 1) {
      final only = watchEfPoints.first;
      list.add(
        ExerciseInsight(
          title: 'Базова точка EF зафіксована (${only.efficiencyFactor!.toStringAsFixed(2)})',
          description:
              'Щільність тоннажу склала ${only.tonnageDensity!.toStringAsFixed(1)} кг/хв при пульсі ${only.avgHeartRate} bpm. Після 2+ таких тренувань з годинником побачите динаміку серцево-судинної економічності.',
          severity: ExerciseInsightSeverity.info,
        ),
      );
      return list;
    }

    final first = watchEfPoints.first;
    final last = watchEfPoints.last;
    final deltaPct = efDeltaPercent ?? 0.0;

    if (deltaPct >= 4.0) {
      list.add(
        ExerciseInsight(
          title: 'Зростає економічність ССС (EF +${deltaPct.toStringAsFixed(1)}%)',
          description:
              'У категорії «${category.label}» показник EF виріс з ${first.efficiencyFactor!.toStringAsFixed(2)} до ${last.efficiencyFactor!.toStringAsFixed(2)} (при ${last.tonnageDensity!.toStringAsFixed(1)} кг/хв і ${last.avgHeartRate} bpm). Серце виконує той самий чи більший обсяг роботи легше — це ознака метаболічної адаптації.',
          severity: ExerciseInsightSeverity.good,
        ),
      );
    } else if (deltaPct <= -6.0) {
      list.add(
        ExerciseInsight(
          title: 'Підвищена ціна навантаження (EF ${deltaPct.toStringAsFixed(1)}%)',
          description:
              'Економічність у «${category.label}» знизилась із ${first.efficiencyFactor!.toStringAsFixed(2)} до ${last.efficiencyFactor!.toStringAsFixed(2)} — пульс вищий на тій самій щільності тоннажу. Можливе недовідновлення, недосип або занадто короткий відпочинок між підходами.',
          severity: ExerciseInsightSeverity.warning,
        ),
      );
    } else {
      list.add(
        ExerciseInsight(
          title: 'Стабільна серцево-судинна відповідь',
          description:
              'У «${category.label}» ваш Efficiency Factor стабільний (середнє ${averageEf?.toStringAsFixed(2) ?? '—'}). Організм рівно тримає поточне співвідношення тоннажу та пульсу.',
          severity: ExerciseInsightSeverity.info,
        ),
      );
    }

    if (last.tonnageDensity != null && first.tonnageDensity != null) {
      final densityDiff = last.tonnageDensity! - first.tonnageDensity!;
      if (densityDiff > 10 && (last.avgHeartRate ?? 999) <= (first.avgHeartRate ?? 0) + 3) {
        list.add(
          ExerciseInsight(
            title: 'Вища щільність без стрибка пульсу',
            description:
                'Щільність тоннажу виросла (${first.tonnageDensity!.toStringAsFixed(0)} → ${last.tonnageDensity!.toStringAsFixed(0)} кг/хв), а пульс не підскочив — чудова витривалість на тренуванні.',
            severity: ExerciseInsightSeverity.good,
          ),
        );
      }
    }

    return list;
  }
}
