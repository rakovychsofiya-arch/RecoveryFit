import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/entities/sleep_session.dart';
import '../../domain/entities/sleep_stage_segment.dart';

/// Детермінований генератор реалістичних даних сну, стадій, пульсу та кроків
/// для демонстрації на iOS Simulator (де немає реального Apple Watch) або в демо-режимі.
class DemoHealthDataGenerator {
  static HealthMetric getDailyMetric(DateTime date, DateTime now) {
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    if (day.isAfter(today)) {
      return HealthMetric(date: day, stepsCount: 0, activeCalories: 0);
    }

    final steps = _stepsForDay(day);
    // Активні калорії: приблизно ~0.036 ккал на крок + додаткова активність у дні тренувань
    final isWorkoutLikeDay = day.weekday == DateTime.monday ||
        day.weekday == DateTime.wednesday ||
        day.weekday == DateTime.friday;
    final activeCal = (steps * 0.036) + (isWorkoutLikeDay ? 145 : 35);

    return HealthMetric(
      date: day,
      stepsCount: steps,
      activeCalories: activeCal.roundToDouble(),
    );
  }

  static Map<DateTime, int> getStepsByDayRange({
    required DateTime startDate,
    required DateTime endDate,
    required DateTime now,
  }) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final today = DateTime(now.year, now.month, now.day);
    final effectiveEnd = end.isAfter(today) ? today : end;
    if (effectiveEnd.isBefore(start)) return const {};

