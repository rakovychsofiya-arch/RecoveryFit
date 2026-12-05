import '../entities/health_metric.dart';
import '../entities/sleep_session.dart';

abstract class HealthRepository {
  /// Отримати метрики за конкретний день (кроки, добові калорії)
  Future<HealthMetric?> getDailyHealthMetric(DateTime date);

  /// Отримати кроки по днях за тиждень (закінчуючи endDate)
  Future<List<HealthMetric>> getWeeklySteps(DateTime endDate, {int days = 7});

  /// Отримати мапу кроків по днях за довільний діапазон (для календаря відновлення)
  Future<Map<DateTime, int>> getStepsByDayRange({
    required DateTime startDate,
    required DateTime endDate,
  });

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

  /// Перевірити/перемкнути демо-режим даних здоров'я (для iOS Simulator / перегляду без годинника)
  Future<bool> isDemoHealthEnabled();
  Future<void> setDemoHealthEnabled(bool enabled);
}