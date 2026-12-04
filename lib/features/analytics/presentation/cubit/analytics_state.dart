import 'package:equatable/equatable.dart';
import '../../domain/entities/sleep_analytics.dart';

abstract class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object?> get props => [];
}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final SleepPeriodAnalytics sleepAnalytics;
  final int? selectedDayIndex;

  const AnalyticsLoaded({
    required this.sleepAnalytics,
    this.selectedDayIndex,
  });

  NightSleepAnalysis? get selectedNight {
    if (selectedDayIndex == null) return null;
    if (selectedDayIndex! < 0 || selectedDayIndex! >= sleepAnalytics.dailyPoints.length) {
      return null;
    }
    return sleepAnalytics.dailyPoints[selectedDayIndex!].analysis;
  }

  @override
  List<Object?> get props => [sleepAnalytics, selectedDayIndex];
}

class AnalyticsError extends AnalyticsState {
  final String message;

  const AnalyticsError(this.message);

  @override
  List<Object?> get props => [message];
}
