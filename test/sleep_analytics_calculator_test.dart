import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/features/analytics/domain/entities/sleep_analytics.dart';
import 'package:my_android_app/features/analytics/domain/services/sleep_analytics_calculator.dart';
import 'package:my_android_app/features/health/domain/entities/sleep_session.dart';

void main() {
  group('SleepAnalyticsCalculator', () {
    test('awards high score for optimal night with healthy Deep and REM stages', () {
      final session = SleepSession(
        startTime: DateTime(2026, 12, 4, 22, 45),
        endTime: DateTime(2026, 12, 5, 6, 45), // 8 hours
        totalDuration: const Duration(hours: 8),
        deepSleep: const Duration(minutes: 90), // ~18.7%
        remSleep: const Duration(minutes: 105), // ~21.8%
        lightSleep: const Duration(minutes: 265),
        awakeSleep: const Duration(minutes: 20), // ~95.8% efficiency
        avgHeartRate: 58,
      );

      final result = SleepAnalyticsCalculator.evaluateSingleNight(
        session: session,
        referenceBedtimeMinutes: -75, // 22:45
        baselineNightHr: 59,
      );

      expect(result.breakdown.hasStageData, isTrue);
      expect(result.breakdown.totalScore, greaterThanOrEqualTo(90));
      expect(result.breakdown.ratingLabel, 'Відмінно');
    });

    test('re-weights score gracefully when sleep stages are unavailable', () {
      final session = SleepSession(
        startTime: DateTime(2026, 12, 4, 23, 0),
        endTime: DateTime(2026, 12, 5, 7, 0), // 8 hours, no stages
        totalDuration: const Duration(hours: 8),
        deepSleep: Duration.zero,
        remSleep: Duration.zero,
        lightSleep: const Duration(hours: 8),
      );

      final result = SleepAnalyticsCalculator.evaluateSingleNight(
        session: session,
        referenceBedtimeMinutes: -60, // 23:00
      );

      expect(result.breakdown.hasStageData, isFalse);
      expect(result.breakdown.maxStagesScore, 0);
      expect(result.breakdown.totalScore, greaterThanOrEqualTo(85));
      expect(result.breakdown.explanationText, contains('без фаз сну'));
    });

    test('detects sleep deficit, late bedtime, social jetlag, and elevated night HR over 7 days', () {
      final now = DateTime(2026, 12, 5, 10, 0);
      final sessions = [
        // 14-day baseline nights with calm 56 bpm HR
        for (int d = 14; d >= 8; d--)
          SleepSession(
            startTime: DateTime(2026, 12, 5 - d, 23, 0),
            endTime: DateTime(2026, 12, 6 - d, 7, 0),
            totalDuration: const Duration(hours: 8),
            deepSleep: const Duration(minutes: 85),
            remSleep: const Duration(minutes: 100),
            avgHeartRate: 56,
          ),
        // Last 7 days: irregular & short & late with elevated HR (63 bpm)
        SleepSession(
          startTime: DateTime(2026, 11, 29, 2, 0),
          endTime: DateTime(2026, 11, 29, 7, 30),
          totalDuration: const Duration(hours: 5, minutes: 30),
          deepSleep: const Duration(minutes: 30),
          remSleep: const Duration(minutes: 40),
          avgHeartRate: 63,
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 1, 22, 30),
          endTime: DateTime(2026, 12, 2, 4, 30),
          totalDuration: const Duration(hours: 6),
          deepSleep: const Duration(minutes: 40),
          remSleep: const Duration(minutes: 50),
          avgHeartRate: 64,
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 3, 2, 30),
          endTime: DateTime(2026, 12, 3, 8, 0),
          totalDuration: const Duration(hours: 5, minutes: 30),
          deepSleep: const Duration(minutes: 35),
          remSleep: const Duration(minutes: 45),
          avgHeartRate: 63,
        ),
      ];

      final analytics = SleepAnalyticsCalculator.analyzePeriod(
        period: AnalyticsPeriod.week,
        allSessionsIn30Days: sessions,
        now: now,
      );

      expect(analytics.period, AnalyticsPeriod.week);
      expect(analytics.dailyPoints.length, 7);
      expect(analytics.averageDuration.inMinutes, lessThan(420));
      expect(analytics.sleepRegularityIndex, lessThan(70));
      expect(
        analytics.insights.any((i) => i.severity == SleepInsightSeverity.alert),
        isTrue,
      );
    });

    test('computes high SRI across midnight rollover (23:30 vs 00:15)', () {
      final now = DateTime(2026, 12, 5, 10, 0);
      final sessions = [
        SleepSession(
          startTime: DateTime(2026, 12, 1, 23, 35),
          endTime: DateTime(2026, 12, 2, 7, 35),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 90),
          remSleep: const Duration(minutes: 100),
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 3, 0, 10),
          endTime: DateTime(2026, 12, 3, 8, 10),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 90),
          remSleep: const Duration(minutes: 100),
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 3, 23, 50),
          endTime: DateTime(2026, 12, 4, 7, 50),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 90),
          remSleep: const Duration(minutes: 100),
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 5, 0, 5),
          endTime: DateTime(2026, 12, 5, 8, 5),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 90),
          remSleep: const Duration(minutes: 100),
        ),
      ];

      final analytics = SleepAnalyticsCalculator.analyzePeriod(
        period: AnalyticsPeriod.week,
        allSessionsIn30Days: sessions,
        now: now,
      );

      // Відхилення між 23:35 і 00:10 всього ~15 хв -> SRI має бути високим (>= 90)
      expect(analytics.sleepRegularityIndex, greaterThanOrEqualTo(90));
    });

    test('ignores short daytime naps (< 90m) and picks longest session per night', () {
      final sessions = [
        // Коротка денна дрімота 45 хв — ігнорується
        SleepSession(
          startTime: DateTime(2026, 12, 4, 14, 0),
          endTime: DateTime(2026, 12, 4, 14, 45),
          totalDuration: const Duration(minutes: 45),
          deepSleep: Duration.zero,
          remSleep: Duration.zero,
        ),
        // Основний нічний сон 7.5 год
        SleepSession(
          startTime: DateTime(2026, 12, 4, 23, 15),
          endTime: DateTime(2026, 12, 5, 6, 45),
          totalDuration: const Duration(hours: 7, minutes: 30),
          deepSleep: const Duration(minutes: 80),
          remSleep: const Duration(minutes: 95),
        ),
      ];

      final grouped = SleepAnalyticsCalculator.groupNightSessionsByDay(sessions);
      expect(grouped.length, 1);
      expect(grouped[DateTime(2026, 12, 5)]?.totalDuration, const Duration(hours: 7, minutes: 30));
    });

    test('detects Social Jetlag when weekend sleep shifts ~1h45m later than weekdays', () {
      // Субота 06.12.2026 (wakeUp у Сб = вихідний), будні Вт-Пт (01.12..04.12)
      final now = DateTime(2026, 12, 6, 12, 0);
      final sessions = [
        // Будні: 23:00 -> 07:00
        for (int d = 1; d <= 4; d++)
          SleepSession(
            startTime: DateTime(2026, 11, 30 + d - 1, 23, 0),
            endTime: DateTime(2026, 12, d, 7, 0),
            totalDuration: const Duration(hours: 8),
            deepSleep: const Duration(minutes: 85),
            remSleep: const Duration(minutes: 100),
          ),
        // Вихідний (Сб 05.12 + Нд 06.12): 00:45 -> 08:45 (+1 год 45 хв пізніше!)
        SleepSession(
          startTime: DateTime(2026, 12, 5, 0, 45),
          endTime: DateTime(2026, 12, 5, 8, 45),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 80),
          remSleep: const Duration(minutes: 95),
        ),
        SleepSession(
          startTime: DateTime(2026, 12, 6, 0, 45),
          endTime: DateTime(2026, 12, 6, 8, 45),
          totalDuration: const Duration(hours: 8),
          deepSleep: const Duration(minutes: 80),
          remSleep: const Duration(minutes: 95),
        ),
      ];

      final analytics = SleepAnalyticsCalculator.analyzePeriod(
        period: AnalyticsPeriod.week,
        allSessionsIn30Days: sessions,
        now: now,
      );

      expect(analytics.socialJetlagMinutes, 105);
      expect(analytics.weekendBedtimeShiftMinutes, 105);
      expect(
        analytics.insights.any((i) => i.title.contains('Соціальний джетлаг')),
        isTrue,
      );
    });
  });
}
