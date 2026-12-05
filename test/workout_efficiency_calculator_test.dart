import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/core/database/default_exercises_data.dart';
import 'package:my_android_app/features/analytics/domain/entities/exercise_progress.dart';
import 'package:my_android_app/features/analytics/domain/entities/workout_efficiency.dart';
import 'package:my_android_app/features/analytics/domain/services/workout_efficiency_calculator.dart';
import 'package:my_android_app/features/workouts/domain/entities/exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_enums.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_set.dart';

List<Exercise> _seedToEntities() {
  return defaultExercisesCatalog.map((s) {
    final eq = EquipmentType.values.firstWhere((e) => e.name == s.equipment);
    return Exercise(
      id: s.name,
      name: s.name,
      category: s.category,
      equipment: eq,
      description: s.description,
      primaryMuscles: s.primaryMuscles,
      secondaryMuscles: s.secondaryMuscles,
    );
  }).toList();
}

void main() {
  final catalog = _seedToEntities();

  group('WorkoutEfficiencyCalculator', () {
    test('classifies legs, upper, and mixed (upper+lower) workouts accurately', () {
      final legWorkout = StrengthWorkoutSession(
        id: 'legs1',
        title: 'День ніг',
        date: DateTime(2026, 12, 1),
        durationMinutes: 50,
        avgHeartRate: 140,
        exercises: const [
          WorkoutExercise(
            id: 'e1',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(weight: 60, reps: 10, category: SetCategory.working),
              WorkoutSet(weight: 60, reps: 10, category: SetCategory.working),
            ],
          ),
          WorkoutExercise(
            id: 'e2',
            name: 'Жим ногами в тренажері',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(weight: 100, reps: 12, category: SetCategory.working),
            ],
          ),
        ],
      );

      final upperWorkout = StrengthWorkoutSession(
        id: 'upper1',
        title: 'Спина + Груди',
        date: DateTime(2026, 12, 2),
        durationMinutes: 45,
        avgHeartRate: 120,
        exercises: const [
          WorkoutExercise(
            id: 'e3',
            name: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(weight: 45, reps: 10, category: SetCategory.working),
            ],
          ),
          WorkoutExercise(
            id: 'e4',
            name: 'Жим штанги лежачи',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(weight: 50, reps: 10, category: SetCategory.working),
            ],
          ),
        ],
      );

      final mixedWorkout = StrengthWorkoutSession(
        id: 'mix1',
        title: 'Full Body (Верх + Низ)',
        date: DateTime(2026, 12, 3),
        durationMinutes: 50,
        avgHeartRate: 132,
        exercises: const [
          WorkoutExercise(
            id: 'e5',
            name: 'Присідання зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(weight: 60, reps: 10, category: SetCategory.working),
              WorkoutSet(weight: 60, reps: 10, category: SetCategory.working),
            ],
          ),
          WorkoutExercise(
            id: 'e6',
            name: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(weight: 45, reps: 10, category: SetCategory.working),
              WorkoutSet(weight: 45, reps: 10, category: SetCategory.working),
            ],
          ),
        ],
      );

      final map = WorkoutEfficiencyCalculator.indexCatalogByName(catalog);
      expect(
        WorkoutEfficiencyCalculator.classifyWorkoutFocus(legWorkout, map),
        WorkoutFocusCategory.legs,
      );
      expect(
        WorkoutEfficiencyCalculator.classifyWorkoutFocus(upperWorkout, map),
        WorkoutFocusCategory.upper,
      );
      expect(
        WorkoutEfficiencyCalculator.classifyWorkoutFocus(mixedWorkout, map),
        WorkoutFocusCategory.mixed,
      );
    });

    test('omits workouts without watch HR from watchEfPoints and detects EF growth', () {
      final now = DateTime(2026, 12, 5, 18, 0);
      final workouts = [
        // 1. Ноги з годинником: тоннаж 2400 кг за 40 хв (60 кг/хв), ЧСС 150 -> EF = 0.40
        StrengthWorkoutSession(
          id: 'l1',
          title: 'Ноги 1',
          date: DateTime(2026, 11, 20),
          durationMinutes: 40,
          avgHeartRate: 150,
          exercises: const [
            WorkoutExercise(
              id: 'a1',
              name: 'Присідання зі штангою',
              equipment: EquipmentType.barbell,
              sets: [
                WorkoutSet(weight: 80, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 80, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 80, reps: 10, category: SetCategory.working),
              ],
            ),
          ],
        ),
        // 2. Ноги БЕЗ годинника (avgHeartRate: null) -> не має потрапити у watchEfPoints!
        StrengthWorkoutSession(
          id: 'l_no_watch',
          title: 'Ноги без годинника',
          date: DateTime(2026, 11, 25),
          durationMinutes: 45,
          avgHeartRate: null,
          exercises: const [
            WorkoutExercise(
              id: 'a2',
              name: 'Присідання зі штангою',
              equipment: EquipmentType.barbell,
              sets: [
                WorkoutSet(weight: 70, reps: 10, category: SetCategory.working),
              ],
            ),
          ],
        ),
        // 3. Ноги з годинником: більший тоннаж 3000 кг за 40 хв (75 кг/хв) і менший ЧСС 135 -> EF = 0.56
        StrengthWorkoutSession(
          id: 'l2',
          title: 'Ноги 2',
          date: DateTime(2026, 12, 4),
          durationMinutes: 40,
          avgHeartRate: 135,
          exercises: const [
            WorkoutExercise(
              id: 'a3',
              name: 'Присідання зі штангою',
              equipment: EquipmentType.barbell,
              sets: [
                WorkoutSet(weight: 100, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 100, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 100, reps: 10, category: SetCategory.working),
              ],
            ),
          ],
        ),
      ];

      final analytics = WorkoutEfficiencyCalculator.analyze(
        category: WorkoutFocusCategory.legs,
        period: ExerciseProgressPeriod.thirtyDays,
        workouts: workouts,
        catalog: catalog,
        now: now,
      );

      expect(analytics.pointsInCategory.length, 3);
      expect(analytics.watchEfPoints.length, 2);
      expect(analytics.watchEfPoints[0].efficiencyFactor, closeTo(0.40, 0.02));
      expect(analytics.watchEfPoints[1].efficiencyFactor, closeTo(0.56, 0.02));
      expect(analytics.efDeltaPercent, greaterThan(30));
      expect(
        analytics.insights.any((i) => i.title.contains('економічність ССС')),
        isTrue,
      );
    });
  });
}
