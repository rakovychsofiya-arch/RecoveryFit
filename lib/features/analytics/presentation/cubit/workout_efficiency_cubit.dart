import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/entities/workout_efficiency.dart';
import '../../domain/services/workout_efficiency_calculator.dart';
import '../../domain/usecases/get_workout_analytics_usecase.dart';
import 'workout_efficiency_state.dart';

class WorkoutEfficiencyCubit extends Cubit<WorkoutEfficiencyState> {
  final GetWorkoutAnalyticsUseCase getWorkoutAnalyticsUseCase;

  WorkoutAnalyticsSourceData? _cachedData;
  WorkoutFocusCategory _category = WorkoutFocusCategory.legs;
  ExerciseProgressPeriod _period = ExerciseProgressPeriod.ninetyDays;
  EfficiencyChartMetric _metric = EfficiencyChartMetric.efficiencyFactor;

  WorkoutEfficiencyCubit({
    required this.getWorkoutAnalyticsUseCase,
  }) : super(WorkoutEfficiencyInitial());

  Future<void> load({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedData != null) {
      _recomputeAndEmit();
      return;
    }

    emit(WorkoutEfficiencyLoading());
    try {
      final data = await getWorkoutAnalyticsUseCase();
      _cachedData = data;
      _category = WorkoutEfficiencyCalculator.pickDefaultCategory(
        workouts: data.workouts,
        catalog: data.exerciseCatalog,
      );
      _recomputeAndEmit();
    } catch (e) {
      emit(WorkoutEfficiencyError('Не вдалося завантажити аналітику навантаження: $e'));
    }
  }

  void changeCategory(WorkoutFocusCategory category) {
    _category = category;
    if (_cachedData == null) {
      load();
      return;
    }
    _recomputeAndEmit();
  }

  void changePeriod(ExerciseProgressPeriod period) {
    _period = period;
    if (_cachedData == null) {
      load();
      return;
    }
    _recomputeAndEmit();
  }

  void changeMetric(EfficiencyChartMetric metric) {
    _metric = metric;
    _recomputeAndEmit();
  }

  void selectPointIndex(int index) {
    final current = state;
    if (current is! WorkoutEfficiencyLoaded) return;
    if (index < 0 || index >= current.activeChartPoints.length) return;
    emit(
      WorkoutEfficiencyLoaded(
        analytics: current.analytics,
        selectedMetric: current.selectedMetric,
        selectedPointIndex: index,
      ),
    );
  }

  Future<void> refresh() => load(forceRefresh: true);

  void _recomputeAndEmit() {
    if (_cachedData == null) return;

    final analytics = WorkoutEfficiencyCalculator.analyze(
      category: _category,
      period: _period,
      workouts: _cachedData!.workouts,
      catalog: _cachedData!.exerciseCatalog,
      now: DateTime.now(),
    );

    final activePoints = _metric == EfficiencyChartMetric.efficiencyFactor
        ? analytics.watchEfPoints
        : analytics.pointsInCategory.where((p) => p.totalTonnage > 0).toList();

    emit(
      WorkoutEfficiencyLoaded(
        analytics: analytics,
        selectedMetric: _metric,
        selectedPointIndex: activePoints.isEmpty ? null : activePoints.length - 1,
      ),
    );
  }
}
