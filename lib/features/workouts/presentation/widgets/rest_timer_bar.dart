import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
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
    final p = _TimerBarPalette.of(context);
    final bool hasActiveTime = state.isTimerRunning ||
        state.timerSecondsRemaining > 0 ||
        state.stopwatchSeconds > 0;

    return Container(
      decoration: BoxDecoration(
        color: p.bg,
        border: p.isDark ? null : Border(top: BorderSide(color: p.chipBorder)),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: SafeArea(
        top: false,
        child: hasActiveTime
            ? _ActiveTimerRow(state: state, cubit: cubit, p: p)
            : _IdleTimerRow(cubit: cubit, p: p),
      ),
    );
  }
}

class _ActiveTimerRow extends StatelessWidget {
  final ActiveWorkoutInProgress state;
  final ActiveWorkoutCubit cubit;
  final _TimerBarPalette p;

  const _ActiveTimerRow({
    required this.state,
    required this.cubit,
    required this.p,
  });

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
                  backgroundColor: p.track,
                  valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                ),
              ),
              Icon(
                isStopwatch
                    ? Icons.timer
                    : (state.isTimerRunning ? Icons.hourglass_top_rounded : Icons.pause),
                color: p.accentBright,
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
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: p.textPrimary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.open_in_full,
                        size: 13,
                        color: p.accentBright,
                      ),
                    ],
                  ),
                  Text(
                    isStopwatch
                        ? (state.isTimerRunning ? 'Секундомір іде' : 'Секундомір на паузі')
                        : (state.isTimerRunning ? 'Відпочинок...' : 'Пауза'),
                    style: TextStyle(
                      fontSize: 11,
                      color: p.textSecondary,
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
            icon: Text(
              '-15s',
              style: TextStyle(
                color: p.accentBright,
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
            icon: Text(
              '+15s',
              style: TextStyle(
                color: p.accentBright,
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
            color: p.accent,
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
          icon: Icon(Icons.close, color: p.textMuted, size: 20),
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
  final _TimerBarPalette p;

  const _IdleTimerRow({required this.cubit, required this.p});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.timer_outlined, color: p.accentBright, size: 22),
          tooltip: 'Відкрити годинник',
          onPressed: () => _openFullTimerModal(context),
        ),
        Text(
          'Відпочинок:',
          style: TextStyle(fontSize: 13, color: p.textSecondary, fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        _ThemedTimerChip(label: '60с', seconds: 60, cubit: cubit, p: p),
        const SizedBox(width: 6),
        _ThemedTimerChip(label: '90с', seconds: 90, cubit: cubit, p: p),
        const SizedBox(width: 6),
        _ThemedTimerChip(label: '120с', seconds: 120, cubit: cubit, p: p),
        const SizedBox(width: 4),
        IconButton(
          icon: Icon(Icons.open_in_full, color: p.textSecondary, size: 18),
          tooltip: 'Розгорнути таймер',
          onPressed: () => _openFullTimerModal(context),
        ),
      ],
    );
  }
}

class _ThemedTimerChip extends StatelessWidget {
  final String label;
  final int seconds;
  final ActiveWorkoutCubit cubit;
  final _TimerBarPalette p;

  const _ThemedTimerChip({
    required this.label,
    required this.seconds,
    required this.cubit,
    required this.p,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => cubit.startRestTimer(seconds),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.chipBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.accentBright,
          ),
        ),
      ),
    );
  }
}

class _TimerBarPalette {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color track;
  final Color chipBorder;
  final Color accent;
  final Color accentBright;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color shadow;

  const _TimerBarPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.track,
    required this.chipBorder,
    required this.accent,
    required this.accentBright,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.shadow,
  });

  factory _TimerBarPalette.of(BuildContext context) {
    final c = AppTheme.of(context);
    if (c.isDark) {
      return _TimerBarPalette(
        isDark: true,
        bg: const Color(0xFF111827),
        surface: const Color(0xFF1F2937),
        track: const Color(0xFF1E293B),
        chipBorder: const Color(0xFF374151),
        accent: const Color(0xFF0284C7),
        accentBright: const Color(0xFF38BDF8),
        textPrimary: Colors.white,
        textSecondary: Colors.white70,
        textMuted: Colors.white38,
        shadow: Colors.black.withAlpha(40),
      );
    }
    return _TimerBarPalette(
      isDark: false,
      bg: c.cardBg,
      surface: c.elevatedBg,
      track: c.elevatedBg,
      chipBorder: c.border,
      accent: c.primaryAccent,
      accentBright: c.primarySoft,
      textPrimary: c.textPrimary,
      textSecondary: c.textSecondary,
      textMuted: c.textMuted,
      shadow: Colors.black.withAlpha(18),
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
