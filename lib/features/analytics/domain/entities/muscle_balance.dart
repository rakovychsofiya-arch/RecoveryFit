import 'package:equatable/equatable.dart';
import 'exercise_progress.dart';
import 'sleep_analytics.dart';

class MuscleRadarAxis extends Equatable {
  final String label;
  final double effectiveSets;
  final double tonnage;

  const MuscleRadarAxis({
    required this.label,
    required this.effectiveSets,
    required this.tonnage,
  });

  @override
  List<Object?> get props => [label, effectiveSets, tonnage];
}

class MuscleDetailLoad extends Equatable {
  final String muscleKey;
  final String label;
  final double effectiveSets;
  final int primarySets;
  final int secondarySets;
  final double tonnage;

  const MuscleDetailLoad({
    required this.muscleKey,
    required this.label,
    required this.effectiveSets,
    required this.primarySets,
    required this.secondarySets,
    required this.tonnage,
  });

  @override
  List<Object?> get props => [
        muscleKey,
        label,
        effectiveSets,
        primarySets,
        secondarySets,
        tonnage,
      ];
}

class MuscleBalanceAnalytics extends Equatable {
  final AnalyticsPeriod period;
  final int workoutsCount;
  final int totalRawWorkingSets;
  final List<MuscleRadarAxis> radarAxes;
  final List<MuscleDetailLoad> muscleDetails;
  final List<ExerciseInsight> insights;

  const MuscleBalanceAnalytics({
    required this.period,
    required this.workoutsCount,
    required this.totalRawWorkingSets,
    required this.radarAxes,
    required this.muscleDetails,
    required this.insights,
  });

  bool get hasData =>
      totalRawWorkingSets > 0 && radarAxes.any((a) => a.effectiveSets > 0);

  @override
  List<Object?> get props => [
        period,
        workoutsCount,
        totalRawWorkingSets,
        radarAxes,
        muscleDetails,
        insights,
      ];
}
