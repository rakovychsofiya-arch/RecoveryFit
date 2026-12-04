import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../health/domain/entities/sleep_session.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../entities/recovery_calendar.dart';
import 'sleep_analytics_calculator.dart';

class RecoveryCalendarCalculator {
  static const int defaultHighStepsThreshold = 8000;
  static const int minHealthySleepMinutes = 390; // 6.5 год

  static RecoveryCalendarMonth buildMonth({
    required DateTime month,
    required DateTime now,
    required List<SleepSession> sleepSessions,
    required Map<DateTime, int> stepsByDay,
    required List<WorkoutSession> workouts,
    int highStepsThreshold = defaultHighStepsThreshold,
  }) {
    final normalizedMonth = DateTime(month.year, month.month, 1);
    final today = DateTime(now.year, now.month, now.day);
    final daysInMonth = DateUtils.getDaysInMonth(normalizedMonth.year, normalizedMonth.month);

    final nightSleepByDay = SleepAnalyticsCalculator.groupNightSessionsByDay(sleepSessions);
    final baselineHr = SleepAnalyticsCalculator.computeBaselineNightHr(nightSleepByDay.values);

    // Середній орієнтир засинання (для оцінки SRI у межах цього ж місяця)
    int? referenceBedtime;
    if (nightSleepByDay.isNotEmpty) {
      final mins = nightSleepByDay.values
          .map((s) => SleepAnalyticsCalculator.minutesFromMidnight(s.startTime))
          .toList();
      referenceBedtime = (mins.reduce((a, b) => a + b) / mins.length).round();
    }

    // Групуємо тренування за календарною датою
    final Map<DateTime, List<WorkoutSession>> workoutsByDay = {};
    for (final w in workouts) {
      final wDay = DateTime(w.date.year, w.date.month, w.date.day);
      if (wDay.year == normalizedMonth.year && wDay.month == normalizedMonth.month) {
        workoutsByDay.putIfAbsent(wDay, () => []).add(w);
      }
    }

    // Нормалізуємо ключі кроків до дати без часу
    final Map<DateTime, int> normalizedSteps = {};
    stepsByDay.forEach((key, value) {
      final d = DateTime(key.year, key.month, key.day);
      normalizedSteps[d] = value;
    });

    final List<RecoveryCalendarDay> days = [];
    int trainedDaysCount = 0;
    int goodSleepDaysCount = 0;
    int qualityRestDaysCount = 0;
    int overloadRiskDaysCount = 0;

    for (int d = 1; d <= daysInMonth; d++) {
      final day = DateTime(normalizedMonth.year, normalizedMonth.month, d);
      final isFuture = day.isAfter(today);

      if (isFuture) {
        days.add(
          RecoveryCalendarDay(
            date: day,
            dayNumber: d,
            isFuture: true,
            sleepQuality: SleepQualityLevel.none,
            activityKind: CalendarDayActivityKind.empty,
            steps: 0,
            workoutsCount: 0,
            workoutTitles: const [],
            statusTag: 'Попереду',
            summaryText: 'Майбутній день — плануйте баланс тренувань та сну.',
          ),
        );
        continue;
      }

      final sleep = nightSleepByDay[day];
      final nightAnalysis = sleep != null
          ? SleepAnalyticsCalculator.evaluateSingleNight(
              session: sleep,
              explicitDay: day,
              referenceBedtimeMinutes: referenceBedtime,
              baselineNightHr: baselineHr,
            )
          : null;

      final sleepQuality = _classifySleep(nightAnalysis?.breakdown.totalScore, sleep?.asleepDuration);
      final steps = normalizedSteps[day] ?? 0;
      final dayWorkouts = workoutsByDay[day] ?? const [];
      final workoutTitles = dayWorkouts.map((w) => w.title).toList();

      final activityKind = _classifyActivity(
        workoutsCount: dayWorkouts.length,
        steps: steps,
        sleepQuality: sleepQuality,
        highStepsThreshold: highStepsThreshold,
      );

      if (dayWorkouts.isNotEmpty) trainedDaysCount++;
      if (sleepQuality == SleepQualityLevel.good) goodSleepDaysCount++;
      if (activityKind == CalendarDayActivityKind.calmRest &&
          sleepQuality == SleepQualityLevel.good) {
        qualityRestDaysCount++;
      }
      if (sleepQuality == SleepQualityLevel.poor &&
          (dayWorkouts.isNotEmpty || steps >= highStepsThreshold)) {
        overloadRiskDaysCount++;
      }

      final (statusTag, summaryText) = _buildFeedback(
        sleepQuality: sleepQuality,
        activityKind: activityKind,
        sleepScore: nightAnalysis?.breakdown.totalScore,
        sleepDuration: sleep?.asleepDuration,
        steps: steps,
        workoutTitles: workoutTitles,
      );

      days.add(
        RecoveryCalendarDay(
          date: day,
          dayNumber: d,
          isFuture: false,
          sleepQuality: sleepQuality,
          activityKind: activityKind,
          sleepScore: nightAnalysis?.breakdown.totalScore,
          sleepDuration: sleep?.asleepDuration,
          steps: steps,
          workoutsCount: dayWorkouts.length,
          workoutTitles: workoutTitles,
          statusTag: statusTag,
          summaryText: summaryText,
        ),
      );
    }

    return RecoveryCalendarMonth(
      month: normalizedMonth,
      days: days,
      trainedDaysCount: trainedDaysCount,
      goodSleepDaysCount: goodSleepDaysCount,
      qualityRestDaysCount: qualityRestDaysCount,
      overloadRiskDaysCount: overloadRiskDaysCount,
    );
  }

