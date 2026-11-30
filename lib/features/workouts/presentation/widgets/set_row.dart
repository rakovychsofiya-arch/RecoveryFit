import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_enums.dart';
import '../../domain/entities/workout_set.dart';
import '../cubit/active_workout_cubit.dart';

class SetRow extends StatelessWidget {
  final int exerciseIndex;
  final int setIndex;
  final WorkoutSet workoutSet;
  final bool isBodyweight;

  const SetRow({
    super.key,
    required this.exerciseIndex,
    required this.setIndex,
    required this.workoutSet,
    required this.isBodyweight,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActiveWorkoutCubit>();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: workoutSet.isCompleted ? const Color(0xFFF0FDF4) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#${workoutSet.setNumber}',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            flex: 3,
            child: isBodyweight
                ? Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Text(
                      'Власна',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                    ),
                  )
                : Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: TextFormField(
                      initialValue: workoutSet.weight.toStringAsFixed(1).replaceAll('.0', ''),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val);
                        if (parsed != null) {
                          cubit.updateSet(exerciseIndex, setIndex, weight: parsed);
                        }
                      },
                    ),
                  ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextFormField(
                initialValue: workoutSet.reps.toString(),
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null) {
                    cubit.updateSet(exerciseIndex, setIndex, reps: parsed);
                  }
                },
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                final newCat = workoutSet.category == SetCategory.working
                    ? SetCategory.warmup
                    : SetCategory.working;
                cubit.updateSet(exerciseIndex, setIndex, category: newCat);
              },
              child: Container(
                height: 38,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: workoutSet.category == SetCategory.warmup
                      ? Colors.orange.shade50
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: workoutSet.category == SetCategory.warmup
                        ? Colors.orange.shade300
                        : Colors.blue.shade300,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  workoutSet.category == SetCategory.warmup ? 'Розминка' : 'Робочий',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: workoutSet.category == SetCategory.warmup
                        ? Colors.orange.shade800
                        : Colors.blue.shade800,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 82,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                cubit.updateSet(exerciseIndex, setIndex, isCompleted: !workoutSet.isCompleted);
              },
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: workoutSet.isCompleted ? AppTheme.primaryColor : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: workoutSet.isCompleted ? AppTheme.primaryColor : Colors.grey.shade300,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      workoutSet.isCompleted ? Icons.check_circle : Icons.timer_outlined,
                      size: 15,
                      color: workoutSet.isCompleted ? Colors.white : Colors.black87,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      workoutSet.isCompleted ? 'Готово' : 'Відпочити',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: workoutSet.isCompleted ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
