import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sleep_session.dart';
import '../../domain/entities/sleep_stage_segment.dart';

class SleepStagesChart extends StatelessWidget {
  final SleepSession session;

  const SleepStagesChart({
    super.key,
    required this.session,
  });

  static const Color deepColor = Color(0xFF7C3AED);
  static const Color remColor = Color(0xFF10B981);
  static const Color lightColor = Color(0xFF6366F1);
  static const Color awakeColor = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final bars = _buildBars();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Стадії сну',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                session.hasStageData
                    ? '${DateFormatter.formatTime(session.startTime)} – ${DateFormatter.formatTime(session.endTime)}'
                    : 'Без деталізації фаз',
                style: TextStyle(color: c.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: bars.isEmpty
                ? Center(
                    child: Text(
                      'Немає сегментів стадій за цю ніч',
                      style: TextStyle(color: c.textMuted, fontSize: 12),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (int i = 0; i < bars.length; i++) ...[
                        if (i > 0) const SizedBox(width: 5),
                        Expanded(
                          child: Container(
                            height: 115 * bars[i].heightFactor,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  bars[i].color,
                                  bars[i].color.withAlpha(190),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StageLegendItem(
                  dotColor: deepColor,
                  label: 'ГЛИБОКИЙ',
                  value: DateFormatter.formatDuration(session.deepSleep),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StageLegendItem(
                  dotColor: lightColor,
                  label: 'ЛЕГКИЙ',
                  value: DateFormatter.formatDuration(session.lightSleep),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StageLegendItem(
                  dotColor: remColor,
                  label: 'ШВИДКИЙ (REM)',
                  value: DateFormatter.formatDuration(session.remSleep),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StageLegendItem(
                  dotColor: awakeColor,
                  label: 'ПРОБУДЖЕННЯ',
                  value: DateFormatter.formatDuration(session.awakeSleep),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<_ChartBarData> _buildBars() {
    // 1. Якщо є хронологічні сегменти з годинника — групуємо ніч на 12 рівних інтервалів
    if (session.stages.isNotEmpty && session.totalDuration.inMinutes >= 20) {
      const int bucketCount = 12;
      final totalMs = session.totalDuration.inMilliseconds;
      final List<_ChartBarData> result = [];

      for (int i = 0; i < bucketCount; i++) {
        final bStart = session.startTime.add(Duration(milliseconds: (totalMs * i ~/ bucketCount)));
        final bEnd = session.startTime.add(Duration(milliseconds: (totalMs * (i + 1) ~/ bucketCount)));

        final Map<SleepStageType, int> durations = {
          SleepStageType.deep: 0,
          SleepStageType.rem: 0,
          SleepStageType.light: 0,
          SleepStageType.awake: 0,
        };

        for (var seg in session.stages) {
          final oStart = seg.startTime.isAfter(bStart) ? seg.startTime : bStart;
          final oEnd = seg.endTime.isBefore(bEnd) ? seg.endTime : bEnd;
          final ms = oEnd.difference(oStart).inMilliseconds;
          if (ms > 0) {
            durations[seg.type] = (durations[seg.type] ?? 0) + ms;
          }
        }

        SleepStageType dominant = SleepStageType.light;
        int maxMs = -1;
        durations.forEach((type, ms) {
          if (ms > maxMs) {
            maxMs = ms;
            dominant = type;
          }
        });

        // Додатково варіюємо висоту для візуальної виразності циклів сну
        final double baseFactor = switch (dominant) {
          SleepStageType.deep => 0.92,
          SleepStageType.rem => 0.78,
          SleepStageType.light => 0.56,
          SleepStageType.awake => 0.28,
        };
        final color = switch (dominant) {
          SleepStageType.deep => deepColor,
          SleepStageType.rem => remColor,
          SleepStageType.light => lightColor,
          SleepStageType.awake => awakeColor,
        };
        result.add(_ChartBarData(heightFactor: baseFactor, color: color));
      }
      return result;
    }

    // 2. Fallback: якщо годинник повернув лише підсумки фаз без точних сегментів
    if (session.hasStageData) {
      final totalMin = session.totalDuration.inMinutes.clamp(1, 1440);
      final deepRatio = (session.deepSleep.inMinutes / totalMin).clamp(0.15, 1.0);
      final remRatio = (session.remSleep.inMinutes / totalMin).clamp(0.15, 1.0);
      final lightRatio = (session.lightSleep.inMinutes / totalMin).clamp(0.25, 1.0);
      final awakeRatio = session.awakeSleep > Duration.zero
          ? (session.awakeSleep.inMinutes / totalMin).clamp(0.15, 0.5)
          : 0.12;

      return [
        _ChartBarData(heightFactor: (lightRatio * 0.85).clamp(0.35, 0.9), color: lightColor),
        _ChartBarData(heightFactor: (deepRatio * 2.8).clamp(0.45, 0.95), color: deepColor),
        _ChartBarData(heightFactor: (remRatio * 2.4).clamp(0.4, 0.9), color: remColor),
        _ChartBarData(heightFactor: (lightRatio * 0.95).clamp(0.4, 0.9), color: lightColor),
        _ChartBarData(heightFactor: (deepRatio * 2.5).clamp(0.4, 0.9), color: deepColor),
        _ChartBarData(heightFactor: (remRatio * 2.8).clamp(0.45, 0.95), color: remColor),
        _ChartBarData(heightFactor: awakeRatio.clamp(0.2, 0.45), color: awakeColor),
      ];
    }

    return const [];
  }
}

class _ChartBarData {
  final double heightFactor;
  final Color color;

  const _ChartBarData({
    required this.heightFactor,
    required this.color,
  });
}

class _StageLegendItem extends StatelessWidget {
  final Color dotColor;
  final String label;
  final String value;

  const _StageLegendItem({
    required this.dotColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: c.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
