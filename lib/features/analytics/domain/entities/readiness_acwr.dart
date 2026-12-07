import 'package:equatable/equatable.dart';
import 'exercise_progress.dart';

enum ReadinessLevel {
  high('Висока готовність', 'Організм відновлений — можна планувати основне силове тренування.'),
  moderate('Помірний ресурс', 'Оптимально обрати легке кардіо, мобільність або знизити обсяг на 20%.'),
  low('Низьке відновлення', 'Рекомендовано спокійну прогулянку, легку розтяжку або день відпочинку.');

  final String label;
  final String shortAdvice;

  const ReadinessLevel(this.label, this.shortAdvice);
}

enum AcwrZone {
  underload('Недовантаження', '< 0.8'),
  sweetSpot('Безпечна зона прогресу', '0.8 – 1.3'),
  caution('Підвищений темп', '1.3 – 1.5'),
  highRisk('Ризик перевантаження', '> 1.5'),
  insufficientData('Недостатньо даних', '—');

  final String label;
  final String rangeLabel;

  const AcwrZone(this.label, this.rangeLabel);
}

enum ReadinessFactorStatus {
  good,
  neutral,
  warning,
}

class ReadinessFactor extends Equatable {
  final String title;
  final String valueText;
  final String detailText;
  final ReadinessFactorStatus status;

  const ReadinessFactor({
    required this.title,
    required this.valueText,
    required this.detailText,
    required this.status,
  });

  @override
  List<Object?> get props => [title, valueText, detailText, status];
}

class ReadinessSummary extends Equatable {
  final int? score;
  final ReadinessLevel? level;
  final int? latestSleepScore;
  final Duration? latestSleepDuration;
  final int sleepDebtMinutes;
  final int? latestNightHr;
  final double? baselineNightHr;
  final double? nightHrDelta;
  final double recentLoad48h;
  final int yesterdaySteps;
  final List<String> yesterdayWorkouts;
  final String recommendationTitle;
  final String recommendationBody;
  final List<ReadinessFactor> factors;

  const ReadinessSummary({
    required this.score,
    required this.level,
    this.latestSleepScore,
    this.latestSleepDuration,
    required this.sleepDebtMinutes,
    this.latestNightHr,
    this.baselineNightHr,
    this.nightHrDelta,
    required this.recentLoad48h,
    required this.yesterdaySteps,
    required this.yesterdayWorkouts,
    required this.recommendationTitle,
    required this.recommendationBody,
    required this.factors,
  });

  bool get hasData => score != null && level != null;

  @override
  List<Object?> get props => [
        score,
        level,
        latestSleepScore,
        latestSleepDuration,
        sleepDebtMinutes,
        latestNightHr,
        baselineNightHr,
        nightHrDelta,
        recentLoad48h,
        yesterdaySteps,
        yesterdayWorkouts,
        recommendationTitle,
        recommendationBody,
        factors,
      ];
}

class DailyAcwrPoint extends Equatable {
  final DateTime date;
  final double dayLoad;
  final double acuteLoad7d;
  final double chronicLoad28d;
  final double? acwr;
  final int workoutsCount;
  final List<String> workoutTitles;

  const DailyAcwrPoint({
    required this.date,
    required this.dayLoad,
    required this.acuteLoad7d,
    required this.chronicLoad28d,
    required this.acwr,
    required this.workoutsCount,
    required this.workoutTitles,
  });

  @override
  List<Object?> get props => [
        date,
        dayLoad,
        acuteLoad7d,
        chronicLoad28d,
        acwr,
        workoutsCount,
        workoutTitles,
      ];
}

class ReadinessAcwrAnalytics extends Equatable {
  final ReadinessSummary readiness;
  final double currentAcute7d;
  final double currentChronic28d;
  final double? currentAcwr;
  final AcwrZone acwrZone;
  final List<DailyAcwrPoint> timeline28d;
  final int workoutsLast7Days;
  final int workoutsLast28Days;
  final List<ExerciseInsight> insights;

  const ReadinessAcwrAnalytics({
    required this.readiness,
    required this.currentAcute7d,
    required this.currentChronic28d,
    required this.currentAcwr,
    required this.acwrZone,
    required this.timeline28d,
    required this.workoutsLast7Days,
    required this.workoutsLast28Days,
    required this.insights,
  });

  @override
  List<Object?> get props => [
        readiness,
        currentAcute7d,
        currentChronic28d,
        currentAcwr,
        acwrZone,
        timeline28d,
        workoutsLast7Days,
        workoutsLast28Days,
        insights,
      ];
}
