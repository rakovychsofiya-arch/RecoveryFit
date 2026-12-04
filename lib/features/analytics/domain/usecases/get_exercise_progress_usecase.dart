import '../../../health/domain/entities/sleep_session.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';

class ExerciseProgressSourceData {
  final List<WorkoutSession> workouts;
  final List<SleepSession> sleepSessions;

  const ExerciseProgressSourceData({
    required this.workouts,
    required this.sleepSessions,
  });
}

class GetExerciseProgressUseCase {
  final WorkoutRepository workoutRepository;
  final HealthRepository healthRepository;

  GetExerciseProgressUseCase({
    required this.workoutRepository,
    required this.healthRepository,
  });

  Future<ExerciseProgressSourceData> call() async {
    final workouts = await workoutRepository.getWorkouts();
    final strengthWorkouts = workouts.whereType<StrengthWorkoutSession>().toList();

    if (strengthWorkouts.isEmpty) {
      return ExerciseProgressSourceData(
        workouts: workouts,
        sleepSessions: const [],
      );
    }

    // Визначаємо діапазон дат силових тренувань (але не більше 120 днів для сну, щоб Health Connect був швидким)
    DateTime minDate = strengthWorkouts.first.date;
    DateTime maxDate = strengthWorkouts.first.date;
    for (final w in strengthWorkouts) {
      if (w.date.isBefore(minDate)) minDate = w.date;
      if (w.date.isAfter(maxDate)) maxDate = w.date;
    }

    final now = DateTime.now();
    final earliestAllowed = now.subtract(const Duration(days: 120));
    final sleepStart = (minDate.isBefore(earliestAllowed) ? earliestAllowed : minDate)
        .subtract(const Duration(days: 1));
    final sleepEnd = DateTime(maxDate.year, maxDate.month, maxDate.day, 23, 59, 59);

    List<SleepSession> sleepSessions = const [];
    try {
      sleepSessions = await healthRepository.getSleepSessions(
        startDate: sleepStart,
        endDate: sleepEnd,
      );
    } catch (_) {
      // Якщо Health Connect недоступний, силова аналітика все одно працює коректно
      sleepSessions = const [];
    }

    return ExerciseProgressSourceData(
      workouts: workouts,
      sleepSessions: sleepSessions,
    );
  }
}
