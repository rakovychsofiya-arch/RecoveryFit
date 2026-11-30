import 'package:equatable/equatable.dart';
import '../../domain/entities/workout_session.dart';

abstract class ActiveWorkoutState extends Equatable {
  const ActiveWorkoutState();

  @override
  List<Object?> get props => [];
}

class ActiveWorkoutInitial extends ActiveWorkoutState {}

class ActiveWorkoutInProgress extends ActiveWorkoutState {
  final WorkoutSession session;
  final int timerSecondsRemaining;
  final int timerTotalDuration;
  final bool isTimerRunning;
  final bool isStopwatchMode;
  final int stopwatchSeconds;

  const ActiveWorkoutInProgress({
    required this.session,
    this.timerSecondsRemaining = 0,
    this.timerTotalDuration = 90,
    this.isTimerRunning = false,
    this.isStopwatchMode = false,
    this.stopwatchSeconds = 0,
  });

  ActiveWorkoutInProgress copyWith({
    WorkoutSession? session,
    int? timerSecondsRemaining,
    int? timerTotalDuration,
    bool? isTimerRunning,
    bool? isStopwatchMode,
    int? stopwatchSeconds,
  }) {
    return ActiveWorkoutInProgress(
      session: session ?? this.session,
      timerSecondsRemaining: timerSecondsRemaining ?? this.timerSecondsRemaining,
      timerTotalDuration: timerTotalDuration ?? this.timerTotalDuration,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      isStopwatchMode: isStopwatchMode ?? this.isStopwatchMode,
      stopwatchSeconds: stopwatchSeconds ?? this.stopwatchSeconds,
    );
  }

  @override
  List<Object?> get props => [
        session,
        timerSecondsRemaining,
        timerTotalDuration,
        isTimerRunning,
        isStopwatchMode,
        stopwatchSeconds,
      ];
}

class ActiveWorkoutSaved extends ActiveWorkoutState {}

class ActiveWorkoutError extends ActiveWorkoutState {
  final String message;

  const ActiveWorkoutError(this.message);

  @override
  List<Object?> get props => [message];
}
