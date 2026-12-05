import '../../../health/domain/entities/sleep_session.dart';

enum AnalyticsPeriod {
  week(7, '7 днів'),
  twoWeeks(14, '14 днів'),
  month(30, '30 днів');

  final int days;
  final String label;

  const AnalyticsPeriod(this.days, this.label);
}

enum SleepInsightSeverity {
  good,
  warning,
  alert,
}

class SleepInsight {
  final String title;
  final String description;
  final SleepInsightSeverity severity;

  const SleepInsight({
    required this.title,
    required this.description,
    required this.severity,
  });
}

class SleepScoreBreakdown {
  final int totalScore;
  final String ratingLabel;
  final int durationScore;
  final int maxDurationScore;
  final int stagesScore;
  final int maxStagesScore;
  final int efficiencyScore;
  final int maxEfficiencyScore;
  final int regularityScore;
  final int maxRegularityScore;
  final int heartRateAdjustment;
  final bool hasStageData;
  final double deepPercent;
  final double remPercent;
  final double lightPercent;
  final List<String> positiveFactors;
  final List<String> improvementTips;
  final String explanationText;

  const SleepScoreBreakdown({
    required this.totalScore,
    required this.ratingLabel,
    required this.durationScore,
    required this.maxDurationScore,
    required this.stagesScore,
    required this.maxStagesScore,
    required this.efficiencyScore,
    required this.maxEfficiencyScore,
    required this.regularityScore,
    required this.maxRegularityScore,
    required this.heartRateAdjustment,
    required this.hasStageData,
    required this.deepPercent,
    required this.remPercent,
    required this.lightPercent,
    required this.positiveFactors,
    required this.improvementTips,
    required this.explanationText,
  });
}

class NightSleepAnalysis {
  final DateTime day;
  final SleepSession session;
  final SleepScoreBreakdown breakdown;
  final double efficiencyPercent;
  final double? baselineNightHr;

  const NightSleepAnalysis({
    required this.day,
    required this.session,
    required this.breakdown,
    required this.efficiencyPercent,
    this.baselineNightHr,
  });
}

class DailySleepChartPoint {
  final DateTime day;
  final NightSleepAnalysis? analysis;

  const DailySleepChartPoint({
    required this.day,
    this.analysis,
  });

  double get durationHours =>
      analysis != null ? analysis!.session.asleepDuration.inMinutes / 60.0 : 0.0;

  int get score => analysis?.breakdown.totalScore ?? 0;
}

class SleepPeriodAnalytics {
  final AnalyticsPeriod period;
  final List<DailySleepChartPoint> dailyPoints;
  final List<NightSleepAnalysis> nights;
  final int averageScore;
  final Duration averageDuration;
  final double? averageEfficiency;
  final int? averageBedtimeMinutesFromMidnight;
  final double? sleepRegularityIndex;
  final double? baselineNightHr;
  final double? periodAvgNightHr;
  final double? avgDeepPercent;
  final double? avgRemPercent;
  final int? socialJetlagMinutes;
  final int? weekendBedtimeShiftMinutes;
  final List<SleepInsight> insights;
  final String summaryExplanation;
  final String methodologyDescription;

  const SleepPeriodAnalytics({
    required this.period,
    required this.dailyPoints,
    required this.nights,
    required this.averageScore,
    required this.averageDuration,
    this.averageEfficiency,
    this.averageBedtimeMinutesFromMidnight,
    this.sleepRegularityIndex,
    this.baselineNightHr,
    this.periodAvgNightHr,
    this.avgDeepPercent,
    this.avgRemPercent,
    this.socialJetlagMinutes,
    this.weekendBedtimeShiftMinutes,
    required this.insights,
    required this.summaryExplanation,
    required this.methodologyDescription,
  });

  bool get hasData => nights.isNotEmpty;
}
