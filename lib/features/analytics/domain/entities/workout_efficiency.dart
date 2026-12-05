import 'package:equatable/equatable.dart';
import 'exercise_progress.dart';

enum WorkoutFocusCategory {
  legs('Ноги'),
  upper('Верх'),
  mixed('Верх + Низ');

  final String label;

  const WorkoutFocusCategory(this.label);
}

enum EfficiencyChartMetric {
  efficiencyFactor('EF (Економічність)', ''),
  tonnage('Тоннаж', 'кг');

  final String label;
  final String unit;

  const EfficiencyChartMetric(this.label, this.unit);
}

class WorkoutEfficiencyPoint extends Equatable {
  final String workoutId;
  final String title;
  final DateTime date;
  final WorkoutFocusCategory focus;
  final double totalTonnage;
  final int workingSetsCount;
  final int? durationMinutes;
  final int? avgHeartRate;
  final int? caloriesBurned;
  final double? tonnageDensity; // кг/хв
  final double? efficiencyFactor; // (Тоннаж / Тривалість) / ЧСС_сер

  const WorkoutEfficiencyPoint({
    required this.workoutId,
    required this.title,
    required this.date,
    required this.focus,
    required this.totalTonnage,
    required this.workingSetsCount,
    this.durationMinutes,
    this.avgHeartRate,
    this.caloriesBurned,
    this.tonnageDensity,
    this.efficiencyFactor,
  });

  bool get hasWatchMetrics =>
      efficiencyFactor != null &&
      efficiencyFactor! > 0 &&
      avgHeartRate != null &&
      avgHeartRate! > 0 &&
      durationMinutes != null &&
      durationMinutes! > 0;

  @override
  List<Object?> get props => [
        workoutId,
        title,
        date,
        focus,
        totalTonnage,
        workingSetsCount,
        durationMinutes,
        avgHeartRate,
        caloriesBurned,
        tonnageDensity,
        efficiencyFactor,
      ];
}

class WorkoutEfficiencyAnalytics extends Equatable {
  final WorkoutFocusCategory selectedCategory;
  final ExerciseProgressPeriod period;
  final Map<WorkoutFocusCategory, int> categoryWorkoutCounts;
  final Map<WorkoutFocusCategory, int> categoryWatchCounts;
  final List<WorkoutEfficiencyPoint> pointsInCategory;
  final List<WorkoutEfficiencyPoint> watchEfPoints;
  final double? averageEf;
  final double? averageDensity;
  final double? averageHeartRate;
  final double totalTonnage;
  final double? efDeltaPercent;
  final List<ExerciseInsight> insights;

  const WorkoutEfficiencyAnalytics({
    required this.selectedCategory,
    required this.period,
    required this.categoryWorkoutCounts,
    required this.categoryWatchCounts,
    required this.pointsInCategory,
    required this.watchEfPoints,
    this.averageEf,
    this.averageDensity,
    this.averageHeartRate,
    required this.totalTonnage,
    this.efDeltaPercent,
    required this.insights,
  });

  @override
  List<Object?> get props => [
        selectedCategory,
        period,
        categoryWorkoutCounts,
        categoryWatchCounts,
        pointsInCategory,
        watchEfPoints,
        averageEf,
        averageDensity,
        averageHeartRate,
        totalTonnage,
        efDeltaPercent,
        insights,
      ];
}
