import 'package:equatable/equatable.dart';
import '../../domain/entities/workout_efficiency.dart';

abstract class WorkoutEfficiencyState extends Equatable {
  const WorkoutEfficiencyState();

  @override
  List<Object?> get props => [];
}

class WorkoutEfficiencyInitial extends WorkoutEfficiencyState {}

class WorkoutEfficiencyLoading extends WorkoutEfficiencyState {}

class WorkoutEfficiencyLoaded extends WorkoutEfficiencyState {
  final WorkoutEfficiencyAnalytics analytics;
  final EfficiencyChartMetric selectedMetric;
  final int? selectedPointIndex;

  const WorkoutEfficiencyLoaded({
    required this.analytics,
    required this.selectedMetric,
    this.selectedPointIndex,
  });

  List<WorkoutEfficiencyPoint> get activeChartPoints =>
      selectedMetric == EfficiencyChartMetric.efficiencyFactor
          ? analytics.watchEfPoints
          : analytics.pointsInCategory.where((p) => p.totalTonnage > 0).toList();

  WorkoutEfficiencyPoint? get selectedPoint {
    final pts = activeChartPoints;
    if (selectedPointIndex == null ||
        selectedPointIndex! < 0 ||
        selectedPointIndex! >= pts.length) {
      return null;
    }
    return pts[selectedPointIndex!];
  }

  @override
  List<Object?> get props => [analytics, selectedMetric, selectedPointIndex];
}

class WorkoutEfficiencyError extends WorkoutEfficiencyState {
  final String message;

  const WorkoutEfficiencyError(this.message);

  @override
  List<Object?> get props => [message];
}
