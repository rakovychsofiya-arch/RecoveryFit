import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_session.dart';

class StrengthSummaryCard extends StatelessWidget {
  final StrengthWorkoutSession session;

  const StrengthSummaryCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final totalExercises = session.exercises.length;
    final totalSets = session.exercises.fold<int>(0, (sum, e) => sum + e.sets.length);

    return Card(
      color: c.elevatedBg,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Text(
                  '$totalExercises',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.primarySoft),
                ),
                const SizedBox(height: 4),
                Text('Вправ', style: TextStyle(fontSize: 12, color: c.textSecondary)),
              ],
            ),
            Container(width: 1, height: 36, color: c.border),
            Column(
              children: [
                Text(
                  '$totalSets',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.primarySoft),
                ),
                const SizedBox(height: 4),
                Text('Підходів', style: TextStyle(fontSize: 12, color: c.textSecondary)),
              ],
            ),
            if (session.caloriesBurned != null) ...[
              Container(width: 1, height: 36, color: c.border),
              Column(
                children: [
                  Text(
                    '${session.caloriesBurned}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.orangeAccent),
                  ),
                  const SizedBox(height: 4),
                  Text('Ккал 🔥', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ],
              ),
            ],
            if (session.avgHeartRate != null) ...[
              Container(width: 1, height: 36, color: c.border),
              Column(
                children: [
                  Text(
                    '${session.avgHeartRate}',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.pinkAccent),
                  ),
                  const SizedBox(height: 4),
                  Text('BPM ❤️', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ],
              ),
            ],
            if (session.trainingLoadIndex != null) ...[
              Container(width: 1, height: 36, color: c.border),
              Column(
                children: [
                  Text(
                    session.trainingLoadIndex!.toStringAsFixed(1),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.mintAccent),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.trainingLoadLabel ?? "Навант."} ⚡',
                    style: TextStyle(fontSize: 11, color: c.textSecondary),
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
