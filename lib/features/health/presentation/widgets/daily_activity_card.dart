import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';

class DailyActivityCard extends StatelessWidget {
  final int steps;
  final double calories;
  final DateTime selectedDate;

  const DailyActivityCard({
    super.key,
    required this.steps,
    required this.calories,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    const targetSteps = 10000;
    final progress = (steps / targetSteps).clamp(0.0, 1.0);
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_walk, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      isToday ? 'Активність за сьогодні' : 'Активність за ${DateFormatter.formatDate(selectedDate)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  '${(progress * 100).toInt()}% норми',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: AppTheme.primaryColor,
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
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text('Кроків', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
                Container(width: 1, height: 36, color: Colors.grey.shade300),
                Column(
                  children: [
                    Text(
                      calories.toStringAsFixed(0),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text('Активні ккал', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
