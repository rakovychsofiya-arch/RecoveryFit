import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/usecases/get_exercises_usecase.dart';
import '../cubit/active_workout_cubit.dart';
import '../cubit/active_workout_state.dart';
import '../cubit/workout_history_cubit.dart';
import '../widgets/exercise_card.dart';
import '../widgets/exercise_picker_dialog.dart';
import '../widgets/rest_timer_bar.dart';

class ActiveStrengthWorkoutPage extends StatelessWidget {
  final GetExercisesUseCase getExercisesUseCase;

  const ActiveStrengthWorkoutPage({
    super.key,
    required this.getExercisesUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActiveWorkoutCubit, ActiveWorkoutState>(
      buildWhen: (previous, current) {
        if (previous is ActiveWorkoutInProgress && current is ActiveWorkoutInProgress) {
          return !identical(previous.session, current.session);
        }
        return true;
      },
      listener: (context, state) {
        if (state is ActiveWorkoutSaved) {
          context.read<WorkoutHistoryCubit>().loadHistory();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Тренування успішно збережено в історію!'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
          Navigator.pop(context);
        } else if (state is ActiveWorkoutError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        if (state is! ActiveWorkoutInProgress || state.session is! StrengthWorkoutSession) {
          return const Scaffold(
            body: Center(child: Text('Немає активного тренування')),
          );
        }

        final session = state.session as StrengthWorkoutSession;
        final cubit = context.read<ActiveWorkoutCubit>();

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _showExitConfirmationDialog(context);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Вийти з тренування',
                onPressed: () => _showExitConfirmationDialog(context),
              ),
              title: Text(session.title),
              actions: [
                TextButton.icon(
                  onPressed: () {
                    _showFinishDialog(context, cubit);
                  },
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text(
                    'Завершити',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: const RestTimerBar(),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Дата: ${DateFormatter.formatDate(session.date)} • ${session.exercises.length} вправ',
                  style: TextStyle(color: AppTheme.of(context).textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < session.exercises.length; i++)
                  ExerciseCard(
                    exercise: session.exercises[i],
                    exerciseIndex: i,
                  ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final selected = await showModalBottomSheet<Exercise>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => ExercisePickerDialog(getExercisesUseCase: getExercisesUseCase),
                    );
                    if (selected != null) {
                      cubit.addExercise(selected);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Додати вправу з каталогу'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFinishDialog(BuildContext context, ActiveWorkoutCubit cubit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Завершити тренування?'),
        content: const Text('Усі виконані підходи будуть збережені у вашу базу даних.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Продовжити'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              cubit.saveWorkout();
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Перервати тренування?'),
        content: const Text('Усі поточні виконані підходи не будуть збережені. Ви дійсно бажаєте вийти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Продовжити тренування'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Вийти без збереження'),
          ),
        ],
      ),
    );
  }
}
