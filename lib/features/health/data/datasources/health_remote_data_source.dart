import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/entities/sleep_session.dart';

abstract class HealthRemoteDataSource {
  Future<bool> requestPermissions();
  Future<HealthMetric> getDailyMetric(DateTime date);
  Future<List<SleepSession>> getSleepSessions(DateTime start, DateTime end);
  Future<Map<String, int>> getWorkoutMetricsInInterval(DateTime start, DateTime end);
  Future<List<Map<String, dynamic>>> getWorkoutSessionsInInterval(DateTime start, DateTime end);
}

class HealthRemoteDataSourceImpl implements HealthRemoteDataSource {
  final Health health;

  HealthRemoteDataSourceImpl({Health? healthInstance})
      : health = healthInstance ?? Health();

  final List<HealthDataType> _types = [
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.HEART_RATE,
    HealthDataType.WORKOUT,
  ];

  @override
  Future<bool> requestPermissions() async {
    try {
      await health.configure();
      final permissions = _types.map((e) => HealthDataAccess.READ).toList();
      return await health.requestAuthorization(_types, permissions: permissions);
    } catch (e) {
      debugPrint('Помилка авторизації Health Connect: $e');
      return false;
    }
  }

  @override
  Future<HealthMetric> getDailyMetric(DateTime date) async {
    await health.configure();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final steps = await health.getTotalStepsInInterval(startOfDay, endOfDay) ?? 0;

    // Отримання спалених калорій
    double calories = 0.0;
    try {
      final calorieData = await health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        startTime: startOfDay,
        endTime: endOfDay,
      );
      for (var point in calorieData) {
        final val = point.value;
        if (val is NumericHealthValue) {
          calories += val.numericValue.toDouble();
        }
      }
    } catch (e) {
      debugPrint('Не вдалося зчитати калорії: $e');
    }

