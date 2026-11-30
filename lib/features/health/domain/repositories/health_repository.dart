import '../entities/health_metric.dart';
import '../entities/sleep_session.dart';

abstract class HealthRepository {
  /// Отримати метрики за конкретний день (кроки, добові калорії)
  Future<HealthMetric?> getDailyHealthMetric(DateTime date);

  /// Отримати сесії сну за обраний діапазон дат
  Future<List<SleepSession>> getSleepSessions({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Синхронізувати/витягнути свіжі дані з Health Connect / Apple Health
  Future<void> syncHealthData();

  /// Отримати середній пульс та калорії за часове вікно тренування
  Future<Map<String, int>> getWorkoutMetricsInInterval({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Отримати сесії тренувань, зафіксовані годинником
  Future<List<Map<String, dynamic>>> getExternalWorkouts({
    required DateTime startDate,
    required DateTime endDate,
  });
}