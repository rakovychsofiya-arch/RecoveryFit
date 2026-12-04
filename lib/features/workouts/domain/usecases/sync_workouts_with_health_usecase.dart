import 'package:uuid/uuid.dart';
import '../../../health/domain/repositories/health_repository.dart';
import '../entities/workout_session.dart';
import '../repositories/workout_repository.dart';

class SyncWorkoutsResult {
  final int enrichedCount;
  final int importedCount;

  const SyncWorkoutsResult({
    required this.enrichedCount,
    required this.importedCount,
  });

  bool get hasChanges => enrichedCount > 0 || importedCount > 0;
}

/// Допоміжний клас для пошуку відповідної сесії годинника (±40 хв) та обрізання часу по кінцю тренування в додатку
class WorkoutHealthMetricsResolver {
  static const int maxStartToleranceMinutes = 40;

  static Future<Map<String, int>> fetchMetricsForAppWindow({
    required HealthRepository healthRepository,
    required DateTime appStart,
    required DateTime appEnd,
    List<Map<String, dynamic>>? cachedExternalWorkouts,
  }) async {
    final DateTime safeEnd = appEnd.isAfter(appStart)
        ? appEnd
        : appStart.add(const Duration(minutes: 1));

    final List<Map<String, dynamic>> externals = cachedExternalWorkouts ??
        await healthRepository.getExternalWorkouts(
          startDate: appStart.subtract(const Duration(minutes: maxStartToleranceMinutes)),
          endDate: safeEnd,
        );

    final Map<String, dynamic>? matchedExt = findClosestExternalWorkout(
      externals: externals,
      appStart: appStart,
    );

    DateTime queryStart = appStart;
    if (matchedExt != null) {
      final extStart = matchedExt['startTime'] as DateTime;
      if (extStart.isBefore(safeEnd)) {
        queryStart = extStart;
      }
    }

    final metrics = await healthRepository.getWorkoutMetricsInInterval(
      startDate: queryStart,
      endDate: safeEnd,
    );

    final int? hr = metrics['avgHeartRate'];
    int? cal = metrics['caloriesBurned'];

    if (matchedExt != null) {
      final extCal = matchedExt['caloriesBurned'] as int?;
      if (extCal != null && extCal > 0) {
        final proratedExtCal = prorateCalories(
          totalCalories: extCal,
          extStart: matchedExt['startTime'] as DateTime,
          extEnd: matchedExt['endTime'] as DateTime,
          windowStart: queryStart,
          windowEnd: safeEnd,
        );
        if (proratedExtCal != null && (cal == null || cal <= 0 || cal < proratedExtCal * 0.4)) {
          cal = proratedExtCal;
        }
      }
    }

    final result = <String, int>{};
    if (hr != null && hr > 0) result['avgHeartRate'] = hr;
    if (cal != null && cal > 0) result['caloriesBurned'] = cal;
    return result;
  }

  static Map<String, dynamic>? findClosestExternalWorkout({
    required List<Map<String, dynamic>> externals,
    required DateTime appStart,
  }) {
    Map<String, dynamic>? best;
    int bestDiff = maxStartToleranceMinutes + 1;

    for (final ext in externals) {
      final extStart = ext['startTime'] as DateTime;
      final diff = extStart.difference(appStart).inMinutes.abs();
      if (diff <= maxStartToleranceMinutes && diff < bestDiff) {
        bestDiff = diff;
        best = ext;
      }
    }
    return best;
  }

  static int? prorateCalories({
    required int totalCalories,
    required DateTime extStart,
    required DateTime extEnd,
    required DateTime windowStart,
    required DateTime windowEnd,
  }) {
    final totalMs = extEnd.difference(extStart).inMilliseconds;
    if (totalMs <= 0) return totalCalories;

    final overlapStart = extStart.isAfter(windowStart) ? extStart : windowStart;
    final overlapEnd = extEnd.isBefore(windowEnd) ? extEnd : windowEnd;
    final overlapMs = overlapEnd.difference(overlapStart).inMilliseconds;
    if (overlapMs <= 0) return null;

    final ratio = (overlapMs / totalMs).clamp(0.0, 1.0);
    final prorated = (totalCalories * ratio).round();
    return prorated > 0 ? prorated : null;
  }
}

