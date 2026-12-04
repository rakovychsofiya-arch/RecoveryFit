import 'sleep_stage_segment.dart';

class SleepSession {
  final DateTime startTime;
  final DateTime endTime;
  final Duration totalDuration;
  final Duration deepSleep;
  final Duration remSleep;
  final Duration lightSleep;
  final Duration awakeSleep;
  final List<SleepStageSegment> stages;
  final int? avgHeartRate;
  final int? minHeartRate;

  const SleepSession({
    required this.startTime,
    required this.endTime,
    required this.totalDuration,
    required this.deepSleep,
    required this.remSleep,
    this.lightSleep = Duration.zero,
    this.awakeSleep = Duration.zero,
    this.stages = const [],
    this.avgHeartRate,
    this.minHeartRate,
  });

  bool get hasStageData => deepSleep > Duration.zero || remSleep > Duration.zero;

  Duration get asleepDuration {
    final asleep = totalDuration - awakeSleep;
    return asleep > Duration.zero ? asleep : totalDuration;
  }

  double get efficiencyPercent {
    if (totalDuration.inMinutes <= 0) return 0;
    if (awakeSleep == Duration.zero) {
      // Якщо годинник не зафіксував пробуджень, припускаємо високу базову ефективність (95%), якщо є фази
      return hasStageData ? 95.0 : 90.0;
    }
    return ((asleepDuration.inMinutes / totalDuration.inMinutes) * 100.0).clamp(0.0, 100.0);
  }

  SleepSession copyWith({
    DateTime? startTime,
    DateTime? endTime,
    Duration? totalDuration,
    Duration? deepSleep,
    Duration? remSleep,
    Duration? lightSleep,
    Duration? awakeSleep,
    List<SleepStageSegment>? stages,
    int? avgHeartRate,
    int? minHeartRate,
  }) {
    return SleepSession(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalDuration: totalDuration ?? this.totalDuration,
      deepSleep: deepSleep ?? this.deepSleep,
      remSleep: remSleep ?? this.remSleep,
      lightSleep: lightSleep ?? this.lightSleep,
      awakeSleep: awakeSleep ?? this.awakeSleep,
      stages: stages ?? this.stages,
      avgHeartRate: avgHeartRate ?? this.avgHeartRate,
      minHeartRate: minHeartRate ?? this.minHeartRate,
    );
  }
}
