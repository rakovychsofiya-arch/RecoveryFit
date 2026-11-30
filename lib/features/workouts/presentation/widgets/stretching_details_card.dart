import 'package:flutter/material.dart';
import '../../domain/entities/workout_session.dart';
import 'history_metric_item.dart';

class StretchingDetailsCard extends StatelessWidget {
  final StretchingWorkoutSession session;

  const StretchingDetailsCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.teal.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.self_improvement, color: Colors.teal),
                SizedBox(width: 8),
                Text('Параметри розтяжки', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                HistoryMetricItem(value: session.targetMuscleGroup, label: 'Цільова група'),
                HistoryMetricItem(value: '${session.durationMinutes} хв', label: 'Час'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
