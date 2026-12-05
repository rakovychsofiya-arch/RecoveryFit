import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/features/analytics/domain/entities/recovery_calendar.dart';
import 'package:my_android_app/features/analytics/domain/services/recovery_calendar_calculator.dart';
import 'package:my_android_app/features/health/domain/entities/sleep_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_session.dart';

SleepSession _night({
  required DateTime wakeDay,
  required Duration asleepDuration,
  int deepMinutes = 85,
  int remMinutes = 100,
  int awakeMinutes = 15,
}) {
  final endTime = DateTime(wakeDay.year, wakeDay.month, wakeDay.day, 7, 0);
  final total = asleepDuration + Duration(minutes: awakeMinutes);
  final startTime = endTime.subtract(total);
  final light = asleepDuration - Duration(minutes: deepMinutes + remMinutes);

  return SleepSession(
    startTime: startTime,
    endTime: endTime,
    totalDuration: total,
    deepSleep: Duration(minutes: deepMinutes),
    remSleep: Duration(minutes: remMinutes),
    lightSleep: light.isNegative ? Duration.zero : light,
    awakeSleep: Duration(minutes: awakeMinutes),
  );
}

CardioWorkoutSession _workoutOn(DateTime day, String title) {
  return CardioWorkoutSession(
    id: '${day.toIso8601String()}-$title',
    title: title,
    date: DateTime(day.year, day.month, day.day, 18, 0),
    distanceInKm: 5.0,
    durationMinutes: 35,
  );
}

