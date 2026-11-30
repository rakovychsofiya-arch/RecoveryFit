import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_formatter.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';
import 'full_timer_modal.dart';

class RestTimerBar extends StatelessWidget {
  const RestTimerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActiveWorkoutCubit, ActiveWorkoutState>(
      buildWhen: (previous, current) {
        if (previous is ActiveWorkoutInProgress && current is ActiveWorkoutInProgress) {
          return previous.timerSecondsRemaining != current.timerSecondsRemaining ||
              previous.timerTotalDuration != current.timerTotalDuration ||
              previous.isTimerRunning != current.isTimerRunning ||
              previous.isStopwatchMode != current.isStopwatchMode ||
              previous.stopwatchSeconds != current.stopwatchSeconds;
        }
        return previous.runtimeType != current.runtimeType;
      },
      builder: (context, state) {
        if (state is! ActiveWorkoutInProgress) {
          return const SizedBox.shrink();
        }
        return _RestTimerBarBody(state: state);
      },
    );
  }
}

class _RestTimerBarBody extends StatelessWidget {
  final ActiveWorkoutInProgress state;

  const _RestTimerBarBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActiveWorkoutCubit>();
    final bool hasActiveTime = state.isTimerRunning ||
        state.timerSecondsRemaining > 0 ||
        state.stopwatchSeconds > 0;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: SafeArea(
        top: false,
        child: hasActiveTime ? _ActiveTimerRow(state: state, cubit: cubit) : _IdleTimerRow(cubit: cubit),
      ),
    );
  }
}

class _ActiveTimerRow extends StatelessWidget {
  final ActiveWorkoutInProgress state;
  final ActiveWorkoutCubit cubit;

  const _ActiveTimerRow({required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final bool isStopwatch = state.isStopwatchMode;
    final int displaySeconds = isStopwatch ? state.stopwatchSeconds : state.timerSecondsRemaining;
    final double progress = (!isStopwatch && state.timerTotalDuration > 0)
        ? (state.timerSecondsRemaining / state.timerTotalDuration).clamp(0.0, 1.0)
        : 1.0;

    return Row(
      children: [
        GestureDetector(
          onTap: () => _openFullTimerModal(context),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  value: isStopwatch ? null : progress,
                  strokeWidth: 4.5,
                  backgroundColor: const Color(0xFF1E293B),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0284C7)),
                ),
              ),
              Icon(
                isStopwatch
                    ? Icons.timer
                    : (state.isTimerRunning ? Icons.hourglass_top_rounded : Icons.pause),
                color: const Color(0xFF38BDF8),
                size: 20,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => _openFullTimerModal(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        DateFormatter.formatSeconds(displaySeconds),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.open_in_full,
                        size: 13,
                        color: Color(0xFF38BDF8),
                      ),
                    ],
                  ),
                  Text(
                    isStopwatch
                        ? (state.isTimerRunning ? 'Секундомір іде' : 'Секундомір на паузі')
                        : (state.isTimerRunning ? 'Відпочинок...' : 'Пауза'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white60,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!isStopwatch)
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Text(
              '-15s',
              style: TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            tooltip: '-15 секунд',
            onPressed: () => cubit.adjustTimer(-15),
          ),
        if (!isStopwatch)
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Text(
              '+15s',
              style: TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            tooltip: '+15 секунд',
            onPressed: () => cubit.adjustTimer(15),
          ),
        IconButton(
          icon: Icon(
            state.isTimerRunning ? Icons.pause_circle_filled : Icons.play_circle_filled,
            color: const Color(0xFF0284C7),
            size: 32,
          ),
          tooltip: state.isTimerRunning ? 'Пауза' : 'Продовжити',
          onPressed: () {
            if (isStopwatch) {
              cubit.togglePlayPauseStopwatch();
            } else {
              cubit.togglePlayPauseTimer();
            }
          },
        ),
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: const Icon(Icons.close, color: Colors.white38, size: 20),
          tooltip: 'Скинути таймер',
          onPressed: () {
            if (isStopwatch) {
              cubit.resetStopwatch();
            } else {
              cubit.stopRestTimer();
            }
          },
        ),
      ],
    );
  }
}

class _IdleTimerRow extends StatelessWidget {
  final ActiveWorkoutCubit cubit;

  const _IdleTimerRow({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.timer_outlined, color: Color(0xFF38BDF8), size: 22),
          tooltip: 'Відкрити годинник',
          onPressed: () => _openFullTimerModal(context),
        ),
        const Text(
          'Відпочинок:',
          style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        _DarkTimerChip(label: '60с', seconds: 60, cubit: cubit),
        const SizedBox(width: 6),
        _DarkTimerChip(label: '90с', seconds: 90, cubit: cubit),
        const SizedBox(width: 6),
        _DarkTimerChip(label: '120с', seconds: 120, cubit: cubit),
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.open_in_full, color: Colors.white70, size: 18),
          tooltip: 'Розгорнути таймер',
          onPressed: () => _openFullTimerModal(context),
        ),
      ],
    );
  }
}

class _DarkTimerChip extends StatelessWidget {
  final String label;
  final int seconds;
  final ActiveWorkoutCubit cubit;

  const _DarkTimerChip({
    required this.label,
    required this.seconds,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => cubit.startRestTimer(seconds),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF374151)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF38BDF8),
          ),
        ),
      ),
    );
  }
}

void _openFullTimerModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const FullTimerModal(),
  );
}
