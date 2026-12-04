import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_session.dart';

class StrengthSummaryCard extends StatelessWidget {
  final StrengthWorkoutSession session;

  const StrengthSummaryCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final totalExercises = session.exercises.length;
    final totalSets = session.exercises.fold<int>(0, (sum, e) => sum + e.sets.length);

    return Card(
      color: AppTheme.primaryColor.withAlpha(12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text(
                  '$totalExercises',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
                const SizedBox(height: 4),
                const Text('Вправ', style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
            Container(width: 1, height: 36, color: Colors.grey.shade300),
            Column(
              children: [
                Text(
                  '$totalSets',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
                const SizedBox(height: 4),
                const Text('Підходів', style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
            if (session.caloriesBurned != null) ...[
              Container(width: 1, height: 36, color: Colors.grey.shade300),
              Column(
                children: [
                  Text(
                    '${session.caloriesBurned}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange.shade700),
                  ),
                  const SizedBox(height: 4),
                  const Text('Ккал 🔥', style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ],
            if (session.avgHeartRate != null) ...[
              Container(width: 1, height: 36, color: Colors.grey.shade300),
              Column(
                children: [
                  Text(
                    '${session.avgHeartRate}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red.shade700),
                  ),
                  const SizedBox(height: 4),
                  const Text('BPM ❤️', style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ],
            if (session.trainingLoadIndex != null) ...[
              Container(width: 1, height: 36, color: Colors.grey.shade300),
              Column(
                children: [
                  Text(
                    session.trainingLoadIndex!.toStringAsFixed(1),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo.shade700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.trainingLoadLabel ?? "Навант."} ⚡',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
