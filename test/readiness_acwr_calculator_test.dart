import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/features/analytics/domain/entities/readiness_acwr.dart';
import 'package:my_android_app/features/analytics/domain/services/readiness_acwr_calculator.dart';
import 'package:my_android_app/features/health/domain/entities/sleep_session.dart';
import 'package:my_android_app/features/health/domain/services/demo_health_data_generator.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_enums.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_set.dart';
import 'package:my_android_app/features/workouts/domain/services/demo_workouts_builder.dart';

SleepSession _buildNight({
  required DateTime wakeDay,
  required int durationMinutes,
  required int avgHr,
  int deepPct = 18,
  int remPct = 22,
}) {
  final end = DateTime(wakeDay.year, wakeDay.month, wakeDay.day, 7, 15);
  final start = end.subtract(Duration(minutes: durationMinutes));
  final deep = (durationMinutes * deepPct / 100).round();
  final rem = (durationMinutes * remPct / 100).round();
  final light = durationMinutes - deep - rem;
  return SleepSession(
    startTime: start,
    endTime: end,
    totalDuration: Duration(minutes: durationMinutes),
    deepSleep: Duration(minutes: deep),
    remSleep: Duration(minutes: rem),
    lightSleep: Duration(minutes: light),
    avgHeartRate: avgHr,
  );
}

void main() {
  group('ReadinessAcwrCalculator', () {
    test('returns high readiness when sleep is optimal, night HR is calm, and recent load is light', () {
      final now = DateTime(2026, 12, 6, 9, 0);
      final sleeps = List.generate(
        10,
        (i) => _buildNight(
          wakeDay: now.subtract(Duration(days: i)),
          durationMinutes: 470, // 7h 50m
          avgHr: i == 0 ? 55 : 58, // нижчий пульс минулої ночі
        ),
      );

      final result = ReadinessAcwrCalculator.analyze(
        workouts: const [],
        sleepSessions: sleeps,
        stepsByDay: {DateTime(2026, 12, 5): 6500},
        now: now,
      );

      expect(result.readiness.hasData, isTrue);
      expect(result.readiness.score!, greaterThanOrEqualTo(80));
      expect(result.readiness.level, ReadinessLevel.high);
      expect(result.readiness.sleepDebtMinutes, 0);
    });

    test('drops readiness significantly on sleep debt, elevated night HR, and heavy recent strain', () {
      final now = DateTime(2026, 12, 6, 9, 0);
      final sleeps = <SleepSession>[
        // Попередні 7 ночей — спокійна база 56 bpm по 8 год
        for (int i = 3; i < 10; i++)
          _buildNight(
            wakeDay: now.subtract(Duration(days: i)),
            durationMinutes: 480,
            avgHr: 56,
          ),
        // Останні 3 ночі — недосип (5 год) + стрибок нічного пульсу до 65 bpm
        for (int i = 0; i < 3; i++)
          _buildNight(
            wakeDay: now.subtract(Duration(days: i)),
            durationMinutes: 300,
            avgHr: i == 0 ? 66 : 62,
            deepPct: 10,
            remPct: 14,
          ),
      ];

      final heavyYesterday = StrengthWorkoutSession(
        id: 'w_heavy_1',
        title: 'Важкі ноги',
        date: now.subtract(const Duration(days: 1)),
        durationMinutes: 75,
        avgHeartRate: 162,
        exercises: const [
          WorkoutExercise(
            id: 'e1',
            name: 'Присідання зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(weight: 80, reps: 8, category: SetCategory.working),
            ],
          ),
        ],
      );

      final heavyToday = CardioWorkoutSession(
        id: 'w_heavy_2',
        title: 'Інтервальний біг',
        date: now,
        durationMinutes: 45,
        distanceInKm: 7.0,
        avgHeartRate: 165,
      );

      final result = ReadinessAcwrCalculator.analyze(
        workouts: [heavyYesterday, heavyToday],
        sleepSessions: sleeps,
        stepsByDay: {DateTime(2026, 12, 5): 13500},
        now: now,
      );

      expect(result.readiness.hasData, isTrue);
      expect(result.readiness.score!, lessThan(45));
      expect(result.readiness.level, ReadinessLevel.low);
      expect(result.readiness.sleepDebtMinutes, 360);
    });

    test('detects ACWR highRisk (> 1.5) when acute 7d spikes above steady 28d chronic base', () {
      final now = DateTime(2026, 12, 6, 18, 0);
      // Помірна база за 8–27 днів тому (по 1 легкому тренуванню на тиждень)
      final workouts = <WorkoutSession>[
        StretchingWorkoutSession(
          id: 'base_1',
          title: 'Мобільність',
          date: now.subtract(const Duration(days: 24)),
          durationMinutes: 30,
          targetMuscleGroup: 'Спина',
        ),
        StretchingWorkoutSession(
          id: 'base_2',
          title: 'Мобільність',
          date: now.subtract(const Duration(days: 17)),
          durationMinutes: 30,
          targetMuscleGroup: 'Ноги',
        ),
        StretchingWorkoutSession(
          id: 'base_3',
          title: 'Мобільність',
          date: now.subtract(const Duration(days: 10)),
          durationMinutes: 30,
          targetMuscleGroup: 'Плечі',
        ),
        // Різкий сплеск за останні 4 дні: 4 інтенсивні тренування
        for (int d in [4, 3, 2, 1])
          StrengthWorkoutSession(
            id: 'spike_$d',
            title: 'Інтенсивне силове',
            date: now.subtract(Duration(days: d)),
            durationMinutes: 65,
            avgHeartRate: 158,
            exercises: const [
              WorkoutExercise(
                id: 'ex',
                name: 'Присідання',
                equipment: EquipmentType.barbell,
                sets: [
                  WorkoutSet(weight: 60, reps: 10, category: SetCategory.working),
                ],
              ),
            ],
          ),
      ];

      final result = ReadinessAcwrCalculator.analyze(
        workouts: workouts,
        sleepSessions: const [],
        stepsByDay: const {},
        now: now,
      );

      expect(result.currentAcwr, isNotNull);
      expect(result.currentAcwr!, greaterThan(1.5));
      expect(result.acwrZone, AcwrZone.highRisk);
      expect(result.timeline28d.length, 28);
    });

    test('computes sweetSpot ACWR and valid readiness with DemoWorkoutsBuilder + DemoHealthDataGenerator', () {
      final now = DateTime(2026, 12, 6, 12, 0);
      final workouts = DemoWorkoutsBuilder.buildCalibratedSessions(
        now: now,
        existingWorkouts: const [],
        existingTemplates: const [],
      );
      final sleeps = DemoHealthDataGenerator.getSleepSessions(
        startDate: now.subtract(const Duration(days: 32)),
        endDate: now,
        now: now,
      );
      final steps = DemoHealthDataGenerator.getStepsByDayRange(
        startDate: now.subtract(const Duration(days: 2)),
        endDate: now,
        now: now,
      );

      final result = ReadinessAcwrCalculator.analyze(
        workouts: workouts,
        sleepSessions: sleeps,
        stepsByDay: steps,
        now: now,
      );

      expect(result.readiness.hasData, isTrue);
      expect(result.readiness.score, inInclusiveRange(45, 100));
      expect(result.currentAcwr, isNotNull);
      expect(result.currentAcwr!, inInclusiveRange(0.8, 1.45));
      expect(result.workoutsLast7Days, 2);
      expect(result.workoutsLast28Days, 6);
    });
  });
}