class SyncWorkoutsWithHealthUseCase {
  final HealthRepository healthRepository;
  final WorkoutRepository workoutRepository;
  final Uuid uuid;

  SyncWorkoutsWithHealthUseCase({
    required this.healthRepository,
    required this.workoutRepository,
    Uuid? uuidInstance,
  }) : uuid = uuidInstance ?? const Uuid();

  Future<SyncWorkoutsResult> call({bool forceRefreshRecent = true}) async {
    // 1. Запит дозволів (включно з новими: TOTAL_CALORIES, DISTANCE, HEART_RATE, EXERCISE)
    await healthRepository.syncHealthData();

    final now = DateTime.now();
    final fourteenDaysAgo = now.subtract(const Duration(days: 14));

    List<Map<String, dynamic>> externalWorkouts = [];
    try {
      externalWorkouts = await healthRepository.getExternalWorkouts(
        startDate: fourteenDaysAgo,
        endDate: now,
      );
    } catch (_) {}

    final localWorkouts = await workoutRepository.getWorkouts();
    int enrichedCount = 0;
    int importedCount = 0;

    // КРОК 1: Оновлення / збагачення локальних тренувань пульсом і калоріями
    // Початковий час може відхилятися до ±40 хв, кінцевий фіксується по завершенню в додатку
    for (final session in localWorkouts) {
      final bool needsSync = forceRefreshRecent ||
          session.avgHeartRate == null ||
          session.caloriesBurned == null;
      if (session.date.isAfter(fourteenDaysAgo) && needsSync) {
        final bool isWatchImported = session.notes != null && session.notes!.contains('годинника');
        final matchedExt = WorkoutHealthMetricsResolver.findClosestExternalWorkout(
          externals: externalWorkouts,
          appStart: session.date,
        );

        final DateTime appEnd;
        if (isWatchImported && matchedExt != null) {
          appEnd = matchedExt['endTime'] as DateTime;
        } else {
          appEnd = session.date.add(
            Duration(minutes: session.sessionDurationMinutes ?? 75),
          );
        }

        final metrics = await WorkoutHealthMetricsResolver.fetchMetricsForAppWindow(
          healthRepository: healthRepository,
          appStart: session.date,
          appEnd: appEnd,
          cachedExternalWorkouts: externalWorkouts,
        );

        final int? newHr = forceRefreshRecent
            ? (metrics['avgHeartRate'] ?? session.avgHeartRate)
            : (session.avgHeartRate ?? metrics['avgHeartRate']);
        final int? newCal = forceRefreshRecent
            ? (metrics['caloriesBurned'] ?? session.caloriesBurned)
            : (session.caloriesBurned ?? metrics['caloriesBurned']);
        final double? newDistance = (isWatchImported && matchedExt != null)
            ? ((matchedExt['distanceKm'] as num?)?.toDouble())
            : null;

        final bool hasDistanceChange = session is CardioWorkoutSession &&
            newDistance != null &&
            newDistance > 0 &&
            newDistance != session.distanceInKm;

        if (newHr != session.avgHeartRate ||
            newCal != session.caloriesBurned ||
            hasDistanceChange) {
          final WorkoutSession? updated;
          if (session is StrengthWorkoutSession) {
            updated = session.copyWith(avgHeartRate: newHr, caloriesBurned: newCal);
          } else if (session is CardioWorkoutSession) {
            updated = session.copyWith(
              avgHeartRate: newHr,
              caloriesBurned: newCal,
              distanceInKm: (newDistance != null && newDistance > 0) ? newDistance : session.distanceInKm,
            );
          } else if (session is StretchingWorkoutSession) {
            updated = session.copyWith(avgHeartRate: newHr, caloriesBurned: newCal);
          } else {
            updated = null;
          }

          if (updated != null) {
            await workoutRepository.saveWorkout(updated);
            enrichedCount++;
          }
        }
      }
    }

    // КРОК 2: Пасивний імпорт нових тренувань з годинника (якщо їх ще немає в базі)
    final currentLocalWorkouts = await workoutRepository.getWorkouts();

    for (final ext in externalWorkouts) {
      final extStart = ext['startTime'] as DateTime;
      final extEnd = ext['endTime'] as DateTime;
      final activityType = (ext['activityType'] as String? ?? '').toLowerCase();

      // Перевіряємо, чи є вже тренування в цей час (±40 хвилин або перекриття інтервалу)
      final bool isAlreadyPresent = currentLocalWorkouts.any((local) {
        final startDiff = local.date.difference(extStart).inMinutes.abs();
        if (startDiff <= WorkoutHealthMetricsResolver.maxStartToleranceMinutes) {
          return true;
        }
        final localEnd = local.date.add(Duration(minutes: local.sessionDurationMinutes ?? 75));
        return extStart.isBefore(localEnd) && extEnd.isAfter(local.date);
      });

      if (!isAlreadyPresent) {
        final int duration = ext['durationMinutes'] as int? ??
            (extEnd.difference(extStart).inMinutes.clamp(1, 600));
        final double distance = (ext['distanceKm'] as num?)?.toDouble() ?? 0.0;

        final metrics = await healthRepository.getWorkoutMetricsInInterval(
          startDate: extStart,
          endDate: extEnd,
        );
        final int? hr = metrics['avgHeartRate'];
        final int? calories = metrics['caloriesBurned'] ?? (ext['caloriesBurned'] as int?);

        final WorkoutSession newSession;
        if (_isStretching(activityType)) {
          newSession = StretchingWorkoutSession(
            id: uuid.v4(),
            title: _formatStretchingTitle(activityType),
            date: extStart,
            durationMinutes: duration,
            targetMuscleGroup: 'Загальна',
            caloriesBurned: calories,
            avgHeartRate: hr,
            notes: 'Імпортовано з годинника ⌚',
          );
        } else if (_isStrength(activityType)) {
          newSession = StrengthWorkoutSession(
            id: uuid.v4(),
            title: 'Силове тренування (з годинника ⌚)',
            date: extStart,
            durationMinutes: duration,
            caloriesBurned: calories,
            avgHeartRate: hr,
            notes: 'Імпортовано з годинника ⌚',
            exercises: const [],
          );
        } else {
          newSession = CardioWorkoutSession(
            id: uuid.v4(),
            title: _formatCardioTitle(activityType),
            date: extStart,
            distanceInKm: distance,
            durationMinutes: duration,
            caloriesBurned: calories,
            avgHeartRate: hr,
            notes: 'Імпортовано з годинника ⌚',
          );
        }

        await workoutRepository.saveWorkout(newSession);
        importedCount++;
      }
    }

    return SyncWorkoutsResult(
      enrichedCount: enrichedCount,
      importedCount: importedCount,
    );
  }

