import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/sleep_analytics.dart';
import '../../domain/services/muscle_balance_calculator.dart';
import '../../domain/usecases/get_workout_analytics_usecase.dart';
import 'muscle_balance_state.dart';

class MuscleBalanceCubit extends Cubit<MuscleBalanceState> {
  final GetWorkoutAnalyticsUseCase getWorkoutAnalyticsUseCase;

  WorkoutAnalyticsSourceData? _cachedData;
  AnalyticsPeriod _period = AnalyticsPeriod.twoWeeks;

  MuscleBalanceCubit({
    required this.getWorkoutAnalyticsUseCase,
  }) : super(MuscleBalanceInitial());

  AnalyticsPeriod get currentPeriod => _period;

  Future<void> load({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedData != null) {
      _recomputeAndEmit();
      return;
    }

    emit(MuscleBalanceLoading());
    try {
      _cachedData = await getWorkoutAnalyticsUseCase();
      _recomputeAndEmit();
    } catch (e) {
      emit(MuscleBalanceError('Не вдалося побудувати баланс м\'язів: $e'));
    }
  }

  void changePeriod(AnalyticsPeriod period) {
    _period = period;
    if (_cachedData == null) {
      load();
      return;
    }
    _recomputeAndEmit();
  }

  Future<void> refresh() => load(forceRefresh: true);

  void _recomputeAndEmit() {
    if (_cachedData == null) return;
    final analytics = MuscleBalanceCalculator.analyze(
      period: _period,
      workouts: _cachedData!.workouts,
      catalog: _cachedData!.exerciseCatalog,
      now: DateTime.now(),
    );
    emit(MuscleBalanceLoaded(analytics));
  }
}
