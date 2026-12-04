import '../../../health/domain/repositories/health_repository.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';
import '../entities/recovery_calendar.dart';
import '../services/recovery_calendar_calculator.dart';

class GetRecoveryCalendarUseCase {
  final HealthRepository healthRepository;
  final WorkoutRepository workoutRepository;

  GetRecoveryCalendarUseCase({
    required this.healthRepository,
    required this.workoutRepository,
  });

  Future<RecoveryCalendarMonth> call(DateTime month) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(month.year, month.month, 1);
    final nextMonthStart = DateTime(month.year, month.month + 1, 1);
    final monthEndDay = nextMonthStart.subtract(const Duration(days: 1));
    final effectiveEndDay = monthEndDay.isAfter(today) ? today : monthEndDay;

    if (monthStart.isAfter(today)) {
      return RecoveryCalendarCalculator.buildMonth(
        month: monthStart,
        now: now,
        sleepSessions: const [],
        stepsByDay: const {},
        workouts: const [],
      );
    }

    // Починаємо на 6 годин раніше (18:00 останнього дня попереднього місяця), щоб сон 1-го числа врахувався
    final sleepStart = monthStart.subtract(const Duration(hours: 6));
    final sleepEnd = DateTime(
      effectiveEndDay.year,
      effectiveEndDay.month,
      effectiveEndDay.day,
      23,
      59,
      59,
    );

    final sleepFuture = healthRepository.getSleepSessions(
      startDate: sleepStart,
      endDate: sleepEnd,
    );
    final stepsFuture = healthRepository.getStepsByDayRange(
      startDate: monthStart,
      endDate: effectiveEndDay,
    );
    final workoutsFuture = workoutRepository.getWorkouts();

    final sleepSessions = await sleepFuture;
    final stepsByDay = await stepsFuture;
    final workouts = await workoutsFuture;

    return RecoveryCalendarCalculator.buildMonth(
      month: monthStart,
      now: now,
      sleepSessions: sleepSessions,
      stepsByDay: stepsByDay,
      workouts: workouts,
    );
  }
}
