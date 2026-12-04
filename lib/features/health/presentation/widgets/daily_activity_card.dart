import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/health_metric.dart';
import 'weekly_steps_chart.dart';

class DailyActivityCard extends StatelessWidget {
  final int steps;
  final double calories;
  final DateTime selectedDate;
  final List<HealthMetric> weeklySteps;

  const DailyActivityCard({
    super.key,
    required this.steps,
    required this.calories,
    required this.selectedDate,
    this.weeklySteps = const [],
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    const targetSteps = 10000;
    final progress = (steps / targetSteps).clamp(0.0, 1.0);
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.cardGradientStart, c.cardGradientEnd],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.isDark
                ? const Color(0xFF130E24).withAlpha(65)
                : c.primaryAccent.withAlpha(22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.mintAccent.withAlpha(32),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.directions_walk, color: c.mintAccent, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isToday
                            ? 'Активність за сьогодні'
                            : 'Активність за ${DateFormatter.formatDate(selectedDate)}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.mintAccent.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(progress * 100).toInt()}% норми',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: c.mintAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: c.elevatedBg,
              valueColor: AlwaysStoppedAnimation<Color>(c.mintAccent),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    '$steps',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: c.textPrimary,
                    ),
                  ),
                  Text('Кроків', style: TextStyle(color: c.textSecondary, fontSize: 12)),
                ],
              ),
              Container(width: 1, height: 36, color: c.border),
              Column(
                children: [
                  Text(
                    calories.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: c.primarySoft,
                    ),
                  ),
                  Text('Активні ккал', style: TextStyle(color: c.textSecondary, fontSize: 12)),
                ],
              ),
            ],
          ),
          if (weeklySteps.isNotEmpty) ...[
            const SizedBox(height: 18),
            WeeklyStepsChart(
              weeklySteps: weeklySteps,
              selectedDate: selectedDate,
            ),
          ],
        ],
      ),
    );
  }
}
