import 'workout_enums.dart';
import 'workout_exercise.dart';

// domain/entities/workout_session.dart
sealed class WorkoutSession {
  final String id;
  final String title;
  final DateTime date;
  final Duration? restTimerDuration;
  final int? caloriesBurned;
  final int? avgHeartRate;
  final String? notes;

  const WorkoutSession({
    required this.id,
    required this.title,
    required this.date,
    this.restTimerDuration,
    this.caloriesBurned,
    this.avgHeartRate,
    this.notes,
  });

  WorkoutType get type;

  /// Фактична або зафіксована тривалість тренування (хв)
  int? get sessionDurationMinutes;

  /// Коефіцієнт навантаженості (1.0 - 10.0) на основі пульсу, калорій та тривалості
  double? get trainingLoadIndex {
    if (avgHeartRate == null && caloriesBurned == null) return null;

    final int durationMin = sessionDurationMinutes ?? 60;
    final double durHours = (durationMin / 60.0).clamp(0.25, 2.0);
    final double durMultiplier = 0.65 + 0.35 * durHours;

    final double? hrFactor = avgHeartRate != null
        ? ((avgHeartRate! - 65) / 115.0).clamp(0.15, 1.15)
        : null;
    final double? calFactor = caloriesBurned != null
        ? ((caloriesBurned! / durHours) / 450.0).clamp(0.15, 1.25)
        : null;

    final double intensity;
    if (hrFactor != null && calFactor != null) {
      intensity = hrFactor * 0.65 + calFactor * 0.35;
    } else {
      intensity = hrFactor ?? calFactor!;
    }

    final double raw = (intensity * durMultiplier * 10.0).clamp(1.0, 10.0);
    return (raw * 10).round() / 10.0;
  }

  String? get trainingLoadLabel {
    final index = trainingLoadIndex;
    if (index == null) return null;
    if (index < 3.5) return 'Легка';
    if (index < 6.5) return 'Середня';
    if (index < 8.5) return 'Висока';
    return 'Максимальна';
  }
}

// 1. Силове тренування
class StrengthWorkoutSession extends WorkoutSession {
  final List<WorkoutExercise> exercises;
  final int? durationMinutes;

  const StrengthWorkoutSession({
    required super.id,
    required super.title,
    required super.date,
    super.restTimerDuration,
    super.caloriesBurned,
    super.avgHeartRate,
    super.notes,
    this.durationMinutes,
    required this.exercises,
  });

  @override
  WorkoutType get type => WorkoutType.strength;

  @override
  int? get sessionDurationMinutes => durationMinutes;

  StrengthWorkoutSession copyWith({
    String? id,
    String? title,
    DateTime? date,
    Duration? restTimerDuration,
    int? caloriesBurned,
    int? avgHeartRate,
    String? notes,
    int? durationMinutes,
    List<WorkoutExercise>? exercises,
  }) {
    return StrengthWorkoutSession(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      restTimerDuration: restTimerDuration ?? this.restTimerDuration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      notes: notes ?? this.notes,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      exercises: exercises ?? this.exercises,
    );
  }
}

// 2. Кардіо тренування
class CardioWorkoutSession extends WorkoutSession {
  final double distanceInKm;
  final int durationMinutes;

  const CardioWorkoutSession({
    required super.id,
    required super.title,
    required super.date,
    required this.distanceInKm,
    required this.durationMinutes,
    super.restTimerDuration,
    super.caloriesBurned,
    super.avgHeartRate,
    super.notes,
  });

  @override
  WorkoutType get type => WorkoutType.cardio;

  @override
  int? get sessionDurationMinutes => durationMinutes;

  CardioWorkoutSession copyWith({
    String? id,
    String? title,
    DateTime? date,
    double? distanceInKm,
    int? durationMinutes,
    Duration? restTimerDuration,
    int? caloriesBurned,
    int? avgHeartRate,
    String? notes,
  }) {
    return CardioWorkoutSession(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      restTimerDuration: restTimerDuration ?? this.restTimerDuration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      notes: notes ?? this.notes,
    );
  }
}

// 3. Розтяжка
class StretchingWorkoutSession extends WorkoutSession {
  final int durationMinutes;
  final String targetMuscleGroup;

  const StretchingWorkoutSession({
    required super.id,
    required super.title,
    required super.date,
    required this.durationMinutes,
    required this.targetMuscleGroup,
    super.restTimerDuration,
    super.caloriesBurned,
    super.avgHeartRate,
    super.notes,
  });

  @override
  WorkoutType get type => WorkoutType.stretching;

  @override
  int? get sessionDurationMinutes => durationMinutes;

  StretchingWorkoutSession copyWith({
    String? id,
    String? title,
    DateTime? date,
    int? durationMinutes,
    String? targetMuscleGroup,
    Duration? restTimerDuration,
    int? caloriesBurned,
    int? avgHeartRate,
    String? notes,
  }) {
    return StretchingWorkoutSession(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      targetMuscleGroup: targetMuscleGroup ?? this.targetMuscleGroup,
      restTimerDuration: restTimerDuration ?? this.restTimerDuration,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      notes: notes ?? this.notes,
    );
  }
}
