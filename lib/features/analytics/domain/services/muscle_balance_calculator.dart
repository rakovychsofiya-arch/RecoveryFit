import 'dart:math' as math;
import '../../../workouts/domain/entities/exercise.dart';
import '../../../workouts/domain/entities/muscle_taxonomy.dart';
import '../../../workouts/domain/entities/workout_enums.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../entities/exercise_progress.dart';
import '../entities/muscle_balance.dart';
import '../entities/sleep_analytics.dart';

class MuscleBalanceCalculator {
  static Map<String, Exercise> indexCatalogByName(List<Exercise> catalog) {
    final Map<String, Exercise> map = {};
    for (final ex in catalog) {
      map[ex.name.trim().toLowerCase()] = ex;
    }
    return map;
  }

  static const List<({String label, List<String> muscles})> _radarAxisGroups = [
    (label: 'Груди', muscles: ['chest']),
    (label: 'Спина', muscles: ['lats', 'middle back', 'lower back', 'traps']),
    (label: 'Плечі', muscles: ['shoulders']),
    (label: 'Руки', muscles: ['biceps', 'triceps', 'forearms']),
    (label: 'Квадриц.', muscles: ['quadriceps']),
    (label: 'Сідниці', muscles: ['glutes', 'abductors']),
    (label: 'Задня ст.', muscles: ['hamstrings', 'adductors']),
    (label: 'Кор', muscles: ['abdominals']),
  ];

  static MuscleBalanceAnalytics analyze({
    required AnalyticsPeriod period,
    required List<WorkoutSession> workouts,
    required List<Exercise> catalog,
    required DateTime now,
  }) {
    final catalogMap = indexCatalogByName(catalog);
    final todayStart = DateTime(now.year, now.month, now.day);
    final cutoff = todayStart.subtract(Duration(days: period.days - 1));

    final strengthSessions = workouts
        .whereType<StrengthWorkoutSession>()
        .where((s) => !s.date.isBefore(cutoff))
        .toList();

    final Map<String, _MuscleAccum> byMuscle = {};
    int totalRawWorkingSets = 0;

    void addLoad(String muscleKey, {required bool isPrimary, required double setTonnage}) {
      final norm = muscleKey.trim().toLowerCase();
      if (norm.isEmpty) return;
      final acc = byMuscle.putIfAbsent(norm, () => _MuscleAccum(norm));
      if (isPrimary) {
        acc.primarySets++;
        acc.effectiveSets += 1.0;
        acc.tonnage += setTonnage;
      } else {
        acc.secondarySets++;
        acc.effectiveSets += 0.5;
        acc.tonnage += setTonnage * 0.5;
      }
    }

    for (final session in strengthSessions) {
      for (final wEx in session.exercises) {
        final workingSets = wEx.sets
            .where((s) => s.category == SetCategory.working && s.reps > 0)
            .toList();
        if (workingSets.isEmpty) continue;

        final catalogEx = catalogMap[wEx.name.trim().toLowerCase()];
        final primaryMuscles = (catalogEx != null && catalogEx.primaryMuscles.isNotEmpty)
            ? catalogEx.primaryMuscles
            : _fallbackPrimaryMuscles(wEx.name);
        final secondaryMuscles = catalogEx?.secondaryMuscles ?? const <String>[];

        if (primaryMuscles.isEmpty && secondaryMuscles.isEmpty) continue;

        for (final set in workingSets) {
          totalRawWorkingSets++;
          final setTonnage = set.weight > 0 ? set.weight * set.reps : 0.0;
          for (final m in primaryMuscles) {
            addLoad(m, isPrimary: true, setTonnage: setTonnage);
          }
          for (final m in secondaryMuscles) {
            addLoad(m, isPrimary: false, setTonnage: setTonnage);
          }
        }
      }
    }

    // 1. Осі павутинки (8 балансних зон)
    final radarAxes = _radarAxisGroups.map((group) {
      double sets = 0.0;
      double tonnage = 0.0;
      for (final m in group.muscles) {
        final acc = byMuscle[m];
        if (acc != null) {
          sets += acc.effectiveSets;
          tonnage += acc.tonnage;
        }
      }
      return MuscleRadarAxis(
        label: group.label,
        effectiveSets: (sets * 10).round() / 10.0,
        tonnage: (tonnage * 10).round() / 10.0,
      );
    }).toList();

    // 2. Детальний список конкретних м'язів, відсортований за ефективними підходами
    final muscleDetails = byMuscle.values
        .map(
          (acc) => MuscleDetailLoad(
            muscleKey: acc.key,
            label: MuscleTaxonomy.label(acc.key),
            effectiveSets: (acc.effectiveSets * 10).round() / 10.0,
            primarySets: acc.primarySets,
            secondarySets: acc.secondarySets,
            tonnage: (acc.tonnage * 10).round() / 10.0,
          ),
        )
        .toList()
      ..sort((a, b) => b.effectiveSets.compareTo(a.effectiveSets));

    // 3. Висновки щодо балансу
    final insights = _buildInsights(
      period: period,
      workoutsCount: strengthSessions.length,
      totalRawWorkingSets: totalRawWorkingSets,
      byMuscle: byMuscle,
      radarAxes: radarAxes,
    );

    return MuscleBalanceAnalytics(
      period: period,
      workoutsCount: strengthSessions.length,
      totalRawWorkingSets: totalRawWorkingSets,
      radarAxes: radarAxes,
      muscleDetails: muscleDetails,
      insights: insights,
    );
  }

