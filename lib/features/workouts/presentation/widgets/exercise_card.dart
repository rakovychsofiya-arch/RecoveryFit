import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_enums.dart';
import '../../domain/entities/workout_exercise.dart';
import '../cubit/active_workout_cubit.dart';
import 'equipment_label.dart';
import 'past_exercise_sheet.dart';
import 'set_row.dart';

class ExerciseCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;

  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.exerciseIndex,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final cubit = context.read<ActiveWorkoutCubit>();
    final bool isBodyweight = exercise.equipment == EquipmentType.bodyweight;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.visibility_outlined, size: 20, color: AppTheme.primaryColor),
                  tooltip: 'Минулі ваги цієї вправи',
                  onPressed: () => showPastExercisePerformance(context, exercise.name),
                ),
                DropdownButton<EquipmentType>(
                  value: exercise.equipment,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
                  items: EquipmentType.values.map((eq) {
                    return DropdownMenuItem(
                      value: eq,
                      child: Text(equipmentLabel(eq), style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (newEq) {
                    if (newEq != null) {
                      cubit.updateExerciseEquipment(exerciseIndex, newEq);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                  tooltip: 'Видалити вправу',
                  onPressed: () {
                    cubit.removeExercise(exerciseIndex);
                  },
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
              child: TextFormField(
                initialValue: exercise.notes ?? '',
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  hintText: 'Нотатка до вправи (наприклад: було важко на 3 сеті)...',
                  hintStyle: TextStyle(fontSize: 12, color: c.textMuted),
                  prefixIcon: Icon(Icons.edit_note, size: 18, color: c.primaryAccent),
                  filled: true,
                  fillColor: c.elevatedBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: c.border),
                  ),
                ),
                style: const TextStyle(fontSize: 12),
                onChanged: (val) => cubit.updateExerciseNotes(exerciseIndex, val),
              ),
            ),
            const Divider(height: 14),
            Row(
              children: [
                const SizedBox(width: 28, child: Text('Сет', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Text(
                      isBodyweight ? 'Вага' : 'Вага (кг)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
                const Expanded(flex: 3, child: Center(child: Text('Повтор.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                const Expanded(flex: 3, child: Center(child: Text('Тип', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
                const SizedBox(width: 82, child: Center(child: Text('Таймер', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)))),
              ],
            ),
            const SizedBox(height: 8),
            for (int setIndex = 0; setIndex < exercise.sets.length; setIndex++)
              SetRow(
                exerciseIndex: exerciseIndex,
                setIndex: setIndex,
                workoutSet: exercise.sets[setIndex],
                isBodyweight: isBodyweight,
              ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => cubit.addSet(exerciseIndex),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Додати підхід'),
            ),
          ],
        ),
      ),
    );
  }
}
