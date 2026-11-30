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

class SyncWorkoutsWithHealthUseCase {
  final HealthRepository healthRepository;
  final WorkoutRepository workoutRepository;
  final Uuid uuid;

  SyncWorkoutsWithHealthUseCase({
    required this.healthRepository,
    required this.workoutRepository,
    Uuid? uuidInstance,
  }) : uuid = uuidInstance ?? const Uuid();

  Future<SyncWorkoutsResult> call() async {
    // 1. Запит дозволів та підготовка
    await healthRepository.syncHealthData();

    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    final localWorkouts = await workoutRepository.getWorkouts();
    int enrichedCount = 0;
    int importedCount = 0;

    // КРОК 1: Збагачення існуючих локальних тренувань пульсом і калоріями
    for (final session in localWorkouts) {
      if (session.date.isAfter(sevenDaysAgo)) {
        // Якщо ще немає пульсу або калорій
        if (session.avgHeartRate == null || session.caloriesBurned == null) {
          // Часове вікно: початок з запасом 35 хв, кінець: тривалість + 20 хв
          final startTime = session.date.subtract(const Duration(minutes: 35));
          final int estimatedDuration = (session is CardioWorkoutSession)
              ? session.durationMinutes
              : (session is StretchingWorkoutSession ? session.durationMinutes : 75);
          final endTime = session.date.add(Duration(minutes: estimatedDuration + 20));

          final metrics = await healthRepository.getWorkoutMetricsInInterval(
            startDate: startTime,
            endDate: endTime,
          );

          final newHr = session.avgHeartRate ?? metrics['avgHeartRate'];
          final newCal = session.caloriesBurned ?? metrics['caloriesBurned'];

          if (newHr != session.avgHeartRate || newCal != session.caloriesBurned) {
            WorkoutSession? updated;
            if (session is StrengthWorkoutSession) {
              updated = session.copyWith(avgHeartRate: newHr, caloriesBurned: newCal);
            } else if (session is CardioWorkoutSession) {
              updated = session.copyWith(avgHeartRate: newHr, caloriesBurned: newCal);
            } else if (session is StretchingWorkoutSession) {
              updated = session.copyWith(avgHeartRate: newHr, caloriesBurned: newCal);
            }

            if (updated != null) {
              await workoutRepository.saveWorkout(updated);
              enrichedCount++;
            }
          }
        }
      }
    }

    // КРОК 2: Пасивний імпорт нових тренувань з годинника (якщо їх ще немає в базі)
    try {
      final externalWorkouts = await healthRepository.getExternalWorkouts(
        startDate: sevenDaysAgo,
        endDate: now,
      );

      // Оновлений список локальних тренувань
      final currentLocalWorkouts = await workoutRepository.getWorkouts();

      for (final ext in externalWorkouts) {
        final extStart = ext['startTime'] as DateTime;
        final extEnd = ext['endTime'] as DateTime;
        final activityType = (ext['activityType'] as String? ?? '').toLowerCase();

        // Перевіряємо, чи є вже тренування в цей час (різниця менше 40 хвилин)
        final bool isAlreadyPresent = currentLocalWorkouts.any((local) {
          final diff = local.date.difference(extStart).inMinutes.abs();
          return diff < 40;
        });

        if (!isAlreadyPresent) {
          // Якщо такого тренування ще немає — імпортуємо його з годинника
          final int duration = ext['durationMinutes'] as int? ??
              (extEnd.difference(extStart).inMinutes.clamp(1, 600));
          final int? calories = ext['caloriesBurned'] as int?;
          final double distance = (ext['distanceKm'] as num?)?.toDouble() ?? 0.0;

          // Також дістаємо середній пульс за цей інтервал
          final metrics = await healthRepository.getWorkoutMetricsInInterval(
            startDate: extStart,
            endDate: extEnd,
          );
          final int? hr = metrics['avgHeartRate'];

          WorkoutSession newSession;
          if (_isStretching(activityType)) {
            newSession = StretchingWorkoutSession(
              id: uuid.v4(),
              title: _formatStretchingTitle(activityType),
              date: extStart,
              durationMinutes: duration,
              targetMuscleGroup: 'Загальна',
              caloriesBurned: calories ?? metrics['caloriesBurned'],
              avgHeartRate: hr,
              notes: 'Імпортовано з годинника ⌚',
            );
          } else {
            // Кардіо (біг, ходьба, вело або загальне)
            newSession = CardioWorkoutSession(
              id: uuid.v4(),
              title: _formatCardioTitle(activityType),
              date: extStart,
              distanceInKm: distance,
              durationMinutes: duration,
              caloriesBurned: calories ?? metrics['caloriesBurned'],
              avgHeartRate: hr,
              notes: 'Імпортовано з годинника ⌚',
            );
          }

          await workoutRepository.saveWorkout(newSession);
          importedCount++;
        }
      }
    } catch (_) {
      // Ігноруємо можливі тимчасові помилки читання зовнішніх даних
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
    return 'Кардіо (з годинника ⌚)';
  }
}