  static SleepQualityLevel _classifySleep(int? score, Duration? asleepDuration) {
    if (score == null || asleepDuration == null) return SleepQualityLevel.none;
    final mins = asleepDuration.inMinutes;
    if (score < 55 || mins < minHealthySleepMinutes) {
      return SleepQualityLevel.poor;
    }
    if (score >= 75) {
      return SleepQualityLevel.good;
    }
    return SleepQualityLevel.moderate;
  }

  static CalendarDayActivityKind _classifyActivity({
    required int workoutsCount,
    required int steps,
    required SleepQualityLevel sleepQuality,
    required int highStepsThreshold,
  }) {
    if (workoutsCount > 0) return CalendarDayActivityKind.workout;
    if (steps >= highStepsThreshold) return CalendarDayActivityKind.activeSteps;
    if (sleepQuality == SleepQualityLevel.poor) return CalendarDayActivityKind.lowResource;
    if (sleepQuality != SleepQualityLevel.none || steps > 0) {
      return CalendarDayActivityKind.calmRest;
    }
    return CalendarDayActivityKind.empty;
  }

  static (String, String) _buildFeedback({
    required SleepQualityLevel sleepQuality,
    required CalendarDayActivityKind activityKind,
    required int? sleepScore,
    required Duration? sleepDuration,
    required int steps,
    required List<String> workoutTitles,
  }) {
    if (activityKind == CalendarDayActivityKind.empty) {
      return (
        'Немає даних',
        'За цей день ще немає записів сну, кроків чи тренувань.',
      );
    }

    final List<String> parts = [];
    if (sleepDuration != null && sleepScore != null) {
      parts.add('Сон ${DateFormatter.formatDuration(sleepDuration)} ($sleepScore/100)');
    }
    if (steps > 0) {
      parts.add('$steps кроків');
    }
    if (workoutTitles.isNotEmpty) {
      parts.add(
        workoutTitles.length == 1
            ? 'Тренування: ${workoutTitles.first}'
            : 'Тренувань: ${workoutTitles.length}',
      );
    }

    final metricsPrefix = parts.join(' • ');

    switch (activityKind) {
      case CalendarDayActivityKind.workout:
        if (sleepQuality == SleepQualityLevel.good) {
          return (
            'Ідеальний баланс',
            '$metricsPrefix — чудовий баланс навантаження та відновлення!',
          );
        }
        if (sleepQuality == SleepQualityLevel.poor) {
          return (
            'Тренування + недосип',
            '$metricsPrefix — тренування на тлі нестачі сну, варто дати організму більше відпочинку.',
          );
        }
        if (sleepQuality == SleepQualityLevel.moderate) {
          return (
            'Робочий день',
            '$metricsPrefix — тренування виконано, сон помірний.',
          );
        }
        return (
          'День тренування',
          '$metricsPrefix — тренування зафіксовано (дані сну за цю ніч відсутні).',
        );

      case CalendarDayActivityKind.activeSteps:
        if (sleepQuality == SleepQualityLevel.good) {
          return (
            'Активний відпочинок',
            '$metricsPrefix — без залу, але з чудовим сном і високою рухливістю!',
          );
        }
        if (sleepQuality == SleepQualityLevel.poor) {
          return (
            'Втома + висока ходьба',
            '$metricsPrefix — багато кроків попри недосип, тіло потребує відновлення.',
          );
        }
        return (
          'Активний день',
          '$metricsPrefix — хороша побутова активність без силового навантаження.',
        );

      case CalendarDayActivityKind.calmRest:
        if (sleepQuality == SleepQualityLevel.good) {
          return (
            'Якісний відпочинок',
            '$metricsPrefix — гарний день відновлення та суперкомпенсації м\'язів.',
          );
        }
        return (
          'Спокійний день',
          '$metricsPrefix — легкий відновлювальний режим без тренувань.',
        );

      case CalendarDayActivityKind.lowResource:
        return (
          'Низький ресурс',
          '$metricsPrefix — мала активність і нестача сну, сьогодні важливо виспатися.',
        );

      case CalendarDayActivityKind.empty:
        return ('Немає даних', '');
    }
  }
}