    return HealthMetric(
      date: startOfDay,
      stepsCount: steps,
      activeCalories: calories,
    );
  }

  @override
  Future<List<SleepSession>> getSleepSessions(DateTime start, DateTime end) async {
    await health.configure();

    final sleepTypes = [
      HealthDataType.SLEEP_SESSION,
      HealthDataType.SLEEP_DEEP,
      HealthDataType.SLEEP_REM,
      HealthDataType.SLEEP_LIGHT,
    ];

    List<HealthDataPoint> rawData = [];
    try {
      rawData = await health.getHealthDataFromTypes(
        types: sleepTypes,
        startTime: start,
        endTime: end,
      );
    } catch (e) {
      debugPrint('Не вдалося зчитати дані сну: $e');
    }

    if (rawData.isEmpty) return [];

    // 1. Розділяємо сесії та фази сну
    final sessionPoints = rawData.where((p) => p.type == HealthDataType.SLEEP_SESSION).toList();
    final stagePoints = rawData.where((p) => p.type != HealthDataType.SLEEP_SESSION).toList();

    List<SleepSession> sessions = [];

    if (sessionPoints.isNotEmpty) {
      // Якщо пристрій передає окремі SLEEP_SESSION блоки
      sessionPoints.sort((a, b) => a.dateFrom.compareTo(b.dateFrom));

      for (var sPoint in sessionPoints) {
        final sStart = sPoint.dateFrom;
        final sEnd = sPoint.dateTo;
        final sDuration = sEnd.difference(sStart);

        Duration deep = Duration.zero;
        Duration rem = Duration.zero;
        Duration light = Duration.zero;

        // Прив'язуємо лише ті фази сну, які належать конкретно цій сесії
        for (var stage in stagePoints) {
          if (stage.dateFrom.isAfter(sStart.subtract(const Duration(minutes: 5))) &&
              stage.dateTo.isBefore(sEnd.add(const Duration(minutes: 5)))) {
            final dur = stage.dateTo.difference(stage.dateFrom);
            if (stage.type == HealthDataType.SLEEP_DEEP) {
              deep += dur;
            } else if (stage.type == HealthDataType.SLEEP_REM) {
              rem += dur;
            } else if (stage.type == HealthDataType.SLEEP_LIGHT) {
              light += dur;
            }
          }
        }

        sessions.add(SleepSession(
          startTime: sStart,
          endTime: sEnd,
          totalDuration: sDuration,
          deepSleep: deep,
          remSleep: rem,
          lightSleep: light > Duration.zero
              ? light
              : (sDuration - deep - rem > Duration.zero ? sDuration - deep - rem : Duration.zero),
        ));
      }
    } else {
      // Якщо SLEEP_SESSION відсутні, але є окремі фази — групуємо неперервні фази
      stagePoints.sort((a, b) => a.dateFrom.compareTo(b.dateFrom));

      List<HealthDataPoint> currentGroup = [];
      for (var p in stagePoints) {
        if (currentGroup.isEmpty) {
          currentGroup.add(p);
        } else {
          final lastEnd = currentGroup.last.dateTo;
          // Якщо розрив між фазами більше 60 хв — це вже інший сон (наприклад, денний)
          if (p.dateFrom.difference(lastEnd).inMinutes > 60) {
            sessions.add(_buildSessionFromStages(currentGroup));
            currentGroup = [p];
          } else {
            currentGroup.add(p);
          }
        }
      }
      if (currentGroup.isNotEmpty) {
        sessions.add(_buildSessionFromStages(currentGroup));
      }
    }

    // Сортуємо: найновіші сесії зверху
    sessions.sort((a, b) => b.endTime.compareTo(a.endTime));
    return sessions;
  }

  SleepSession _buildSessionFromStages(List<HealthDataPoint> stages) {
    DateTime start = stages.first.dateFrom;
    DateTime end = stages.last.dateTo;

    Duration deep = Duration.zero;
    Duration rem = Duration.zero;
    Duration light = Duration.zero;

    for (var s in stages) {
      final dur = s.dateTo.difference(s.dateFrom);
      if (s.dateFrom.isBefore(start)) start = s.dateFrom;
      if (s.dateTo.isAfter(end)) end = s.dateTo;

      if (s.type == HealthDataType.SLEEP_DEEP) {
        deep += dur;
      } else if (s.type == HealthDataType.SLEEP_REM) {
        rem += dur;
      } else if (s.type == HealthDataType.SLEEP_LIGHT) {
        light += dur;
      }
    }

    final total = end.difference(start);
    return SleepSession(
      startTime: start,
      endTime: end,
      totalDuration: total,
      deepSleep: deep,
      remSleep: rem,
      lightSleep: light > Duration.zero
          ? light
          : (total - deep - rem > Duration.zero ? total - deep - rem : Duration.zero),
    );
  }

  @override
  Future<Map<String, int>> getWorkoutMetricsInInterval(DateTime start, DateTime end) async {
    await health.configure();
    int? avgHeartRate;
    int? caloriesBurned;

    try {
      // 1. Зчитування середнього пульсу за часове вікно
      final hrData = await health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: start,
        endTime: end,
      );

      if (hrData.isNotEmpty) {
        double totalHr = 0;
        int count = 0;
        for (var p in hrData) {
          final val = p.value;
          if (val is NumericHealthValue) {
            totalHr += val.numericValue.toDouble();
            count++;
          }
        }
        if (count > 0) {
          avgHeartRate = (totalHr / count).round();
        }
      }
    } catch (e) {
      debugPrint('Не вдалося зчитати пульс для інтервалу: $e');
    }

    try {
      // 2. Зчитування активних спалених калорій за інтервал
      final calData = await health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        startTime: start,
        endTime: end,
      );

      if (calData.isNotEmpty) {
        double totalCal = 0;
        for (var p in calData) {
          final val = p.value;
          if (val is NumericHealthValue) {
            totalCal += val.numericValue.toDouble();
          }
        }
        if (totalCal > 0) {
          caloriesBurned = totalCal.round();
        }
      }
    } catch (e) {
      debugPrint('Не вдалося зчитати калорії для інтервалу: $e');
    }

    final result = <String, int>{};
    if (avgHeartRate != null && avgHeartRate > 0) {
      result['avgHeartRate'] = avgHeartRate;
    }
    if (caloriesBurned != null && caloriesBurned > 0) {
      result['caloriesBurned'] = caloriesBurned;
    }
    return result;
  }

  @override
  Future<List<Map<String, dynamic>>> getWorkoutSessionsInInterval(DateTime start, DateTime end) async {
    await health.configure();
    final List<Map<String, dynamic>> results = [];

    try {
      final workoutData = await health.getHealthDataFromTypes(
        types: [HealthDataType.WORKOUT],
        startTime: start,
        endTime: end,
      );

      for (var point in workoutData) {
        final val = point.value;
        if (val is WorkoutHealthValue) {
          final activityType = val.workoutActivityType;
          final durationMinutes = point.dateTo.difference(point.dateFrom).inMinutes;
          final calories = val.totalEnergyBurned;
          final distance = val.totalDistance != null ? (val.totalDistance! / 1000.0) : 0.0; // в км

          results.add({
            'activityType': activityType.name,
            'startTime': point.dateFrom,
            'endTime': point.dateTo,
            'durationMinutes': durationMinutes > 0 ? durationMinutes : 1,
            'caloriesBurned': calories,
            'distanceKm': distance,
          });
        }
      }
    } catch (e) {
      debugPrint('Не вдалося зчитати сесії тренувань з Health Connect: $e');
    }

    return results;
  }
}
