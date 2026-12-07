import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';

class FullTimerModal extends StatelessWidget {
  const FullTimerModal({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActiveWorkoutCubit, ActiveWorkoutState>(
      builder: (context, state) {
        if (state is! ActiveWorkoutInProgress) {
          return const SizedBox.shrink();
        }

        final cubit = context.read<ActiveWorkoutCubit>();
        final isStopwatch = state.isStopwatchMode;
        final c = AppTheme.of(context);
        final bool isDark = c.isDark;

        final Color bg = isDark ? const Color(0xFF111827) : c.cardBg;
        final Color surface = isDark ? const Color(0xFF1F2937) : c.elevatedBg;
        final Color track = isDark ? const Color(0xFF1E293B) : c.elevatedBg;
        final Color accent = isDark ? const Color(0xFF0284C7) : c.primaryAccent;
        final Color accentBright = isDark ? const Color(0xFF38BDF8) : c.primarySoft;
        final Color textPrimary = isDark ? Colors.white : c.textPrimary;
        final Color textSecondary = isDark ? Colors.white70 : c.textSecondary;
        final Color textMuted = isDark ? Colors.white38 : c.textMuted;

        // Розрахунок прогресу для кола (від 0.0 до 1.0)
        double progress = 1.0;
        if (!isStopwatch && state.timerTotalDuration > 0) {
          progress = (state.timerSecondsRemaining / state.timerTotalDuration).clamp(0.0, 1.0);
        }

        final String displayTime = isStopwatch
            ? DateFormatter.formatSeconds(state.stopwatchSeconds)
            : DateFormatter.formatSeconds(state.timerSecondsRemaining);

        return Container(
          height: MediaQuery.of(context).size.height * 0.88,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // 1. Верхня панель (Згорнути та Заголовок)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down, size: 32, color: textSecondary),
                    tooltip: 'Згорнути та повернутись до вправ',
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Таймер відпочинку',
                    style: TextStyle(color: textPrimary, fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: 24, color: textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. Перемикач режимів: Timer / Stopwatch
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => cubit.setStopwatchMode(false),
                        child: Container(
                          decoration: BoxDecoration(
                            color: !isStopwatch ? accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Таймер',
                            style: TextStyle(
                              color: !isStopwatch ? Colors.white : textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => cubit.setStopwatchMode(true),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isStopwatch ? accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Секундомір',
                            style: TextStyle(
                              color: isStopwatch ? Colors.white : textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 3. Велике кільце з таймером у центрі та кнопками -15с / +15с
              SizedBox(
                width: 270,
                height: 270,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Фонове кільце
                    CustomPaint(
                      size: const Size(260, 260),
                      painter: _CircleTimerPainter(
                        progress: isStopwatch ? 1.0 : progress,
                        trackColor: track,
                        progressColor: accent,
                        strokeWidth: 9.0,
                      ),
                    ),

                    // Кнопка -15с зліва
                    if (!isStopwatch)
                      Positioned(
                        left: 20,
                        child: TextButton(
                          onPressed: () => cubit.adjustTimer(-15),
                          child: Text(
                            '-15s',
                            style: TextStyle(
                              color: accentBright,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    // Цифри таймера по центру
                    Text(
                      displayTime,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 54,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 2,
                      ),
                    ),

                    // Кнопка +15с справа
                    if (!isStopwatch)
                      Positioned(
                        right: 20,
                        child: TextButton(
                          onPressed: () => cubit.adjustTimer(15),
                          child: Text(
                            '+15s',
                            style: TextStyle(
                              color: accentBright,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const Spacer(),

              // 4. Головна закруглена кнопка дії (Start / Pause)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    if (isStopwatch) {
                      cubit.togglePlayPauseStopwatch();
                    } else {
                      cubit.togglePlayPauseTimer();
                    }
                  },
                  child: Text(
                    state.isTimerRunning ? 'Пауза' : 'Старт',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Додаткові дії (Скинути або швидкий вибір секунд)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      if (isStopwatch) {
                        cubit.resetStopwatch();
                      } else {
                        cubit.stopRestTimer();
                      }
                    },
                    icon: Icon(Icons.refresh, color: textSecondary, size: 18),
                    label: Text('Скинути', style: TextStyle(color: textSecondary)),
                  ),
                  if (!isStopwatch) ...[
                    const SizedBox(width: 16),
                    _quickTimeButton('60с', 60, cubit, track, textSecondary),
                    const SizedBox(width: 8),
                    _quickTimeButton('90с', 90, cubit, track, textSecondary),
                    const SizedBox(width: 8),
                    _quickTimeButton('120с', 120, cubit, track, textSecondary),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Підказка, що таймер не блокує вправи
              Text(
                '💡 Таймер продовжує йти у фоні! Натисніть "⌄", щоб редагувати вагу чи додавати сети.',
                textAlign: TextAlign.center,
                style: TextStyle(color: textMuted, fontSize: 11),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _quickTimeButton(
    String label,
    int seconds,
    ActiveWorkoutCubit cubit,
    Color chipBg,
    Color textColor,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => cubit.startRestTimer(seconds),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _CircleTimerPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _CircleTimerPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Track circle
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircleTimerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.progressColor != progressColor;
  }
}
