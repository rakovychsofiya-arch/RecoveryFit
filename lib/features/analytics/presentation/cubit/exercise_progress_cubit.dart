import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/services/exercise_progress_calculator.dart';
import '../../domain/usecases/get_exercise_progress_usecase.dart';
import 'exercise_progress_state.dart';

class ExerciseProgressCubit extends Cubit<ExerciseProgressState> {
  final GetExerciseProgressUseCase getExerciseProgressUseCase;

  ExerciseProgressSourceData? _cachedData;
  List<ExerciseKey> _availableExercises = const [];
  ExerciseKey? _selectedExercise;
  ExerciseProgressPeriod _period = ExerciseProgressPeriod.ninetyDays;
  ExerciseProgressMetric _metric = ExerciseProgressMetric.estimated1Rm;

  ExerciseProgressCubit({
    required this.getExerciseProgressUseCase,
  }) : super(ExerciseProgressInitial());

  Future<void> load({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedData != null) {
      _recomputeAndEmit();
      return;
    }

    emit(ExerciseProgressLoading());
    try {
      _cachedData = await getExerciseProgressUseCase();
      _availableExercises = ExerciseProgressCalculator.extractAvailableExercises(
        _cachedData!.workouts,
      );

      if (_availableExercises.isEmpty) {
        emit(const ExerciseProgressEmpty());
        return;
      }

      if (_selectedExercise == null ||
          !_availableExercises.any((e) => e.normalizedId == _selectedExercise!.normalizedId)) {
        _selectedExercise = _availableExercises.first;
      } else {
        _selectedExercise = _availableExercises.firstWhere(
          (e) => e.normalizedId == _selectedExercise!.normalizedId,
        );
      }

      _recomputeAndEmit();
    } catch (e) {
      emit(ExerciseProgressError('Не вдалося завантажити силову аналітику: $e'));
    }
  }

  void selectExercise(ExerciseKey key) {
    _selectedExercise = key;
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

  void changeMetric(ExerciseProgressMetric metric) {
    _metric = metric;
    final current = state;
    if (current is! ExerciseProgressLoaded) return;
    emit(
      ExerciseProgressLoaded(
        availableExercises: current.availableExercises,
        selectedExercise: current.selectedExercise,
        period: current.period,
        selectedMetric: metric,
        analytics: current.analytics,
        selectedPointIndex: current.selectedPointIndex,
      ),
    );
  }

  void selectPointIndex(int index) {
    final current = state;
    if (current is! ExerciseProgressLoaded) return;
    if (index < 0 || index >= current.analytics.points.length) return;
    emit(
      ExerciseProgressLoaded(
        availableExercises: current.availableExercises,
        selectedExercise: current.selectedExercise,
        period: current.period,
        selectedMetric: current.selectedMetric,
        analytics: current.analytics,
        selectedPointIndex: index,
      ),
    );
  }

  Future<void> refresh() => load(forceRefresh: true);

  void _recomputeAndEmit() {
    if (_cachedData == null || _availableExercises.isEmpty || _selectedExercise == null) {
      emit(const ExerciseProgressEmpty());
      return;
    }

    final analytics = ExerciseProgressCalculator.analyze(
      exerciseKey: _selectedExercise!,
      period: _period,
      workouts: _cachedData!.workouts,
      sleepSessions: _cachedData!.sleepSessions,
      now: DateTime.now(),
    );

    final validMetrics = analytics.availableMetrics;
    if (!validMetrics.contains(_metric)) {
      _metric = validMetrics.first;
    }

    final int? latestIndex = analytics.points.isEmpty ? null : analytics.points.length - 1;

    emit(
      ExerciseProgressLoaded(
        availableExercises: _availableExercises,
        selectedExercise: _selectedExercise!,
        period: _period,
        selectedMetric: _metric,
        analytics: analytics,
        selectedPointIndex: latestIndex,
      ),
    );
  }
}