    final totalDays = effectiveEnd.difference(start).inDays + 1;
    final map = <DateTime, int>{};
    for (int i = 0; i < totalDays; i++) {
      final d = DateTime(start.year, start.month, start.day + i);
      map[d] = _stepsForDay(d);
    }
    return map;
  }

  static List<HealthMetric> getWeeklySteps(DateTime endDate, {int days = 7, required DateTime now}) {
    final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);
    return List.generate(days, (i) {
      final d = normalizedEnd.subtract(Duration(days: days - 1 - i));
      return getDailyMetric(d, now);
    });
  }

  static List<SleepSession> getSleepSessions({
    required DateTime startDate,
    required DateTime endDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    final effectiveEndDay = endDay.isAfter(today) ? today : endDay;

    final int spanDays = effectiveEndDay.difference(startDay).inDays + 2;
    if (spanDays <= 0) return const [];

    final List<SleepSession> sessions = [];
    for (int i = 0; i <= spanDays; i++) {
      final wakeDay = DateTime(startDay.year, startDay.month, startDay.day + i);
      if (wakeDay.isAfter(today)) continue;

      final session = _buildNightForWakeDay(wakeDay);
      if (session.endTime.isBefore(startDate) || session.startTime.isAfter(endDate)) {
        continue;
      }
      sessions.add(session);
    }

    sessions.sort((a, b) => b.endTime.compareTo(a.endTime));
    return sessions;
  }

  static int _stepsForDay(DateTime day) {
    final seed = (day.year * 37 + day.month * 19 + day.day * 13) % 10;
    return switch (day.weekday) {
      DateTime.monday => 8600 + seed * 180,
      DateTime.tuesday => 6200 + seed * 140,
      DateTime.wednesday => 9800 + seed * 210,
      DateTime.thursday => 5400 + seed * 150,
      DateTime.friday => 10400 + seed * 190,
      DateTime.saturday => 11200 + seed * 170,
      DateTime.sunday => 4800 + seed * 160,
      _ => 7500,
    };
  }

  static SleepSession _buildNightForWakeDay(DateTime wakeDay) {
    final bool isWeekend =
        wakeDay.weekday == DateTime.saturday || wakeDay.weekday == DateTime.sunday;
    final int hash = (wakeDay.day * 7 + wakeDay.month * 3) % 9;

    // Створюємо реалістичну картину: здебільшого 7.3–8.3 год, але часом недосип або помірний сон
    // + у вихідні засинання на ~1 год 35 хв пізніше (щоб працював інсайт соціального джетлагу!)
    int bedtimeMinutesFromMidnight;
    int durationMinutes;
    int avgHr;

    if (hash == 2) {
      // Короткий сон (< 6 год)
      bedtimeMinutesFromMidnight = isWeekend ? 75 : 35; // 01:15 або 00:35
      durationMinutes = 340; // 5 год 40 хв
      avgHr = 64;
    } else if (hash == 5) {
      // Помірний сон (6–7 год)
      bedtimeMinutesFromMidnight = isWeekend ? 55 : -10;
      durationMinutes = 395; // 6 год 35 хв
      avgHr = 61;
    } else if (isWeekend) {
      // Вихідний — трохи пізніше засинання і довший сон (соціальний джетлаг)
      bedtimeMinutesFromMidnight = 45 + (hash % 3) * 10; // ~00:45..01:05
      durationMinutes = 485 + (hash % 3) * 15; // ~8 год 05 хв..8 год 35 хв
      avgHr = 57;
    } else {
      // Звичайний будній день — 23:00..23:20 -> ~06:45..07:15
      bedtimeMinutesFromMidnight = -60 + (hash % 3) * 10;
      durationMinutes = 450 + (hash % 4) * 12; // 7 год 30 хв..8 год 06 хв
      avgHr = 56 + (hash % 3);
    }

    final midnight = DateTime(wakeDay.year, wakeDay.month, wakeDay.day);
    final startTime = midnight.add(Duration(minutes: bedtimeMinutesFromMidnight));
    final endTime = startTime.add(Duration(minutes: durationMinutes));

    final awakeMin = (durationMinutes * 0.05).round().clamp(8, 35);
    final asleepMin = durationMinutes - awakeMin;
    final deepMin = (asleepMin * (hash == 2 ? 0.13 : 0.19)).round();
    final remMin = (asleepMin * (hash == 2 ? 0.17 : 0.23)).round();
    final lightMin = asleepMin - deepMin - remMin;

    // Формуємо реалістичні 12 сегментів стадій для красивого графіка фаз сну
    final stages = _buildDemoSegments(
      startTime: startTime,
      totalMinutes: durationMinutes,
    );

    return SleepSession(
      startTime: startTime,
      endTime: endTime,
      totalDuration: Duration(minutes: durationMinutes),
      deepSleep: Duration(minutes: deepMin),
      remSleep: Duration(minutes: remMin),
      lightSleep: Duration(minutes: lightMin),
      awakeSleep: Duration(minutes: awakeMin),
      avgHeartRate: avgHr,
      minHeartRate: avgHr - 7,
      stages: stages,
    );
  }

  static List<SleepStageSegment> _buildDemoSegments({
    required DateTime startTime,
    required int totalMinutes,
  }) {
    const pattern = [
      SleepStageType.light,
      SleepStageType.deep,
      SleepStageType.deep,
      SleepStageType.rem,
      SleepStageType.light,
      SleepStageType.deep,
      SleepStageType.awake,
      SleepStageType.light,
      SleepStageType.rem,
      SleepStageType.light,
      SleepStageType.rem,
      SleepStageType.light,
    ];
    final List<SleepStageSegment> result = [];
    final int segCount = pattern.length;
    for (int i = 0; i < segCount; i++) {
      final sMin = (totalMinutes * i) ~/ segCount;
      final eMin = (totalMinutes * (i + 1)) ~/ segCount;
      result.add(
        SleepStageSegment(
          startTime: startTime.add(Duration(minutes: sMin)),
          endTime: startTime.add(Duration(minutes: eMin)),
          type: pattern[i],
        ),
      );
    }
    return result;
  }

  /// Зручне форматування тривалості (перенесено локально без зайвих залежностей)
  static String formatDay(DateTime d) => DateFormatter.formatDate(d);
}
