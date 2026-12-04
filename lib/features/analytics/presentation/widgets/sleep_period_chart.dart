import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sleep_analytics.dart';

enum SleepChartMetricMode { duration, score }

class SleepPeriodChartCard extends StatefulWidget {
  final SleepPeriodAnalytics analytics;
  final int? selectedDayIndex;
  final ValueChanged<int> onSelectDay;

  const SleepPeriodChartCard({
    super.key,
    required this.analytics,
    required this.selectedDayIndex,
    required this.onSelectDay,
  });

  @override
  State<SleepPeriodChartCard> createState() => _SleepPeriodChartCardState();
}

class _SleepPeriodChartCardState extends State<SleepPeriodChartCard> {
  SleepChartMetricMode _mode = SleepChartMetricMode.duration;

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final points = widget.analytics.dailyPoints;
    final selectedNight = (widget.selectedDayIndex != null &&
            widget.selectedDayIndex! >= 0 &&
            widget.selectedDayIndex! < points.length)
        ? points[widget.selectedDayIndex!].analysis
        : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Динаміка по днях',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: c.elevatedBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ModeTab(
                      label: 'Години',
                      selected: _mode == SleepChartMetricMode.duration,
                      onTap: () => setState(() => _mode = SleepChartMetricMode.duration),
                    ),
                    _ModeTab(
                      label: 'Оцінка',
                      selected: _mode == SleepChartMetricMode.score,
                      onTap: () => setState(() => _mode = SleepChartMetricMode.score),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _mode == SleepChartMetricMode.duration
                ? 'Зелена зона — цільова норма 7–8 годин сну'
                : 'Бал відновлення за кожну ніч (0–100)',
            style: TextStyle(color: c.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 18),

          SizedBox(
            height: 165,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const double chartAreaHeight = 135;
                const double maxHours = 10.0;

                return Stack(
                  children: [
                    if (_mode == SleepChartMetricMode.duration) ...[
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 24 + (7.0 / maxHours) * chartAreaHeight,
                        height: (1.0 / maxHours) * chartAreaHeight,
                        child: Container(
                          decoration: BoxDecoration(
                            color: c.mintAccent.withAlpha(28),
                            border: Border(
                              top: BorderSide(color: c.mintAccent.withAlpha(140), width: 1),
                              bottom: BorderSide(color: c.mintAccent.withAlpha(140), width: 1),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 24 + (8.0 / maxHours) * chartAreaHeight + 2,
                        child: Text(
                          'Норма 7–8 год',
                          style: TextStyle(
                            color: c.mintAccent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ] else ...[
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 24 + 0.80 * chartAreaHeight,
                        child: Container(
                          height: 1,
                          color: c.mintAccent.withAlpha(130),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 24 + 0.80 * chartAreaHeight + 2,
                        child: Text(
                          'Ціль 80+',
                          style: TextStyle(
                            color: c.mintAccent,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < points.length; i++)
                          Expanded(
                            child: _DayBarItem(
                              point: points[i],
                              mode: _mode,
                              chartHeight: chartAreaHeight,
                              maxHours: maxHours,
                              isSelected: widget.selectedDayIndex == i,
                              showDateLabel: _shouldShowDateLabel(i, points.length),
                              onTap: () => widget.onSelectDay(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          if (selectedNight != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.elevatedBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.primaryAccent.withAlpha(110)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ніч на ${DateFormatter.formatDate(selectedNight.day)}',
                        style: TextStyle(
                          color: c.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${selectedNight.breakdown.totalScore}/100 • ${selectedNight.breakdown.ratingLabel}',
                        style: TextStyle(
                          color: _scoreColor(selectedNight.breakdown.totalScore, c),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Тривалість: ${DateFormatter.formatDuration(selectedNight.session.asleepDuration)} '
                    '(${DateFormatter.formatTime(selectedNight.session.startTime)}–${DateFormatter.formatTime(selectedNight.session.endTime)})'
                    '${selectedNight.session.avgHeartRate != null ? ' • ❤️ ${selectedNight.session.avgHeartRate} bpm' : ''}',
                    style: TextStyle(color: c.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedNight.breakdown.explanationText,
                    style: TextStyle(color: c.textMuted, fontSize: 11, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _shouldShowDateLabel(int index, int total) {
    if (total <= 7) return true;
    if (total <= 14) return index % 2 == 0 || index == total - 1;
    return index % 5 == 0 || index == total - 1;
  }

  Color _scoreColor(int score, AppColors c) {
    if (score >= 70) return c.mintAccent;
    if (score >= 55) return c.amberAccent;
    return c.coralAlert;
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryDeep : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : c.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _DayBarItem extends StatelessWidget {
  final DailySleepChartPoint point;
  final SleepChartMetricMode mode;
  final double chartHeight;
  final double maxHours;
  final bool isSelected;
  final bool showDateLabel;
  final VoidCallback onTap;

  const _DayBarItem({
    required this.point,
    required this.mode,
    required this.chartHeight,
    required this.maxHours,
    required this.isSelected,
    required this.showDateLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final bool hasValue = point.analysis != null;
    final double normalized = !hasValue
        ? 0.05
        : (mode == SleepChartMetricMode.duration
            ? (point.durationHours / maxHours).clamp(0.08, 1.0)
            : (point.score / 100.0).clamp(0.08, 1.0));

    final Color barColor;
    if (!hasValue) {
      barColor = c.textMuted.withAlpha(45);
    } else if (mode == SleepChartMetricMode.duration) {
      barColor = point.durationHours >= 7.0
          ? c.mintAccent
          : (point.durationHours >= 6.0 ? c.primaryAccent : c.amberAccent);
    } else {
      barColor = point.score >= 80
          ? c.mintAccent
          : (point.score >= 60 ? c.primaryAccent : c.amberAccent);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: hasValue ? onTap : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: chartHeight * normalized,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(8),
              border: isSelected ? Border.all(color: c.textPrimary, width: 1.8) : null,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 18,
            child: showDateLabel
                ? Text(
                    '${point.day.day.toString().padLeft(2, '0')}.${point.day.month.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: isSelected ? c.textPrimary : c.textMuted,
                      fontSize: 9,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
