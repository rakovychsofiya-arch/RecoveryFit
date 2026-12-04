import 'package:equatable/equatable.dart';

enum SleepQualityLevel {
  none,
  good,
  moderate,
  poor,
}

enum CalendarDayActivityKind {
  empty,
  workout,
  activeSteps,
  calmRest,
  lowResource,
}

class RecoveryCalendarDay extends Equatable {
  final DateTime date;
  final int dayNumber;
  final bool isFuture;
  final SleepQualityLevel sleepQuality;
  final CalendarDayActivityKind activityKind;
  final int? sleepScore;
  final Duration? sleepDuration;
  final int steps;
  final int workoutsCount;
  final List<String> workoutTitles;
  final String statusTag;
  final String summaryText;

  const RecoveryCalendarDay({
    required this.date,
    required this.dayNumber,
    required this.isFuture,
    required this.sleepQuality,
    required this.activityKind,
    this.sleepScore,
    this.sleepDuration,
    required this.steps,
    required this.workoutsCount,
    required this.workoutTitles,
    required this.statusTag,
    required this.summaryText,
  });

  bool get hasWorkout => workoutsCount > 0;
  bool get hasSleepData => sleepQuality != SleepQualityLevel.none;
  bool get hasAnyData => hasWorkout || hasSleepData || steps > 0;

  @override
  List<Object?> get props => [
        date,
        dayNumber,
        isFuture,
        sleepQuality,
        activityKind,
        sleepScore,
        sleepDuration,
        steps,
        workoutsCount,
        workoutTitles,
        statusTag,
        summaryText,
      ];
}

class RecoveryCalendarMonth extends Equatable {
  final DateTime month;
  final List<RecoveryCalendarDay> days;
  final int trainedDaysCount;
  final int goodSleepDaysCount;
  final int qualityRestDaysCount;
  final int overloadRiskDaysCount;

  const RecoveryCalendarMonth({
    required this.month,
    required this.days,
    required this.trainedDaysCount,
    required this.goodSleepDaysCount,
    required this.qualityRestDaysCount,
    required this.overloadRiskDaysCount,
  });

  @override
  List<Object?> get props => [
        month,
        days,
        trainedDaysCount,
        goodSleepDaysCount,
        qualityRestDaysCount,
        overloadRiskDaysCount,
      ];
}