  static List<String> _fallbackPrimaryMuscles(String exerciseName) {
    final lower = exerciseName.toLowerCase();
    if (lower.contains('румунськ') || lower.contains('згинан') && lower.contains('ніг')) {
      return const ['hamstrings', 'glutes'];
    }
    if (lower.contains('сіднич') || lower.contains('відведення ноги')) {
      return const ['glutes'];
    }
    if (lower.contains('присід') || lower.contains('жим ногами') || lower.contains('розгинання ніг')) {
      return const ['quadriceps'];
    }
    if (lower.contains('тяга') || lower.contains('підтяг')) {
      return const ['lats'];
    }
    if (lower.contains('жим') && lower.contains('плеч') || lower.contains('мах') || lower.contains('армій')) {
      return const ['shoulders'];
    }
    if (lower.contains('жим') || lower.contains('віджиман') && !lower.contains('зворот')) {
      return const ['chest'];
    }
    if (lower.contains('біцепс') || lower.contains('молотки')) {
      return const ['biceps'];
    }
    if (lower.contains('трицепс') || lower.contains('французьк')) {
      return const ['triceps'];
    }
    if (lower.contains('прес') || lower.contains('планк') || lower.contains('скруч')) {
      return const ['abdominals'];
    }
    return const [];
  }

