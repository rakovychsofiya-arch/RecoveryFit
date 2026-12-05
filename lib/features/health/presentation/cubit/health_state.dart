import 'package:equatable/equatable.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/entities/sleep_session.dart';

abstract class HealthState extends Equatable {
  const HealthState();

  @override
  List<Object?> get props => [];
}

class HealthInitial extends HealthState {}

class HealthLoading extends HealthState {}

class HealthLoaded extends HealthState {
  final HealthMetric metric;
  final List<HealthMetric> weeklySteps;
  final List<SleepSession> sleepSessions;
  final DateTime selectedDate;
  final bool isDemoMode;

  const HealthLoaded({
    required this.metric,
    this.weeklySteps = const [],
    required this.sleepSessions,
    required this.selectedDate,
    this.isDemoMode = false,
  });

  @override
  List<Object?> get props => [metric, weeklySteps, sleepSessions, selectedDate, isDemoMode];
}

class HealthError extends HealthState {
  final String message;

  const HealthError(this.message);

  @override
  List<Object?> get props => [message];
}
