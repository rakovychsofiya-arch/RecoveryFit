import 'package:equatable/equatable.dart';
import '../../domain/entities/exercise_progress.dart';

abstract class ExerciseProgressState extends Equatable {
  const ExerciseProgressState();

  @override
  List<Object?> get props => [];
}

class ExerciseProgressInitial extends ExerciseProgressState {}

class ExerciseProgressLoading extends ExerciseProgressState {}

class ExerciseProgressEmpty extends ExerciseProgressState {
  const ExerciseProgressEmpty();
}

class ExerciseProgressLoaded extends ExerciseProgressState {
  final List<ExerciseKey> availableExercises;
  final ExerciseKey selectedExercise;
  final ExerciseProgressPeriod period;
  final ExerciseProgressMetric selectedMetric;
  final ExerciseProgressAnalytics analytics;
  final int? selectedPointIndex;

  const ExerciseProgressLoaded({
    required this.availableExercises,
    required this.selectedExercise,
    required this.period,
    required this.selectedMetric,
    required this.analytics,
    this.selectedPointIndex,
  });

  ExerciseSessionPoint? get selectedPoint {
    if (selectedPointIndex == null) return null;
    if (selectedPointIndex! < 0 || selectedPointIndex! >= analytics.points.length) {
      return null;
    }
    return analytics.points[selectedPointIndex!];
  }

  @override
  List<Object?> get props => [
        availableExercises,
        selectedExercise,
        period,
        selectedMetric,
        analytics,
        selectedPointIndex,
      ];
}

class ExerciseProgressError extends ExerciseProgressState {
  final String message;

  const ExerciseProgressError(this.message);

  @override
  List<Object?> get props => [message];
}
