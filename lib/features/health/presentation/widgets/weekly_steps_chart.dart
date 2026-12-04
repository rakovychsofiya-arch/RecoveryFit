import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/health_metric.dart';

class WeeklyStepsChart extends StatefulWidget {
  final List<HealthMetric> weeklySteps;
  final DateTime selectedDate;

  const WeeklyStepsChart({
    super.key,
    required this.weeklySteps,
    required this.selectedDate,
  });

  @override
  State<WeeklyStepsChart> createState() => _WeeklyStepsChartState();
}

class _WeeklyStepsChartState extends State<WeeklyStepsChart> {
  int? _tappedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.weeklySteps.isEmpty) return const SizedBox.shrink();

    final c = AppTheme.of(context);
    const int targetSteps = 10000;
    final int maxObserved = widget.weeklySteps.fold<int>(
      targetSteps,
      (prev, e) => math.max(prev, e.stepsCount),
    );
    final double chartMax = math.max(targetSteps.toDouble(), maxObserved * 1.12);

    final totalSteps = widget.weeklySteps.fold<int>(0, (sum, m) => sum + m.stepsCount);
    final avgSteps = (totalSteps / widget.weeklySteps.length).round();

    final int activeIndex = _tappedIndex ?? (widget.weeklySteps.length - 1);
    final activeMetric = widget.weeklySteps[activeIndex.clamp(0, widget.weeklySteps.length - 1)];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Кроки за 7 днів',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Середнє: $avgSteps / день',
                style: TextStyle(color: c.textSecondary, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_weekdayFull(activeMetric.date)}: ${activeMetric.stepsCount} кроків',
            style: TextStyle(
              color: activeMetric.stepsCount >= targetSteps
                  ? c.mintAccent
                  : c.primarySoft,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 126,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const double barAreaHeight = 96;
                final double targetBottom = 24 + (targetSteps / chartMax) * barAreaHeight;

                return Stack(
                  children: [
                    // Лінія денної норми 10 000 кроків
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: targetBottom,
                      child: Container(
                        height: 1,
                        color: c.mintAccent.withAlpha(110),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: targetBottom + 2,
                      child: Text(
                        '10к',
                        style: TextStyle(
                          color: c.mintAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // Стовпчики по днях
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < widget.weeklySteps.length; i++)
                          Expanded(
                            child: _StepDayBar(
                              metric: widget.weeklySteps[i],
                              chartMax: chartMax,
                              barAreaHeight: barAreaHeight,
                              targetSteps: targetSteps,
                              isSelected: activeIndex == i,
                              isCurrentViewedDay: _isSameDay(widget.weeklySteps[i].date, widget.selectedDate),
                              dayLabel: _weekdayShort(widget.weeklySteps[i].date),
                              onTap: () => setState(() => _tappedIndex = i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _weekdayShort(DateTime d) {
    const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
    return names[d.weekday - 1];
  }

  String _weekdayFull(DateTime d) {
    const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '${names[d.weekday - 1]}, $day.$month';
  }
}

class _StepDayBar extends StatelessWidget {
  final HealthMetric metric;
  final double chartMax;
  final double barAreaHeight;
  final int targetSteps;
  final bool isSelected;
  final bool isCurrentViewedDay;
  final String dayLabel;
  final VoidCallback onTap;

  const _StepDayBar({
    required this.metric,
    required this.chartMax,
    required this.barAreaHeight,
    required this.targetSteps,
    required this.isSelected,
    required this.isCurrentViewedDay,
    required this.dayLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final ratio = metric.stepsCount <= 0
        ? 0.06
        : (metric.stepsCount / chartMax).clamp(0.10, 1.0);

    final Color barColor;
    if (metric.stepsCount >= targetSteps) {
      barColor = c.mintAccent;
    } else if (isCurrentViewedDay) {
      barColor = c.primaryAccent;
    } else {
      barColor = const Color(0xFF6366F1).withAlpha(185);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 18,
            height: barAreaHeight * ratio,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(10),
              border: isSelected ? Border.all(color: c.textPrimary, width: 1.6) : null,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 16,
            child: Text(
              dayLabel,
              style: TextStyle(
                color: isSelected || isCurrentViewedDay ? c.textPrimary : c.textMuted,
                fontSize: 10,
                fontWeight: isSelected || isCurrentViewedDay ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
