import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/features/analytics/domain/entities/sleep_analytics.dart';
import 'package:my_android_app/features/analytics/domain/services/sleep_analytics_calculator.dart';
import 'package:my_android_app/features/health/domain/services/demo_health_data_generator.dart';

void main() {
  group('DemoHealthDataGenerator', () {
    test('generates 30 days of sleep sessions with stages, night HR, and realistic weekly steps', () {
      final now = DateTime(2026, 12, 5, 15, 0);
      final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30, hours: 6));

      final sleepSessions = DemoHealthDataGenerator.getSleepSessions(
        startDate: start,
        endDate: now,
        now: now,
      );

      expect(sleepSessions.length, greaterThanOrEqualTo(28));
      expect(sleepSessions.every((s) => s.hasStageData), isTrue);
      expect(sleepSessions.every((s) => s.avgHeartRate != null && s.minHeartRate != null), isTrue);

      final weeklySteps = DemoHealthDataGenerator.getWeeklySteps(now, days: 7, now: now);
      expect(weeklySteps.length, 7);
      expect(weeklySteps.every((m) => m.stepsCount >= 4000 && m.activeCalories > 0), isTrue);

      // Перевіряємо сумісність з SleepAnalyticsCalculator (повний цикл без помилок)
      final analytics = SleepAnalyticsCalculator.analyzePeriod(
        period: AnalyticsPeriod.month,
        allSessionsIn30Days: sleepSessions,
        now: now,
      );
      expect(analytics.hasData, isTrue);
      expect(analytics.averageScore, inInclusiveRange(60, 100));
      expect(analytics.socialJetlagMinutes, isNotNull);
    });
  });
}
