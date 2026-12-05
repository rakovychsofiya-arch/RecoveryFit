import 'package:equatable/equatable.dart';
import '../../domain/entities/muscle_balance.dart';

abstract class MuscleBalanceState extends Equatable {
  const MuscleBalanceState();

  @override
  List<Object?> get props => [];
}

class MuscleBalanceInitial extends MuscleBalanceState {}

class MuscleBalanceLoading extends MuscleBalanceState {}

class MuscleBalanceLoaded extends MuscleBalanceState {
  final MuscleBalanceAnalytics analytics;

  const MuscleBalanceLoaded(this.analytics);

  @override
  List<Object?> get props => [analytics];
}

class MuscleBalanceError extends MuscleBalanceState {
  final String message;

  const MuscleBalanceError(this.message);

  @override
  List<Object?> get props => [message];
}