  bool _isStretching(String type) {
    return type.contains('yoga') ||
        type.contains('stretching') ||
        type.contains('pilates') ||
        type.contains('flexibility');
  }

  bool _isStrength(String type) {
    return type.contains('strength') ||
        type.contains('weightlifting') ||
        type.contains('calisthenics');
  }

  String _formatStretchingTitle(String type) {
    if (type.contains('yoga')) return 'Йога (з годинника ⌚)';
    if (type.contains('pilates')) return 'Пілатес (з годинника ⌚)';
    return 'Розтяжка (з годинника ⌚)';
  }

  String _formatCardioTitle(String type) {
    if (type.contains('run')) return 'Біг (з годинника ⌚)';
    if (type.contains('walk')) return 'Прогулянка (з годинника ⌚)';
    if (type.contains('bik') || type.contains('cycl')) return 'Велосипед (з годинника ⌚)';
    if (type.contains('swim')) return 'Плавання (з годинника ⌚)';
    if (type.contains('row')) return 'Веслування (з годинника ⌚)';
    if (type.contains('elliptical')) return 'Орбітрек (з годинника ⌚)';
    if (type.contains('hik')) return 'Хайкінг (з годинника ⌚)';
    if (type.contains('high_intensity')) return 'HIIT / Інтервальне (з годинника ⌚)';
    return 'Кардіо (з годинника ⌚)';
  }
}
