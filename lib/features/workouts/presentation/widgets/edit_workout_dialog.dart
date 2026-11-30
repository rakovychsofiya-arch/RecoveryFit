import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/workout_session.dart';
import '../cubit/workout_history_cubit.dart';

void showEditWorkoutDialog(BuildContext context, WorkoutSession session) {
  final titleCtrl = TextEditingController(text: session.title);

  if (session is CardioWorkoutSession) {
    final distCtrl = TextEditingController(text: session.distanceInKm.toString());
    final durCtrl = TextEditingController(text: session.durationMinutes.toString());
    final hrCtrl = TextEditingController(text: session.avgHeartRate?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати кардіо'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Назва')),
              const SizedBox(height: 8),
              TextField(controller: distCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Дистанція (км)')),
              const SizedBox(height: 8),
              TextField(controller: durCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Час (хвилин)')),
              const SizedBox(height: 8),
              TextField(controller: hrCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Середній пульс (bpm, опційно)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Скасувати')),
          ElevatedButton(
            onPressed: () {
              final updated = session.copyWith(
                title: titleCtrl.text.trim(),
                distanceInKm: double.tryParse(distCtrl.text) ?? session.distanceInKm,
                durationMinutes: int.tryParse(durCtrl.text) ?? session.durationMinutes,
                avgHeartRate: int.tryParse(hrCtrl.text),
              );
              context.read<WorkoutHistoryCubit>().updateWorkout(updated);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Кардіо тренування оновлено!'), backgroundColor: AppTheme.primaryColor),
              );
            },
            child: const Text('Зберегти зміни'),
          ),
        ],
      ),
    );
  } else if (session is StretchingWorkoutSession) {
    final targetCtrl = TextEditingController(text: session.targetMuscleGroup);
    final durCtrl = TextEditingController(text: session.durationMinutes.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати розтяжку'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Назва')),
              const SizedBox(height: 8),
              TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Цільова група м\'язів')),
              const SizedBox(height: 8),
              TextField(controller: durCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Час (хвилин)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Скасувати')),
          ElevatedButton(
            onPressed: () {
              final updated = session.copyWith(
                title: titleCtrl.text.trim(),
                targetMuscleGroup: targetCtrl.text.trim(),
                durationMinutes: int.tryParse(durCtrl.text) ?? session.durationMinutes,
              );
              context.read<WorkoutHistoryCubit>().updateWorkout(updated);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Розтяжку оновлено!'), backgroundColor: AppTheme.primaryColor),
              );
            },
            child: const Text('Зберегти зміни'),
          ),
        ],
      ),
    );
  } else if (session is StrengthWorkoutSession) {
    final notesCtrl = TextEditingController(text: session.notes ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати силове тренування'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Назва')),
            const SizedBox(height: 8),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Нотатки')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Скасувати')),
          ElevatedButton(
            onPressed: () {
              final updated = session.copyWith(
                title: titleCtrl.text.trim(),
                notes: notesCtrl.text.trim(),
              );
              context.read<WorkoutHistoryCubit>().updateWorkout(updated);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Силове тренування оновлено!'), backgroundColor: AppTheme.primaryColor),
              );
            },
            child: const Text('Зберегти зміни'),
          ),
        ],
      ),
    );
  }
}
