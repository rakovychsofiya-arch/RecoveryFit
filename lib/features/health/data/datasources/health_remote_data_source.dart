import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/entities/sleep_session.dart';
import '../../domain/entities/sleep_stage_segment.dart';

abstract class HealthRemoteDataSource {
  Future<bool> requestPermissions();
  Future<HealthMetric> getDailyMetric(DateTime date);
  Future<List<HealthMetric>> getWeeklySteps(DateTime endDate, {int days = 7});
  Future<Map<DateTime, int>> getStepsByDayRange({
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<List<SleepSession>> getSleepSessions(DateTime start, DateTime end);
  Future<Map<String, int>> getWorkoutMetricsInInterval(DateTime start, DateTime end);
  Future<List<Map<String, dynamic>>> getWorkoutSessionsInInterval(DateTime start, DateTime end);
}

class HealthRemoteDataSourceImpl implements HealthRemoteDataSource {
  final Health health;

  HealthRemoteDataSourceImpl({Health? healthInstance})
      : health = healthInstance ?? Health();

  List<HealthDataType> get _types {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.SLEEP_SESSION,
        HealthDataType.SLEEP_DEEP,
        HealthDataType.SLEEP_REM,
        HealthDataType.SLEEP_LIGHT,
        HealthDataType.SLEEP_AWAKE,
        HealthDataType.HEART_RATE,
        HealthDataType.WORKOUT,
        HealthDataType.DISTANCE_WALKING_RUNNING,
      ];
    }
    return const [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.TOTAL_CALORIES_BURNED,
      HealthDataType.SLEEP_SESSION,
      HealthDataType.SLEEP_DEEP,
      HealthDataType.SLEEP_REM,
      HealthDataType.SLEEP_LIGHT,
      HealthDataType.SLEEP_AWAKE,
      HealthDataType.HEART_RATE,
      HealthDataType.WORKOUT,
      HealthDataType.DISTANCE_DELTA,
    ];
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      await health.configure();
      final permissions = _types.map((e) => HealthDataAccess.READ).toList();
      final alreadyGranted = await health.hasPermissions(_types, permissions: permissions);
      if (alreadyGranted == true) {
        return true;
      }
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

    // Отримання спалених активних калорій через агрегацію Health Connect (як для кроків)
    double calories = 0.0;
    try {
      calories = await _getAggregatedSumInInterval(
        HealthDataType.ACTIVE_ENERGY_BURNED,
        startOfDay,
        endOfDay,
      );

      // Fallback для Mi Fitness: якщо активні калорії окремо не записані, підсумовуємо калорії тренувань за день
      if (calories == 0.0) {
        final workouts = await getWorkoutSessionsInInterval(startOfDay, endOfDay);
        for (var w in workouts) {
          final wCal = w['caloriesBurned'] as int?;
          if (wCal != null && wCal > 0) {
            calories += wCal.toDouble();
          }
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
  Future<List<HealthMetric>> getWeeklySteps(DateTime endDate, {int days = 7}) async {
    await health.configure();
    final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);
    final futures = List<Future<HealthMetric>>.generate(days, (index) async {
      final day = normalizedEnd.subtract(Duration(days: days - 1 - index));
      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = DateTime(day.year, day.month, day.day, 23, 59, 59);
      try {
        final steps = await health.getTotalStepsInInterval(dayStart, dayEnd) ?? 0;
        return HealthMetric(date: dayStart, stepsCount: steps, activeCalories: 0);
      } catch (_) {
        return HealthMetric(date: dayStart, stepsCount: 0, activeCalories: 0);
      }
    });

    return await Future.wait(futures);
  }

  @override
  Future<Map<DateTime, int>> getStepsByDayRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await health.configure();
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    if (end.isBefore(start)) return const {};

    final totalDays = end.difference(start).inDays + 1;
    final entries = await Future.wait(
      List.generate(totalDays, (index) async {
        final day = DateTime(start.year, start.month, start.day + index);
        final dayEnd = DateTime(day.year, day.month, day.day, 23, 59, 59);
        try {
          final steps = await health.getTotalStepsInInterval(day, dayEnd) ?? 0;
          return MapEntry(day, steps);
        } catch (_) {
          return MapEntry(day, 0);
        }
      }),
    );

    return Map<DateTime, int>.fromEntries(entries);
  }

  @override
  Future<List<SleepSession>> getSleepSessions(DateTime start, DateTime end) async {
    await health.configure();

    final sleepTypes = [
      HealthDataType.SLEEP_SESSION,
      HealthDataType.SLEEP_DEEP,
      HealthDataType.SLEEP_REM,
      HealthDataType.SLEEP_LIGHT,
      HealthDataType.SLEEP_AWAKE,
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
      sessionPoints.sort((a, b) => a.dateFrom.compareTo(b.dateFrom));

      for (var sPoint in sessionPoints) {
        final sStart = sPoint.dateFrom;
        final sEnd = sPoint.dateTo;

        final matchedStages = stagePoints.where((stage) {
          return !stage.dateFrom.isBefore(sStart.subtract(const Duration(minutes: 5))) &&
              !stage.dateTo.isAfter(sEnd.add(const Duration(minutes: 5)));
        }).toList();

        sessions.add(_buildSleepSession(
          start: sStart,
          end: sEnd,
          rawStages: matchedStages,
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

    if (sessions.isEmpty) return [];

    // 2. Пакетно підтягуємо нічний пульс одним запитом за весь інтервал сну
    sessions = await _attachNightHeartRate(sessions);

    // Сортуємо: найновіші сесії зверху
    sessions.sort((a, b) => b.endTime.compareTo(a.endTime));
    return sessions;
  }

  SleepSession _buildSessionFromStages(List<HealthDataPoint> stages) {
    DateTime start = stages.first.dateFrom;
    DateTime end = stages.last.dateTo;

    for (var s in stages) {
      if (s.dateFrom.isBefore(start)) start = s.dateFrom;
      if (s.dateTo.isAfter(end)) end = s.dateTo;
    }

    return _buildSleepSession(start: start, end: end, rawStages: stages);
  }

  SleepSession _buildSleepSession({
    required DateTime start,
    required DateTime end,
    required List<HealthDataPoint> rawStages,
  }) {
    Duration deep = Duration.zero;
    Duration rem = Duration.zero;
    Duration light = Duration.zero;
    Duration awake = Duration.zero;

    final List<SleepStageSegment> segments = [];
    final sorted = List<HealthDataPoint>.from(rawStages)
      ..sort((a, b) => a.dateFrom.compareTo(b.dateFrom));

    for (var s in sorted) {
      final stageType = _mapSleepStageType(s.type);
      if (stageType == null) continue;
      final dur = s.dateTo.difference(s.dateFrom);
      if (dur <= Duration.zero) continue;

      segments.add(SleepStageSegment(
        startTime: s.dateFrom,
        endTime: s.dateTo,
        type: stageType,
      ));

      switch (stageType) {
        case SleepStageType.deep:
          deep += dur;
          break;
        case SleepStageType.rem:
          rem += dur;
          break;
        case SleepStageType.light:
          light += dur;
          break;
        case SleepStageType.awake:
          awake += dur;
          break;
      }
    }

    final total = end.difference(start);
    final resolvedLight = light > Duration.zero
        ? light
        : (total - deep - rem - awake > Duration.zero
            ? total - deep - rem - awake
            : Duration.zero);

    return SleepSession(
      startTime: start,
      endTime: end,
      totalDuration: total,
      deepSleep: deep,
      remSleep: rem,
      lightSleep: resolvedLight,
      awakeSleep: awake,
      stages: segments,
    );
  }

  SleepStageType? _mapSleepStageType(HealthDataType type) {
    switch (type) {
      case HealthDataType.SLEEP_DEEP:
        return SleepStageType.deep;
      case HealthDataType.SLEEP_REM:
        return SleepStageType.rem;
      case HealthDataType.SLEEP_LIGHT:
        return SleepStageType.light;
      case HealthDataType.SLEEP_AWAKE:
        return SleepStageType.awake;
      default:
        return null;
    }
  }

  Future<List<SleepSession>> _attachNightHeartRate(List<SleepSession> sessions) async {
    try {
      DateTime minStart = sessions.first.startTime;
      DateTime maxEnd = sessions.first.endTime;
      for (var s in sessions) {
        if (s.startTime.isBefore(minStart)) minStart = s.startTime;
        if (s.endTime.isAfter(maxEnd)) maxEnd = s.endTime;
      }

      final hrPoints = await health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: minStart,
        endTime: maxEnd,
      );

      if (hrPoints.isEmpty) return sessions;

      return sessions.map((session) {
        double sum = 0;
        int count = 0;
        double? minBpm;

        for (var p in hrPoints) {
          if (p.dateFrom.isBefore(session.startTime) || p.dateTo.isAfter(session.endTime)) {
            continue;
          }
          final val = p.value;
          if (val is NumericHealthValue && val.numericValue > 25 && val.numericValue < 220) {
            final bpm = val.numericValue.toDouble();
            sum += bpm;
            count++;
            if (minBpm == null || bpm < minBpm) minBpm = bpm;
          }
        }

        if (count == 0) return session;
        return session.copyWith(
          avgHeartRate: (sum / count).round(),
          minHeartRate: minBpm?.round(),
        );
      }).toList();
    } catch (e) {
      debugPrint('Не вдалося зчитати нічний пульс: $e');
      return sessions;
    }
  }

  @override
  Future<Map<String, int>> getWorkoutMetricsInInterval(DateTime start, DateTime end) async {
    await health.configure();
    if (!end.isAfter(start)) return {};

    int? avgHeartRate;
    int? caloriesBurned;

    try {
      // 1. Зчитування середнього пульсу строго за часове вікно [start, end]
      final hrData = await health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: start,
        endTime: end,
      );

      if (hrData.isNotEmpty) {
        double totalHr = 0;
        int count = 0;
        for (var p in hrData) {
          if (p.dateTo.isBefore(start) || p.dateFrom.isAfter(end)) continue;
          final val = p.value;
          if (val is NumericHealthValue && val.numericValue > 0) {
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
      // 2. Агреговане зчитування активних калорій через Health Connect за точним проміжком [start, end]
      // (без дублювання перекритих точок, аналогічно до getTotalStepsInInterval)
      double activeCal = await _getAggregatedSumInInterval(
        HealthDataType.ACTIVE_ENERGY_BURNED,
        start,
        end,
      );

      double selectedCal = activeCal;

      // Fallback для Mi Fitness на Android: якщо ACTIVE_ENERGY_BURNED порожній або підозріло малий,
      // перевіряємо агрегований TOTAL_CALORIES_BURNED за інтервал (на iOS HealthKit цей тип не використовується)
      if (defaultTargetPlatform != TargetPlatform.iOS && activeCal < 50) {
        final totalCal = await _getAggregatedSumInInterval(
          HealthDataType.TOTAL_CALORIES_BURNED,
          start,
          end,
        );
        if (totalCal > 0 && (activeCal <= 0 || activeCal < totalCal * 0.4)) {
          selectedCal = totalCal;
        }
      }

      if (selectedCal > 0) {
        caloriesBurned = selectedCal.round();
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

  /// Отримує агреговану суму (калорій чи дистанції) в межах проміжку [start, end] через Health Connect
  Future<double> _getAggregatedSumInInterval(
    HealthDataType type,
    DateTime start,
    DateTime end,
  ) async {
    final seconds = end.difference(start).inSeconds;
    if (seconds <= 0) return 0.0;

    final intervalPoints = await health.getHealthIntervalDataFromTypes(
      startDate: start,
      endDate: end,
      types: [type],
      interval: seconds + 1,
    );

    double total = 0.0;
    for (var point in intervalPoints) {
      final val = point.value;
      if (val is NumericHealthValue && val.numericValue > 0) {
        total += val.numericValue.toDouble();
      }
    }
    return total;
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
          int? calories = val.totalEnergyBurned;
          double distance = val.totalDistance != null ? (val.totalDistance! / 1000.0) : 0.0; // в км

          // Якщо дистанція 0, перевіряємо агреговану DISTANCE_DELTA за час тренування
          if (distance <= 0.0) {
            try {
              final meters = await _getAggregatedSumInInterval(
                HealthDataType.DISTANCE_DELTA,
                point.dateFrom,
                point.dateTo,
              );
              if (meters > 0) {
                distance = (meters / 10.0).round() / 100.0; // округлення до 2 знаків у км
              }
            } catch (_) {}
          }

          results.add({
            'activityType': activityType.name,
            'startTime': point.dateFrom,
            'endTime': point.dateTo,
            'durationMinutes': durationMinutes > 0 ? durationMinutes : 1,
            'caloriesBurned': calories,
            'distanceKm': double.parse(distance.toStringAsFixed(2)),
          });
        }
      }
    } catch (e) {
      debugPrint('Не вдалося зчитати сесії тренувань з Health Connect: $e');
    }

    return results;
  }
}
