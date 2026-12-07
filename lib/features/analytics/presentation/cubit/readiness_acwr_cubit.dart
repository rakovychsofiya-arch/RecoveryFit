import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/readiness_acwr.dart';
import '../../domain/usecases/get_readiness_acwr_usecase.dart';
import 'readiness_acwr_state.dart';

class ReadinessAcwrCubit extends Cubit<ReadinessAcwrState> {
  final GetReadinessAcwrUseCase getReadinessAcwrUseCase;

  ReadinessAcwrAnalytics? _cachedAnalytics;
  DateTime? _lastFetchTime;
  AcwrChartViewMode _chartMode = AcwrChartViewMode.ratio;

  ReadinessAcwrCubit({
    required this.getReadinessAcwrUseCase,
  }) : super(ReadinessAcwrInitial());

  Future<void> load({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cachedAnalytics != null &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!).inMinutes < 3) {
      _emitLoaded(_cachedAnalytics!);
      return;
    }

    if (_cachedAnalytics == null) {
      emit(ReadinessAcwrLoading());
    }

    try {
      final analytics = await getReadinessAcwrUseCase();
      _cachedAnalytics = analytics;
      _lastFetchTime = DateTime.now();
      _emitLoaded(analytics);
    } catch (e) {
      emit(ReadinessAcwrError('Не вдалося розрахувати готовність та ACWR: $e'));
    }
  }

  void changeChartMode(AcwrChartViewMode mode) {
    _chartMode = mode;
    final current = state;
    if (current is ReadinessAcwrLoaded) {
      emit(
        ReadinessAcwrLoaded(
          analytics: current.analytics,
          chartMode: _chartMode,
          selectedTimelineIndex: current.selectedTimelineIndex,
        ),
      );
    }
  }

  void selectTimelineIndex(int? index) {
    final current = state;
    if (current is! ReadinessAcwrLoaded) return;
    final nextIndex = current.selectedTimelineIndex == index ? null : index;
    emit(
      ReadinessAcwrLoaded(
        analytics: current.analytics,
        chartMode: _chartMode,
        selectedTimelineIndex: nextIndex,
      ),
    );
  }

  Future<void> refresh() => load(forceRefresh: true);

  void _emitLoaded(ReadinessAcwrAnalytics analytics) {
    final int? latestIndex =
        analytics.timeline28d.isNotEmpty ? analytics.timeline28d.length - 1 : null;
    emit(
      ReadinessAcwrLoaded(
        analytics: analytics,
        chartMode: _chartMode,
        selectedTimelineIndex: latestIndex,
      ),
    );
  }
}
