import 'package:flutter_test/flutter_test.dart';
import 'package:recovery_fit/core/database/default_exercises_data.dart';
import 'package:recovery_fit/features/analytics/domain/entities/sleep_analytics.dart';
import 'package:recovery_fit/features/analytics/domain/services/muscle_balance_calculator.dart';
import 'package:recovery_fit/features/workouts/domain/entities/exercise.dart';
import 'package:recovery_fit/features/workouts/domain/entities/workout_enums.dart';
import 'package:recovery_fit/features/workouts/domain/entities/workout_exercise.dart';
import 'package:recovery_fit/features/workouts/domain/entities/workout_session.dart';
import 'package:recovery_fit/features/workouts/domain/entities/workout_set.dart';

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

  group('MuscleBalanceCalculator', () {
    test('weights primary muscles at 1.0 and secondary muscles at 0.5 and detects chest-back imbalance', () {
      final now = DateTime(2026, 12, 5, 18, 0);
      final workouts = [
        // 8 робочих сетів на груди (при цьому secondary shoulders/triceps отримують 8 * 0.5 = 4.0)
        // і лише 2 робочих сети на спину -> дисбаланс!
        StrengthWorkoutSession(
          id: 'chest_heavy',
          title: 'Жимовий день',
          date: DateTime(2026, 12, 2),
          durationMinutes: 50,
          exercises: const [
            WorkoutExercise(
              id: 'w1',
              name: 'Жим штанги лежачи',
              equipment: EquipmentType.barbell,
              sets: [
                // Розминка ігнорується!
                WorkoutSet(weight: 30, reps: 12, category: SetCategory.warmup),
                WorkoutSet(weight: 50, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 50, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 50, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 50, reps: 10, category: SetCategory.working),
              ],
            ),
            WorkoutExercise(
              id: 'w2',
              name: 'Метелик на груди (Pec-Deck)',
              equipment: EquipmentType.machine,
              sets: [
                WorkoutSet(weight: 40, reps: 12, category: SetCategory.working),
                WorkoutSet(weight: 40, reps: 12, category: SetCategory.working),
                WorkoutSet(weight: 40, reps: 12, category: SetCategory.working),
                WorkoutSet(weight: 40, reps: 12, category: SetCategory.working),
              ],
            ),
            WorkoutExercise(
              id: 'w3',
              name: 'Тяга верхнього блоку до грудей',
              equipment: EquipmentType.machine,
              sets: [
                WorkoutSet(weight: 40, reps: 10, category: SetCategory.working),
                WorkoutSet(weight: 40, reps: 10, category: SetCategory.working),
              ],
            ),
          ],
        ),
      ];

      final analytics = MuscleBalanceCalculator.analyze(
        period: AnalyticsPeriod.twoWeeks,
        workouts: workouts,
        catalog: catalog,
        now: now,
      );

      expect(analytics.hasData, isTrue);
      expect(analytics.totalRawWorkingSets, 10);
      expect(analytics.radarAxes.length, 8);

      final chestAxis = analytics.radarAxes.firstWhere((a) => a.label == 'Груди');
      expect(chestAxis.effectiveSets, 8.0);

      // Тяга верхнього блоку (2 сети): primary = lats (2.0), secondary = middle back (2*0.5=1.0), biceps (1.0), shoulders (1.0)
      final backAxis = analytics.radarAxes.firstWhere((a) => a.label == 'Спина');
      expect(backAxis.effectiveSets, 3.0); // 2.0 (lats) + 1.0 (middle back)

      final tricepsDetail = analytics.muscleDetails.firstWhere((m) => m.muscleKey == 'triceps');
      expect(tricepsDetail.primarySets, 0);
      expect(tricepsDetail.secondarySets, 4);
      expect(tricepsDetail.effectiveSets, 2.0); // 4 * 0.5

      expect(
        analytics.insights.any((i) => i.title.contains('Груди випереджають Спину')),
        isTrue,
      );
      expect(
        analytics.insights.any((i) => i.title.contains('Недозавантажені м\'язи низу')),
        isTrue,
      );
    });

    test('ignores unrecognized custom exercises without inflating chest', () {
      final now = DateTime(2026, 12, 5, 18, 0);
      final workouts = [
        StrengthWorkoutSession(
          id: 'custom_unknown',
          title: 'Реабілітація',
          date: DateTime(2026, 12, 4),
          durationMinutes: 30,
          exercises: const [
            WorkoutExercise(
              id: 'u1',
              name: 'Вправа на рівновагу та координацію',
              equipment: EquipmentType.bodyweight,
              sets: [
                WorkoutSet(weight: 0, reps: 15, category: SetCategory.working),
                WorkoutSet(weight: 0, reps: 15, category: SetCategory.working),
              ],
            ),
          ],
        ),
      ];

      final analytics = MuscleBalanceCalculator.analyze(
        period: AnalyticsPeriod.twoWeeks,
        workouts: workouts,
        catalog: catalog,
        now: now,
      );

      expect(analytics.hasData, isFalse);
      expect(analytics.totalRawWorkingSets, 0);
      expect(analytics.muscleDetails, isEmpty);
      final chestAxis = analytics.radarAxes.firstWhere((a) => a.label == 'Груди');
      expect(chestAxis.effectiveSets, 0.0);
    });
  });
}