  static List<ExerciseInsight> _buildInsights({
    required AnalyticsPeriod period,
    required int workoutsCount,
    required int totalRawWorkingSets,
    required Map<String, _MuscleAccum> byMuscle,
    required List<MuscleRadarAxis> radarAxes,
  }) {
    if (totalRawWorkingSets == 0) {
      return [
        ExerciseInsight(
          title: 'Немає силових записів за ${period.label}',
          description:
              'Проведіть хоча б одне силове тренування з робочими підходами, щоб павутинка показала розподіл по групах м\'язів.',
          severity: ExerciseInsightSeverity.info,
        ),
      ];
    }

    final List<ExerciseInsight> list = [];

    double axisSets(String label) =>
        radarAxes.firstWhere((a) => a.label == label).effectiveSets;

    final chest = axisSets('Груди');
    final back = axisSets('Спина');
    final quads = axisSets('Квадриц.');
    final glutes = axisSets('Сідниці');
    final hams = axisSets('Задня ст.');
    final posteriorLegs = glutes + hams;
    final upperTotal = chest + back + axisSets('Плечі') + axisSets('Руки');
    final lowerTotal = quads + posteriorLegs;

    // 1. Баланс Груди vs Спина
    if (chest >= 4 && chest > math.max(1.0, back) * 1.4) {
      list.add(
        ExerciseInsight(
          title: 'Дисбаланс: Груди випереджають Спину',
          description:
              'За останні ${period.label} на груди припало ${_fmt(chest)} робочих підходів, а на спину — лише ${_fmt(back)}. Рекомендується додати тягові вправи для м\'язового балансу та постави.',
          severity: ExerciseInsightSeverity.warning,
        ),
      );
    } else if (back >= 6 && back > math.max(1.0, chest) * 1.8) {
      list.add(
        ExerciseInsight(
          title: 'Сильний акцент на Спину',
          description:
              'За останні ${period.label} на спину припало ${_fmt(back)} підходів, а на груди — ${_fmt(chest)}. Можна додати жими для симетричного розвитку верху.',
          severity: ExerciseInsightSeverity.info,
        ),
      );
    }

    // 2. Баланс спереду/ззаду ніг (Квадрицепс vs Сідниці + Задня стегна)
    if (quads >= 5 && quads > math.max(1.0, posteriorLegs) * 1.4) {
      list.add(
        ExerciseInsight(
          title: 'Мало навантаження на задній ланцюг ніг',
          description:
              'На квадрицепс припало ${_fmt(quads)} підх., тоді як на сідниці й задню поверхню стегна — ${_fmt(posteriorLegs)}. Додайте румунську тягу чи сідничний міст.',
          severity: ExerciseInsightSeverity.warning,
        ),
      );
    }

    // 3. Баланс Верх vs Низ
    if (upperTotal >= 10 && lowerTotal < upperTotal * 0.35) {
      list.add(
        ExerciseInsight(
          title: 'Недозавантажені м\'язи низу тіла',
          description:
              'За останні ${period.label} верх тіла отримав ${_fmt(upperTotal)} підх., а ноги — лише ${_fmt(lowerTotal)}. Додайте тренування ніг для гармонійного прогресу.',
          severity: ExerciseInsightSeverity.warning,
        ),
      );
    } else if (lowerTotal >= 10 && upperTotal < lowerTotal * 0.35) {
      list.add(
        ExerciseInsight(
          title: 'Головний фокус на Ноги та Сідниці',
          description:
              'За останні ${period.label} низ тіла отримав ${_fmt(lowerTotal)} підх., а верх — ${_fmt(upperTotal)}. За потреби додайте 1 день верху (спина, плечі).',
          severity: ExerciseInsightSeverity.info,
        ),
      );
    }

    if (list.isEmpty && workoutsCount >= 2) {
      final topAxis = radarAxes.reduce(
        (a, b) => a.effectiveSets >= b.effectiveSets ? a : b,
      );
      list.add(
        ExerciseInsight(
          title: 'Гармонійний розподіл навантаження',
          description:
              'За ${period.label} м\'язові групи навантажені рівномірно (ключовий акцент: ${topAxis.label} — ${_fmt(topAxis.effectiveSets)} підх.) без критичних перекосів.',
          severity: ExerciseInsightSeverity.good,
        ),
      );
    } else if (list.isEmpty) {
      list.add(
        const ExerciseInsight(
          title: 'Початкова картина м\'язового балансу',
          description:
              'Додайте ще кілька тренувань у цьому періоді, щоб система перевірила баланс між антагоністами (груди/спина, квадрицепс/задня стегна).',
          severity: ExerciseInsightSeverity.info,
        ),
      );
    }

    return list;
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
}

class _MuscleAccum {
  final String key;
  int primarySets = 0;
  int secondarySets = 0;
  double effectiveSets = 0.0;
  double tonnage = 0.0;

  _MuscleAccum(this.key);
}
