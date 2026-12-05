import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/features/analytics/domain/entities/exercise_progress.dart';
import 'package:my_android_app/features/analytics/domain/services/exercise_progress_calculator.dart';
import 'package:my_android_app/features/health/domain/entities/sleep_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_enums.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_set.dart';

StrengthWorkoutSession _strengthSession({
  required String id,
  required DateTime date,
  required String exerciseName,
  required EquipmentType equipment,
  required List<WorkoutSet> sets,
}) {
  return StrengthWorkoutSession(
    id: id,
    title: 'Силове $id',
    date: date,
    durationMinutes: 50,
    exercises: [
      WorkoutExercise(
        id: 'ex-$id',
        name: exerciseName,
        equipment: equipment,
        sets: sets,
      ),
    ],
  );
}

void main() {
  group('ExerciseProgressCalculator', () {
    test('calculates Epley 1RM accurately (including 1 rep boundary)', () {
      expect(ExerciseProgressCalculator.calculateEpley1Rm(100, 1), 100.0);
      expect(ExerciseProgressCalculator.calculateEpley1Rm(60, 10), closeTo(80.0, 0.01));
      expect(ExerciseProgressCalculator.calculateEpley1Rm(0, 10), 0.0);
    });

    test('filters out warmup sets, separates equipment, and detects hidden rep progress', () {
      final now = DateTime(2026, 12, 5, 18, 0);

      final workouts = [
        // 20 днів тому: Жим 50 кг на 6 повт. (+ важка розминка 70кг, яка має бути проігнорована!)
        _strengthSession(
          id: 'w1',
          date: DateTime(2026, 11, 15, 18, 0),
          exerciseName: 'Жим штанги лежачи',
          equipment: EquipmentType.barbell,
          sets: const [
            WorkoutSet(weight: 70, reps: 1, category: SetCategory.warmup),
            WorkoutSet(weight: 50, reps: 6, category: SetCategory.working),
            WorkoutSet(weight: 50, reps: 5, category: SetCategory.working),
          ],
        ),
        // 5 днів тому: Та сама назва, але з гантелями -> має бути окремою вправою
        _strengthSession(
          id: 'w_db',
          date: DateTime(2026, 11, 30, 18, 0),
          exerciseName: 'Жим штанги лежачи',
          equipment: EquipmentType.dumbbells,
          sets: const [
            WorkoutSet(weight: 22, reps: 10, category: SetCategory.working),
          ],
        ),
        // Сьогодні: Та сама вага 50 кг, але вже 8 повторень -> ріст 1ПМ без зміни ваги на штанзі!
        _strengthSession(
          id: 'w2',
          date: DateTime(2026, 12, 5, 17, 0),
          exerciseName: 'Жим штанги лежачи',
          equipment: EquipmentType.barbell,
          sets: const [
            WorkoutSet(weight: 30, reps: 12, category: SetCategory.warmup),
            WorkoutSet(weight: 50, reps: 8, category: SetCategory.working),
            WorkoutSet(weight: 50, reps: 8, category: SetCategory.working),
          ],
        ),
      ];

      final sleepSessions = [
        SleepSession(
          startTime: DateTime(2026, 11, 14, 22, 45),
          endTime: DateTime(2026, 11, 15, 7, 0),
          totalDuration: const Duration(hours: 8, minutes: 15),
          deepSleep: const Duration(minutes: 90),
          remSleep: const Duration(minutes: 105),
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 4, 22, 50),
          endTime: DateTime(2026, 12, 5, 6, 55),
          totalDuration: const Duration(hours: 8, minutes: 5),
          deepSleep: const Duration(minutes: 95),
          remSleep: const Duration(minutes: 105),
        ),
      ];

      final available = ExerciseProgressCalculator.extractAvailableExercises(workouts);
      expect(available.length, 2);

      final barbellKey = available.firstWhere(
        (e) => e.equipment == EquipmentType.barbell,
      );
      expect(barbellKey.sessionsCount, 2);

      final analytics = ExerciseProgressCalculator.analyze(
        exerciseKey: barbellKey,
        period: ExerciseProgressPeriod.thirtyDays,
        workouts: workouts,
        sleepSessions: sleepSessions,
        now: now,
      );

      expect(analytics.isBodyweightMode, isFalse);
      expect(
        analytics.availableMetrics,
        const [ExerciseProgressMetric.maxWeight, ExerciseProgressMetric.maxReps],
      );
      expect(analytics.points.length, 2);

      // w1: 50 * (1 + 6/30) = 60.0 (розминка 70кг ігнорується!)
      expect(analytics.points[0].estimated1Rm, closeTo(60.0, 0.1));
      expect(analytics.points[0].maxWeight, 50.0);
      expect(analytics.points[0].bestSet.weight, 50.0);
      expect(analytics.points[0].bestSet.reps, 6);
      expect(analytics.points[0].isPersonalRecord, isTrue);

      // w2: 50 * (1 + 8/30) = 63.3, maxWeight = 50, repsAtMaxWeight = 8 (діапазон 8-12 -> рекомендація підвищити вагу!)
      expect(analytics.points[1].estimated1Rm, closeTo(63.3, 0.1));
      expect(analytics.points[1].maxWeight, 50.0);
      expect(analytics.points[1].repsAtMaxWeight, 8);
      expect(analytics.points[1].isPersonalRecord, isTrue);
      expect(analytics.avgSleepScore, greaterThanOrEqualTo(80));

      expect(
        analytics.insights.any((i) => i.title.contains('підвищувати робочу вагу')),
        isTrue,
      );
      expect(
        analytics.insights.any((i) => i.title.contains('Прогрес у повтореннях')),
        isTrue,
      );
      expect(
        analytics.insights.any((i) => i.title.contains('без перевтоми')),
        isTrue,
      );
    });

    test('switches to reps metrics automatically for bodyweight exercises with weight == 0', () {
      final now = DateTime(2026, 12, 5, 18, 0);
      final workouts = [
        _strengthSession(
          id: 'bw1',
          date: DateTime(2026, 11, 10, 18, 0),
          exerciseName: 'Підтягування',
          equipment: EquipmentType.bodyweight,
          sets: const [
            WorkoutSet(weight: 0, reps: 8, category: SetCategory.working),
            WorkoutSet(weight: 0, reps: 7, category: SetCategory.working),
          ],
        ),
        _strengthSession(
          id: 'bw2',
          date: DateTime(2026, 12, 4, 18, 0),
          exerciseName: 'Підтягування',
          equipment: EquipmentType.bodyweight,
          sets: const [
            WorkoutSet(weight: 0, reps: 11, category: SetCategory.working),
            WorkoutSet(weight: 0, reps: 9, category: SetCategory.working),
          ],
        ),
      ];

      final available = ExerciseProgressCalculator.extractAvailableExercises(workouts);
      final analytics = ExerciseProgressCalculator.analyze(
        exerciseKey: available.first,
        period: ExerciseProgressPeriod.ninetyDays,
        workouts: workouts,
        sleepSessions: const [],
        now: now,
      );

      expect(analytics.isBodyweightMode, isTrue);
      expect(
        analytics.availableMetrics,
        const [ExerciseProgressMetric.maxReps, ExerciseProgressMetric.totalReps],
      );
      expect(analytics.points[0].maxReps, 8);
      expect(analytics.points[0].totalReps, 15);
      expect(analytics.points[1].maxReps, 11);
      expect(analytics.points[1].totalReps, 20);
      expect(analytics.allTimeBestReps, 11);
      expect(analytics.insights.any((i) => i.title.contains('+3 повт.')), isTrue);
    });
  });
}
