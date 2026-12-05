import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/usecases/delete_workout_usecase.dart';
import '../../domain/usecases/get_workout_usecase.dart';
import '../../domain/usecases/manage_demo_workouts_usecase.dart';
import '../../domain/usecases/save_workout_usecase.dart';
import '../../domain/usecases/sync_workouts_with_health_usecase.dart';
import 'workout_history_state.dart';

class WorkoutHistoryCubit extends Cubit<WorkoutHistoryState> {
  final GetWorkoutsUseCase getWorkoutsUseCase;
  final DeleteWorkoutUseCase deleteWorkoutUseCase;
  final SaveWorkoutUseCase saveWorkoutUseCase;
  final SyncWorkoutsWithHealthUseCase? syncWorkoutsWithHealthUseCase;
  final ManageDemoWorkoutsUseCase? manageDemoWorkoutsUseCase;

  WorkoutHistoryCubit({
    required this.getWorkoutsUseCase,
    required this.deleteWorkoutUseCase,
    required this.saveWorkoutUseCase,
    this.syncWorkoutsWithHealthUseCase,
    this.manageDemoWorkoutsUseCase,
  }) : super(WorkoutHistoryInitial());

  Future<void> loadHistory() async {
    emit(WorkoutHistoryLoading());
    try {
      final list = await getWorkoutsUseCase();
      emit(WorkoutHistoryLoaded(list));
    } catch (e) {
      emit(WorkoutHistoryError('Помилка завантаження історії: $e'));
    }
  }

  Future<SyncWorkoutsResult?> syncWithHealthConnect() async {
    if (syncWorkoutsWithHealthUseCase == null) return null;
    try {
      final result = await syncWorkoutsWithHealthUseCase!();
      await loadHistory();
      return result;
    } catch (e) {
      emit(WorkoutHistoryError('Помилка синхронізації з годинником: $e'));
      return null;
    }
  }

  Future<void> updateWorkout(WorkoutSession session) async {
    try {
      await saveWorkoutUseCase(session);
      await loadHistory();
    } catch (e) {
      emit(WorkoutHistoryError('Помилка оновлення тренування: $e'));
    }
  }

  Future<void> deleteWorkout(String id) async {
    try {
      await deleteWorkoutUseCase(id);
      await loadHistory();
    } catch (e) {
      emit(WorkoutHistoryError('Помилка видалення тренування: $e'));
    }
  }

  Future<int> seedDemoWorkouts() async {
    if (manageDemoWorkoutsUseCase == null) return 0;
    try {
      final count = await manageDemoWorkoutsUseCase!.seedDemoWorkouts();
      await loadHistory();
      return count;
    } catch (e) {
      emit(WorkoutHistoryError('Не вдалося додати демо-дані: $e'));
      return 0;
    }
  }

  Future<int> clearDemoWorkouts() async {
    if (manageDemoWorkoutsUseCase == null) return 0;
    try {
      final removed = await manageDemoWorkoutsUseCase!.clearDemoWorkouts();
      await loadHistory();
      return removed;
    } catch (e) {
      emit(WorkoutHistoryError('Не вдалося очистити демо-дані: $e'));
      return 0;
    }
  }
}
