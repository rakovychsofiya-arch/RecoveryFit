import 'package:equatable/equatable.dart';
import '../../domain/entities/readiness_acwr.dart';

enum AcwrChartViewMode {
  ratio('Індекс ACWR'),
  loads('Гостре vs Хронічне');

  final String label;

  const AcwrChartViewMode(this.label);
}

abstract class ReadinessAcwrState extends Equatable {
  const ReadinessAcwrState();

  @override
  List<Object?> get props => [];
}

class ReadinessAcwrInitial extends ReadinessAcwrState {}

class ReadinessAcwrLoading extends ReadinessAcwrState {}

class ReadinessAcwrLoaded extends ReadinessAcwrState {
  final ReadinessAcwrAnalytics analytics;
  final AcwrChartViewMode chartMode;
  final int? selectedTimelineIndex;

  const ReadinessAcwrLoaded({
    required this.analytics,
    this.chartMode = AcwrChartViewMode.ratio,
    this.selectedTimelineIndex,
  });

  DailyAcwrPoint? get selectedPoint {
    final pts = analytics.timeline28d;
    if (selectedTimelineIndex == null ||
        selectedTimelineIndex! < 0 ||
        selectedTimelineIndex! >= pts.length) {
      return null;
    }
    return pts[selectedTimelineIndex!];
  }

  @override
  List<Object?> get props => [analytics, chartMode, selectedTimelineIndex];
}

class ReadinessAcwrError extends ReadinessAcwrState {
  final String message;

  const ReadinessAcwrError(this.message);

  @override
  List<Object?> get props => [message];
}
