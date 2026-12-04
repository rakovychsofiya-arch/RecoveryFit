import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_session.dart';
import 'history_metric_item.dart';

class CardioDetailsCard extends StatelessWidget {
  final CardioWorkoutSession session;

  const CardioDetailsCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Card(
      color: c.elevatedBg,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_run, color: c.orangeAccent),
                const SizedBox(width: 8),
                Text(
                  'Параметри кардіо',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: c.textPrimary),
                ),
              ],
            ),
            const Divider(height: 20),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceAround,
                children: [
                  if (session.distanceInKm > 0)
                    HistoryMetricItem(value: '${session.distanceInKm} км', label: 'Дистанція'),
                  HistoryMetricItem(value: '${session.durationMinutes} хв', label: 'Час'),
                  if (session.caloriesBurned != null)
                    HistoryMetricItem(value: '${session.caloriesBurned} ккал', label: 'Калорії 🔥'),
                  if (session.avgHeartRate != null)
                    HistoryMetricItem(value: '${session.avgHeartRate} bpm', label: 'Пульс ❤️'),
                  if (session.trainingLoadIndex != null)
                    HistoryMetricItem(
                      value: '${session.trainingLoadIndex!.toStringAsFixed(1)}/10',
                      label: '${session.trainingLoadLabel ?? "Навантаженість"} ⚡',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
