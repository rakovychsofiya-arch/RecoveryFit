import 'package:equatable/equatable.dart';
import '../../../workouts/domain/entities/workout_enums.dart';
import '../../../workouts/domain/entities/workout_set.dart';
import '../../../workouts/presentation/widgets/equipment_label.dart';

enum ExerciseProgressPeriod {
  thirtyDays(30, '30 днів'),
  ninetyDays(90, '90 днів'),
  allTime(0, 'Весь час');

  final int days;
  final String label;

  const ExerciseProgressPeriod(this.days, this.label);
}

enum ExerciseProgressMetric {
  maxWeight('Робоча вага', 'кг'),
  maxReps('Повторення', 'повт.'),
  totalReps('Сума повторів', 'повт.');

  final String label;
  final String unit;

  const ExerciseProgressMetric(this.label, this.unit);

  String labelForMode(bool isBodyweightMode) {
    if (this == ExerciseProgressMetric.maxReps && isBodyweightMode) {
      return 'Макс. повторів';
    }
    return label;
  }
}

enum ExerciseInsightSeverity {
  good,
  info,
  warning,
}

class ExerciseInsight extends Equatable {
  final String title;
  final String description;
  final ExerciseInsightSeverity severity;

  const ExerciseInsight({
    required this.title,
    required this.description,
    required this.severity,
  });

  @override
  List<Object?> get props => [title, description, severity];
}

class ExerciseKey extends Equatable {
  final String name;
  final EquipmentType equipment;
  final int sessionsCount;
  final DateTime lastPerformed;

  const ExerciseKey({
    required this.name,
    required this.equipment,
    this.sessionsCount = 1,
    required this.lastPerformed,
  });

  String get normalizedId => '${name.trim().toLowerCase()}|${equipment.name}';

  String get displayNameWithEquipment => '$name • ${equipmentLabel(equipment)}';

  @override
  List<Object?> get props => [normalizedId, equipment];
}

class ExerciseSessionPoint extends Equatable {
  final DateTime date;
  final String workoutId;
  final String workoutTitle;
  final List<WorkoutSet> workingSets;
  final WorkoutSet bestSet;
  final double estimated1Rm;
  final double maxWeight;
  final int repsAtMaxWeight;
  final int maxReps;
  final int totalReps;
  final int? sleepScore;
  final Duration? sleepDuration;
  final bool isPersonalRecord;

  const ExerciseSessionPoint({
    required this.date,
    required this.workoutId,
    required this.workoutTitle,
    required this.workingSets,
    required this.bestSet,
    required this.estimated1Rm,
    required this.maxWeight,
    required this.repsAtMaxWeight,
    required this.maxReps,
    required this.totalReps,
    this.sleepScore,
    this.sleepDuration,
    this.isPersonalRecord = false,
  });

  double valueForMetric(ExerciseProgressMetric metric) {
    return switch (metric) {
      ExerciseProgressMetric.maxWeight => maxWeight,
      ExerciseProgressMetric.maxReps => maxReps.toDouble(),
      ExerciseProgressMetric.totalReps => totalReps.toDouble(),
    };
  }

  @override
  List<Object?> get props => [
        date,
        workoutId,
        workoutTitle,
        bestSet.weight,
        bestSet.reps,
        estimated1Rm,
        maxWeight,
        repsAtMaxWeight,
        maxReps,
        totalReps,
        sleepScore,
        sleepDuration,
        isPersonalRecord,
      ];
}

class ExerciseProgressAnalytics extends Equatable {
  final ExerciseKey exerciseKey;
  final ExerciseProgressPeriod period;
  final bool isBodyweightMode;
  final List<ExerciseSessionPoint> points;
  final double allTimeBest1Rm;
  final double allTimeBestWeight;
  final int allTimeBestReps;
  final double? avgSleepScore;
  final List<ExerciseInsight> insights;

  const ExerciseProgressAnalytics({
    required this.exerciseKey,
    required this.period,
    required this.isBodyweightMode,
    required this.points,
    required this.allTimeBest1Rm,
    required this.allTimeBestWeight,
    required this.allTimeBestReps,
    this.avgSleepScore,
    required this.insights,
  });

  bool get hasData => points.isNotEmpty;

  List<ExerciseProgressMetric> get availableMetrics => isBodyweightMode
      ? const [
          ExerciseProgressMetric.maxReps,
          ExerciseProgressMetric.totalReps,
        ]
      : const [
          ExerciseProgressMetric.maxWeight,
          ExerciseProgressMetric.maxReps,
        ];

  @override
  List<Object?> get props => [
        exerciseKey,
        period,
        isBodyweightMode,
        points,
        allTimeBest1Rm,
        allTimeBestWeight,
        allTimeBestReps,
        avgSleepScore,
        insights,
      ];
}
