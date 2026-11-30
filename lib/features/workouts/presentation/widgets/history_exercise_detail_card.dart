import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_enums.dart';
import '../../domain/entities/workout_exercise.dart';
import 'equipment_label.dart';

class HistoryExerciseDetailCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int index;

  const HistoryExerciseDetailCard({
    super.key,
    required this.exercise,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$index. ${exercise.name}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    equipmentLabel(exercise.equipment),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
            if (exercise.notes != null && exercise.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_outlined, size: 14, color: Colors.blueGrey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Нотатка: "${exercise.notes}"',
                      style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.blueGrey),
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 16),
            Table(
              columnWidths: const {
                0: FixedColumnWidth(36),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
                3: FlexColumnWidth(),
              },
              children: [
                const TableRow(
                  children: [
                    Text('Сет', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
                    Text('Вага', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
                    Text('Повтор.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
                    Text('Тип', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
                  ],
                ),
                for (var set in exercise.sets)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('#${set.setNumber}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          exercise.equipment == EquipmentType.bodyweight
                              ? 'Власна'
                              : '${set.weight.toStringAsFixed(1).replaceAll('.0', '')} кг',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('${set.reps}', style: const TextStyle(fontSize: 12)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          set.category == SetCategory.warmup ? 'Розминка' : 'Робочий',
                          style: TextStyle(
                            fontSize: 11,
                            color: set.category == SetCategory.warmup ? Colors.orange.shade800 : Colors.black87,
                            fontWeight: set.category == SetCategory.warmup ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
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
