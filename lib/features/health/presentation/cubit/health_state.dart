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
  final List<SleepSession> sleepSessions;
  final DateTime selectedDate;

  const HealthLoaded({
    required this.metric,
    required this.sleepSessions,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [metric, sleepSessions, selectedDate];
}

class HealthError extends HealthState {
  final String message;

  const HealthError(this.message);

  @override
  List<Object?> get props => [message];
}