void main() {
  group('RecoveryCalendarCalculator', () {
    test('classifies all 6 recovery/activity combinations and missing/future days accurately', () {
      final month = DateTime(2026, 12, 1);
      final now = DateTime(2026, 12, 10, 12, 0);

      final sleepSessions = [
        // Day 1: Добрий сон (8г) + тренування -> Ідеальний баланс
        _night(wakeDay: DateTime(2026, 12, 1), asleepDuration: const Duration(hours: 8)),
        // Day 2: Поганий сон (5г 30хв) + тренування -> Тренування + недосип
        _night(
          wakeDay: DateTime(2026, 12, 2),
          asleepDuration: const Duration(hours: 5, minutes: 30),
          deepMinutes: 35,
          remMinutes: 40,
        ),
        // Day 3: Добрий сон (8г) + без тренування + 9500 кроків -> Активний відпочинок
        _night(wakeDay: DateTime(2026, 12, 3), asleepDuration: const Duration(hours: 8)),
        // Day 4: Добрий сон (8г) + без тренування + 3200 кроків -> Якісний відпочинок
        _night(wakeDay: DateTime(2026, 12, 4), asleepDuration: const Duration(hours: 8)),
        // Day 5: Поганий сон (5г 45хв) + без тренування + 10200 кроків -> Втома + висока ходьба
        _night(
          wakeDay: DateTime(2026, 12, 5),
          asleepDuration: const Duration(hours: 5, minutes: 45),
          deepMinutes: 30,
          remMinutes: 45,
        ),
        // Day 6: Поганий сон (5г) + без тренування + 2100 кроків -> Низький ресурс
        _night(
          wakeDay: DateTime(2026, 12, 6),
          asleepDuration: const Duration(hours: 5),
          deepMinutes: 25,
          remMinutes: 35,
        ),
      ];

      final stepsByDay = <DateTime, int>{
        DateTime(2026, 12, 1): 8400,
        DateTime(2026, 12, 2): 5000,
        DateTime(2026, 12, 3): 9500,
        DateTime(2026, 12, 4): 3200,
        DateTime(2026, 12, 5): 10200,
        DateTime(2026, 12, 6): 2100,
        // Day 7: немає кроків та сну, але є тренування
      };

      final workouts = [
        _workoutOn(DateTime(2026, 12, 1), 'Силова база'),
        _workoutOn(DateTime(2026, 12, 2), 'Біг'),
        _workoutOn(DateTime(2026, 12, 7), 'Спина + біцепс'),
      ];

      final result = RecoveryCalendarCalculator.buildMonth(
        month: month,
        now: now,
        sleepSessions: sleepSessions,
        stepsByDay: stepsByDay,
        workouts: workouts,
      );

      expect(result.days.length, 31);

      final d1 = result.days[0];
      expect(d1.sleepQuality, SleepQualityLevel.good);
      expect(d1.activityKind, CalendarDayActivityKind.workout);
      expect(d1.statusTag, 'Ідеальний баланс');

      final d2 = result.days[1];
      expect(d2.sleepQuality, SleepQualityLevel.poor);
      expect(d2.activityKind, CalendarDayActivityKind.workout);
      expect(d2.statusTag, 'Тренування + недосип');

      final d3 = result.days[2];
      expect(d3.sleepQuality, SleepQualityLevel.good);
      expect(d3.activityKind, CalendarDayActivityKind.activeSteps);
      expect(d3.statusTag, 'Активний відпочинок');

      final d4 = result.days[3];
      expect(d4.sleepQuality, SleepQualityLevel.good);
      expect(d4.activityKind, CalendarDayActivityKind.calmRest);
      expect(d4.statusTag, 'Якісний відпочинок');

      final d5 = result.days[4];
      expect(d5.sleepQuality, SleepQualityLevel.poor);
      expect(d5.activityKind, CalendarDayActivityKind.activeSteps);
      expect(d5.statusTag, 'Втома + висока ходьба');

      final d6 = result.days[5];
      expect(d6.sleepQuality, SleepQualityLevel.poor);
      expect(d6.activityKind, CalendarDayActivityKind.lowResource);
      expect(d6.statusTag, 'Низький ресурс');

      final d7 = result.days[6];
      expect(d7.sleepQuality, SleepQualityLevel.none);
      expect(d7.activityKind, CalendarDayActivityKind.workout);
      expect(d7.statusTag, 'День тренування');

      final d8 = result.days[7];
      expect(d8.isFuture, isFalse);
      expect(d8.activityKind, CalendarDayActivityKind.empty);
      expect(d8.statusTag, 'Немає даних');

      final d15 = result.days[14];
      expect(d15.isFuture, isTrue);
      expect(d15.activityKind, CalendarDayActivityKind.empty);

      expect(result.trainedDaysCount, 3);
      expect(result.goodSleepDaysCount, 3);
      expect(result.qualityRestDaysCount, 1);
      // Day 2 (workout + poor) та Day 5 (steps >= 8000 + poor)
      expect(result.overloadRiskDaysCount, 2);
    });

    test('enforces step threshold (7999 vs 8000) and 6h / 7h sleep duration rules', () {
      final month = DateTime(2026, 12, 1);
      final now = DateTime(2026, 12, 5, 10, 0);

      final result = RecoveryCalendarCalculator.buildMonth(
        month: month,
        now: now,
        sleepSessions: [
          _night(wakeDay: DateTime(2026, 12, 1), asleepDuration: const Duration(hours: 8)),
          _night(wakeDay: DateTime(2026, 12, 2), asleepDuration: const Duration(hours: 8)),
          // 6h 20m -> в межах 6-7 год => moderate
          _night(
            wakeDay: DateTime(2026, 12, 3),
            asleepDuration: const Duration(hours: 6, minutes: 20),
            deepMinutes: 65,
            remMinutes: 85,
          ),
          // 5h 50m -> < 6 год => poor
          _night(
            wakeDay: DateTime(2026, 12, 4),
            asleepDuration: const Duration(hours: 5, minutes: 50),
            deepMinutes: 55,
            remMinutes: 75,
          ),
        ],
        stepsByDay: {
          DateTime(2026, 12, 1): 7999,
          DateTime(2026, 12, 2): 8000,
          DateTime(2026, 12, 3): 4000,
          DateTime(2026, 12, 4): 4000,
        },
        workouts: const [],
      );

      expect(result.days[0].activityKind, CalendarDayActivityKind.calmRest);
      expect(result.days[1].activityKind, CalendarDayActivityKind.activeSteps);
      expect(result.days[2].sleepQuality, SleepQualityLevel.moderate);
      expect(result.days[2].activityKind, CalendarDayActivityKind.calmRest);
      expect(result.days[3].sleepQuality, SleepQualityLevel.poor);
      expect(result.days[3].activityKind, CalendarDayActivityKind.lowResource);
    });
  });
}
