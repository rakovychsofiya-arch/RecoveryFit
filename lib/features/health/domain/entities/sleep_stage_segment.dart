enum SleepStageType {
  deep,
  rem,
  light,
  awake,
}

class SleepStageSegment {
  final DateTime startTime;
  final DateTime endTime;
  final SleepStageType type;

  const SleepStageSegment({
    required this.startTime,
    required this.endTime,
    required this.type,
  });

  Duration get duration => endTime.difference(startTime);
}
