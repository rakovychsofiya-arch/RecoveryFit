import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
          decoration: const BoxDecoration(
            color: Color(0xFF111827), // Стильний темний фон як на фото
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // 1. Верхня панель (Згорнути та Заголовок)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.keyboard_arrow_down, size: 32, color: Colors.white70),
                    tooltip: 'Згорнути та повернутись до вправ',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Таймер відпочинку',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 24, color: Colors.white54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. Перемикач режимів: Timer / Stopwatch (як на фото)
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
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
                            color: !isStopwatch ? const Color(0xFF0284C7) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Таймер',
                            style: TextStyle(
                              color: !isStopwatch ? Colors.white : Colors.white60,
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
                            color: isStopwatch ? const Color(0xFF0284C7) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Секундомір',
                            style: TextStyle(
                              color: isStopwatch ? Colors.white : Colors.white60,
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

              // 3. Велике синє кільце з таймером у центрі та кнопками -15с / +15с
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
                        trackColor: const Color(0xFF1E293B),
                        progressColor: const Color(0xFF0284C7),
                        strokeWidth: 9.0,
                      ),
                    ),

                    // Кнопка -15с зліва
                    if (!isStopwatch)
                      Positioned(
                        left: 20,
                        child: TextButton(
                          onPressed: () => cubit.adjustTimer(-15),
                          child: const Text(
                            '-15s',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    // Цифри таймера по центру
                    Text(
                      displayTime,
                      style: const TextStyle(
                        color: Colors.white,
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
                          child: const Text(
                            '+15s',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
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
                    backgroundColor: const Color(0xFF0284C7),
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
                    icon: const Icon(Icons.refresh, color: Colors.white60, size: 18),
                    label: const Text('Скинути', style: TextStyle(color: Colors.white70)),
                  ),
                  if (!isStopwatch) ...[
                    const SizedBox(width: 16),
                    _quickTimeButton('60с', 60, cubit),
                    const SizedBox(width: 8),
                    _quickTimeButton('90с', 90, cubit),
                    const SizedBox(width: 8),
                    _quickTimeButton('120с', 120, cubit),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Підказка, що таймер не блокує вправи
              const Text(
                '💡 Таймер продовжує йти у фоні! Натисніть "⌄", щоб редагувати вагу чи додавати сети.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _quickTimeButton(String label, int seconds, ActiveWorkoutCubit cubit) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => cubit.startRestTimer(seconds),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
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
