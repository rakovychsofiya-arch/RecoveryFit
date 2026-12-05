import 'package:flutter/foundation.dart';
import '../../../../core/database/database_helper.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/entities/sleep_session.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/services/demo_health_data_generator.dart';
import '../datasources/health_remote_data_source.dart';

class HealthRepositoryImpl implements HealthRepository {
  static const String _demoHealthSettingKey = 'demo_health_enabled';

  final HealthRemoteDataSource remoteDataSource;
  final DatabaseHelper? dbHelper;

  HealthRepositoryImpl({
    required this.remoteDataSource,
    this.dbHelper,
  });

  @override
  Future<bool> isDemoHealthEnabled() async {
    if (dbHelper == null) return false;
    final val = await dbHelper!.getSetting(_demoHealthSettingKey);
    return val == 'true';
  }

  @override
  Future<void> setDemoHealthEnabled(bool enabled) async {
    await dbHelper?.setSetting(_demoHealthSettingKey, enabled ? 'true' : 'false');
  }

  @override
  Future<HealthMetric?> getDailyHealthMetric(DateTime date) async {
    if (await isDemoHealthEnabled()) {
      return DemoHealthDataGenerator.getDailyMetric(date, DateTime.now());
    }
    try {
      return await remoteDataSource.getDailyMetric(date);
    } catch (_) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return DemoHealthDataGenerator.getDailyMetric(date, DateTime.now());
      }
      rethrow;
    }
  }

  @override
  Future<List<HealthMetric>> getWeeklySteps(DateTime endDate, {int days = 7}) async {
    if (await isDemoHealthEnabled()) {
      return DemoHealthDataGenerator.getWeeklySteps(
        endDate,
        days: days,
        now: DateTime.now(),
      );
    }
    try {
      return await remoteDataSource.getWeeklySteps(endDate, days: days);
    } catch (_) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return DemoHealthDataGenerator.getWeeklySteps(
          endDate,
          days: days,
          now: DateTime.now(),
        );
      }
      rethrow;
    }
  }

  @override
  Future<Map<DateTime, int>> getStepsByDayRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (await isDemoHealthEnabled()) {
      return DemoHealthDataGenerator.getStepsByDayRange(
        startDate: startDate,
        endDate: endDate,
        now: DateTime.now(),
      );
    }
    try {
      return await remoteDataSource.getStepsByDayRange(
        startDate: startDate,
        endDate: endDate,
      );
    } catch (_) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return DemoHealthDataGenerator.getStepsByDayRange(
          startDate: startDate,
          endDate: endDate,
          now: DateTime.now(),
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<SleepSession>> getSleepSessions({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (await isDemoHealthEnabled()) {
      return DemoHealthDataGenerator.getSleepSessions(
        startDate: startDate,
        endDate: endDate,
        now: DateTime.now(),
      );
    }
    try {
      return await remoteDataSource.getSleepSessions(startDate, endDate);
    } catch (_) {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return DemoHealthDataGenerator.getSleepSessions(
          startDate: startDate,
          endDate: endDate,
          now: DateTime.now(),
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> syncHealthData() async {
    if (await isDemoHealthEnabled()) return;
    final granted = await remoteDataSource.requestPermissions();
    if (granted) {
      await remoteDataSource.getDailyMetric(DateTime.now());
    }
  }

  @override
  Future<Map<String, int>> getWorkoutMetricsInInterval({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (await isDemoHealthEnabled()) return const {};
    return await remoteDataSource.getWorkoutMetricsInInterval(startDate, endDate);
  }

  @override
  Future<List<Map<String, dynamic>>> getExternalWorkouts({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (await isDemoHealthEnabled()) return const [];
    return await remoteDataSource.getWorkoutSessionsInInterval(startDate, endDate);
  }
}
