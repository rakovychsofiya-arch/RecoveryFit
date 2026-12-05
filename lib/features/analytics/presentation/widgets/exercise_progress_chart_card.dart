import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/exercise_progress.dart';

class ExerciseProgressChartCard extends StatelessWidget {
  final ExerciseProgressAnalytics analytics;
  final ExerciseProgressMetric selectedMetric;
  final int? selectedPointIndex;
  final ValueChanged<ExerciseProgressPeriod> onPeriodChanged;
  final ValueChanged<ExerciseProgressMetric> onMetricChanged;
  final ValueChanged<int> onPointSelected;

  const ExerciseProgressChartCard({
    super.key,
    required this.analytics,
    required this.selectedMetric,
    required this.selectedPointIndex,
    required this.onPeriodChanged,
    required this.onMetricChanged,
    required this.onPointSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final points = analytics.points;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
        boxShadow: c.isDark
            ? null
            : [
                BoxShadow(
                  color: c.primaryAccent.withAlpha(14),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Перемикач періоду: 30 днів / 90 днів / Весь час
          Row(
            children: [
              for (final period in ExerciseProgressPeriod.values) ...[
                if (period != ExerciseProgressPeriod.values.first) const SizedBox(width: 8),
                Expanded(
                  child: _ChoicePill(
                    label: period.label,
                    selected: analytics.period == period,
                    colors: c,
                    onTap: () => onPeriodChanged(period),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Перемикач метрики (адаптується під вагу або власну вагу)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: analytics.availableMetrics.map((metric) {
              final isSelected = selectedMetric == metric;
              return _MetricChipButton(
                label: metric.labelForMode(analytics.isBodyweightMode),
                selected: isSelected,
                colors: c,
                onTap: () => onMetricChanged(metric),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          if (points.isEmpty)
            Container(
              height: 180,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.nestedBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Немає робочих підходів за обраний період (${analytics.period.label}).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 210,
              child: _buildLineChart(points, c),
            ),
            const SizedBox(height: 14),
            if (selectedPointIndex != null &&
                selectedPointIndex! >= 0 &&
                selectedPointIndex! < points.length)
              _SelectedWorkoutDetail(
                point: points[selectedPointIndex!],
                isBodyweightMode: analytics.isBodyweightMode,
                colors: c,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildLineChart(List<ExerciseSessionPoint> points, AppColors c) {
    final values = points.map((p) => p.valueForMetric(selectedMetric)).toList();
    final double rawMin = values.reduce(math.min);
    final double rawMax = values.reduce(math.max);
    final double spread = math.max(1.0, rawMax - rawMin);
    final double minY = math.max(0.0, rawMin - spread * 0.25);
    final double maxY = rawMax + spread * 0.25;
    final double yInterval = math.max(1.0, (maxY - minY) / 4);

    final spots = List<FlSpot>.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), values[i]),
    );

    final Color lineColor = selectedMetric == ExerciseProgressMetric.maxReps ||
            selectedMetric == ExerciseProgressMetric.totalReps
        ? c.mintAccent
        : c.primaryAccent;

    final double minX = points.length == 1 ? -0.5 : 0;
    final double maxX = points.length == 1 ? 0.5 : (points.length - 1).toDouble();

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.none(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: c.border,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                if (value < minY || value > maxY) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    _formatYValue(value),
                    style: TextStyle(color: c.textMuted, fontSize: 10),
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if ((value - idx).abs() > 0.05 || idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                if (!_shouldShowBottomLabel(idx, points.length)) {
                  return const SizedBox.shrink();
                }
                final d = points[idx].date;
                final label =
                    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: idx == selectedPointIndex ? c.textPrimary : c.textMuted,
                      fontSize: 10,
                      fontWeight:
                          idx == selectedPointIndex ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            if (response?.lineBarSpots != null && response!.lineBarSpots!.isNotEmpty) {
              final idx = response.lineBarSpots!.first.spotIndex;
              if (event is FlTapUpEvent || event is FlPanUpdateEvent) {
                onPointSelected(idx);
              }
            }
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.elevatedBg,
            tooltipBorder: BorderSide(color: lineColor.withAlpha(140)),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.spotIndex;
                final pt = points[idx];
                final val = pt.valueForMetric(selectedMetric);
                return LineTooltipItem(
                  '${_formatMetricValue(val)} ${selectedMetric.unit}\n${DateFormatter.formatDate(pt.date)}',
                  TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: points.length >= 3,
            curveSmoothness: 0.25,
            color: lineColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                final isSelected = index == selectedPointIndex;
                final isPr = points[index].isPersonalRecord;
                return FlDotCirclePainter(
                  radius: isSelected ? 6 : (isPr ? 5 : 4),
                  color: isPr ? c.amberAccent : lineColor,
                  strokeWidth: isSelected ? 2.5 : 1.5,
                  strokeColor: c.cardBg,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withAlpha(c.isDark ? 70 : 50),
                  lineColor.withAlpha(0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _shouldShowBottomLabel(int index, int total) {
    if (total <= 5) return true;
    if (index == 0 || index == total - 1) return true;
    final step = (total / 4).ceil();
    return index % step == 0 && (total - 1 - index) >= 1;
  }

  String _formatYValue(double val) {
    if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(1)}т';
    }
    return val.round().toString();
  }

  String _formatMetricValue(double val) {
    if (val == val.roundToDouble()) return val.round().toString();
    return val.toStringAsFixed(1);
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.primaryAccent : c.elevatedBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.primaryAccent : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MetricChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final AppColors colors;
  final VoidCallback onTap;

  const _MetricChipButton({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.primaryAccent.withAlpha(c.isDark ? 45 : 24) : c.nestedBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? c.primaryAccent : c.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? c.primarySoft : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SelectedWorkoutDetail extends StatelessWidget {
  final ExerciseSessionPoint point;
  final bool isBodyweightMode;
  final AppColors colors;

  const _SelectedWorkoutDetail({
    required this.point,
    required this.isBodyweightMode,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${DateFormatter.formatDate(point.date)} • ${point.workoutTitle}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (point.isPersonalRecord)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.amberAccent.withAlpha(c.isDark ? 40 : 28),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.amberAccent.withAlpha(120)),
                  ),
                  child: Text(
                    'PR',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: c.amberAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isBodyweightMode
                ? 'Найкращий підхід: ${point.maxReps} повт. • Усього за тренування: ${point.totalReps} повт.'
                : 'Найкращий підхід: ${point.bestSet.weight.toStringAsFixed(1).replaceAll('.0', '')} кг × ${point.bestSet.reps} • Можливий макс. на 1 раз (1ПМ): ${point.estimated1Rm.toStringAsFixed(1)} кг',
            style: TextStyle(fontSize: 12, color: c.primarySoft, fontWeight: FontWeight.w600),
          ),
          if (point.sleepScore != null) ...[
            const SizedBox(height: 4),
            Text(
              'Сон напередодні: ${point.sleepScore}/100'
              '${point.sleepDuration != null ? ' (${DateFormatter.formatDuration(point.sleepDuration!)})' : ''}',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: point.workingSets.map((s) {
              final wStr = s.weight.toStringAsFixed(1).replaceAll('.0', '');
              final label = isBodyweightMode || s.weight <= 0
                  ? '${s.reps} повт.'
                  : '$wStr кг × ${s.reps}';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.elevatedBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
