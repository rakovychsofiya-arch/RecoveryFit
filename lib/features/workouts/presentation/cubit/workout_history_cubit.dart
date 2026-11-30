import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/usecases/delete_workout_usecase.dart';
import '../../domain/usecases/get_workout_usecase.dart';
import '../../domain/usecases/save_workout_usecase.dart';
import '../../domain/usecases/sync_workouts_with_health_usecase.dart';
import 'workout_history_state.dart';

class WorkoutHistoryCubit extends Cubit<WorkoutHistoryState> {
  final GetWorkoutsUseCase getWorkoutsUseCase;
  final DeleteWorkoutUseCase deleteWorkoutUseCase;
  final SaveWorkoutUseCase saveWorkoutUseCase;
  final SyncWorkoutsWithHealthUseCase? syncWorkoutsWithHealthUseCase;

  WorkoutHistoryCubit({
    required this.getWorkoutsUseCase,
    required this.deleteWorkoutUseCase,
    required this.saveWorkoutUseCase,
    this.syncWorkoutsWithHealthUseCase,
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
}
