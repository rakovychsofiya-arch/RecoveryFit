import '../../../health/domain/entities/sleep_session.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../entities/readiness_acwr.dart';
import '../services/readiness_acwr_calculator.dart';

class ReadinessAcwrSourceData {
  final List<WorkoutSession> workouts;
  final List<SleepSession> sleepSessions;
  final Map<DateTime, int> stepsByDay;

  const ReadinessAcwrSourceData({
    required this.workouts,
    required this.sleepSessions,
    required this.stepsByDay,
  });
}

class GetReadinessAcwrUseCase {
  final WorkoutRepository workoutRepository;
  final HealthRepository healthRepository;

  GetReadinessAcwrUseCase({
    required this.workoutRepository,
    required this.healthRepository,
  });

  Future<ReadinessAcwrAnalytics> call({DateTime? nowOverride}) async {
    final now = nowOverride ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final workoutsFuture = workoutRepository.getWorkouts();

    // 32 дні сну для точного розрахунку базового нічного пульсу та 3-денного боргу сну
    final sleepStart = today.subtract(const Duration(days: 32, hours: 6));
    Future<List<SleepSession>> safeSleep() async {
      try {
        return await healthRepository.getSleepSessions(
          startDate: sleepStart,
          endDate: now,
        );
      } catch (_) {
        return const [];
      }
    }

    Future<Map<DateTime, int>> safeSteps() async {
      try {
        return await healthRepository.getStepsByDayRange(
          startDate: today.subtract(const Duration(days: 2)),
          endDate: today,
        );
      } catch (_) {
        return const {};
      }
    }

    final results = await Future.wait([
      workoutsFuture,
      safeSleep(),
      safeSteps(),
    ]);

    return ReadinessAcwrCalculator.analyze(
      workouts: results[0] as List<WorkoutSession>,
      sleepSessions: results[1] as List<SleepSession>,
      stepsByDay: results[2] as Map<DateTime, int>,
      now: now,
    );
  }
}
