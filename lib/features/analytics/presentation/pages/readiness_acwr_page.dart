import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/entities/readiness_acwr.dart';
import '../../domain/services/readiness_acwr_calculator.dart';
import '../cubit/readiness_acwr_cubit.dart';
import '../cubit/readiness_acwr_state.dart';

class ReadinessAcwrPage extends StatefulWidget {
  const ReadinessAcwrPage({super.key});

  @override
  State<ReadinessAcwrPage> createState() => _ReadinessAcwrPageState();
}

class _ReadinessAcwrPageState extends State<ReadinessAcwrPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReadinessAcwrCubit>().load(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Готовність і навантаження (ACWR)'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити дані',
            onPressed: () => context.read<ReadinessAcwrCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<ReadinessAcwrCubit, ReadinessAcwrState>(
        builder: (context, state) {
          if (state is ReadinessAcwrInitial || state is ReadinessAcwrLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Оцінюємо готовність та баланс навантажень...'),
                ],
              ),
            );
          }

          if (state is ReadinessAcwrError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 56, color: c.coralAlert),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.coralAlert),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.read<ReadinessAcwrCubit>().refresh(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is ReadinessAcwrLoaded) {
            final cubit = context.read<ReadinessAcwrCubit>();
            final analytics = state.analytics;

            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ReadinessScoreCard(readiness: analytics.readiness),
                  const SizedBox(height: 16),
                  _AcwrSectionCard(
                    analytics: analytics,
                    chartMode: state.chartMode,
                    selectedIndex: state.selectedTimelineIndex,
                    selectedPoint: state.selectedPoint,
                    onChangeMode: cubit.changeChartMode,
                    onSelectDay: cubit.selectTimelineIndex,
                  ),
                  if (analytics.insights.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _RehabInsightsCard(insights: analytics.insights),
                  ],
                  const SizedBox(height: 16),
                  _MethodologyCard(colors: c),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ReadinessScoreCard extends StatelessWidget {
  final ReadinessSummary readiness;

  const _ReadinessScoreCard({required this.readiness});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final score = readiness.score;
    final level = readiness.level;

    final Color accentColor = switch (level) {
      ReadinessLevel.high => c.mintAccent,
      ReadinessLevel.moderate => c.amberAccent,
      ReadinessLevel.low => c.coralAlert,
      null => c.primaryAccent,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.battery_charging_full_rounded, color: accentColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Готовність до навантаження сьогодні',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (level != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accentColor.withAlpha(90)),
                  ),
                  child: Text(
                    level.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!readiness.hasData) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.nestedBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: Text(
                readiness.recommendationBody,
                style: TextStyle(fontSize: 13, height: 1.4, color: c.textSecondary),
              ),
            ),
          ] else ...[
            Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: (score! / 100.0).clamp(0.0, 1.0),
                          strokeWidth: 8,
                          backgroundColor: c.border.withAlpha(110),
                          color: accentColor,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$score%',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            'ресурс',
                            style: TextStyle(fontSize: 10, color: c.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        readiness.recommendationTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        readiness.recommendationBody,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (readiness.factors.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...readiness.factors.map((f) => _FactorTile(factor: f)),
            ],
          ],
        ],
      ),
    );
  }
}

class _FactorTile extends StatelessWidget {
  final ReadinessFactor factor;

  const _FactorTile({required this.factor});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final (Color color, IconData icon) = switch (factor.status) {
      ReadinessFactorStatus.good => (c.mintAccent, Icons.check_circle_outline),
      ReadinessFactorStatus.neutral => (c.amberAccent, Icons.info_outline),
      ReadinessFactorStatus.warning => (c.coralAlert, Icons.warning_amber_rounded),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      factor.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      factor.valueText,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  factor.detailText,
                  style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AcwrSectionCard extends StatelessWidget {
  final ReadinessAcwrAnalytics analytics;
  final AcwrChartViewMode chartMode;
  final int? selectedIndex;
  final DailyAcwrPoint? selectedPoint;
  final ValueChanged<AcwrChartViewMode> onChangeMode;
  final ValueChanged<int?> onSelectDay;

  const _AcwrSectionCard({
    required this.analytics,
    required this.chartMode,
    required this.selectedIndex,
    required this.selectedPoint,
    required this.onChangeMode,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final zone = analytics.acwrZone;
    final zoneColor = _colorForAcwrZone(zone, c);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, color: zoneColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Динаміка навантаження (ACWR 7/28 дн.)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: zoneColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: zoneColor.withAlpha(90)),
                ),
                child: Text(
                  analytics.currentAcwr != null
                      ? '${analytics.currentAcwr!.toStringAsFixed(2)} • ${zone.label}'
                      : zone.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: zoneColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniMetricBox(
                  label: 'Гостре (7 дн.)',
                  value: '${analytics.currentAcute7d.round()} AU/д',
                  subLabel: '${analytics.workoutsLast7Days} трен.',
                  accent: c.primaryAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMetricBox(
                  label: 'Хронічне (28 дн.)',
                  value: '${analytics.currentChronic28d.round()} AU/д',
                  subLabel: '${analytics.workoutsLast28Days} трен.',
                  accent: c.mintAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMetricBox(
                  label: 'Індекс ACWR',
                  value: analytics.currentAcwr?.toStringAsFixed(2) ?? '—',
                  subLabel: 'Оптимум 0.8–1.3',
                  accent: zoneColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: AcwrChartViewMode.values.map((m) {
              final selected = m == chartMode;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == AcwrChartViewMode.ratio ? 8 : 0),
                  child: ChoiceChip(
                    label: Center(
                      child: Text(
                        m.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : c.textPrimary,
                        ),
                      ),
                    ),
                    selected: selected,
                    selectedColor: c.primaryAccent,
                    backgroundColor: c.nestedBg,
                    side: BorderSide(color: selected ? c.primaryAccent : c.border),
                    onSelected: (_) => onChangeMode(m),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 220,
            child: _AcwrChart(
              timeline: analytics.timeline28d,
              mode: chartMode,
              selectedIndex: selectedIndex,
              onSelectIndex: onSelectDay,
            ),
          ),
          const SizedBox(height: 10),
          if (chartMode == AcwrChartViewMode.ratio)
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _LegendDot(color: c.primaryAccent, text: '< 0.8 Низький темп'),
                _LegendDot(color: c.mintAccent, text: '0.8–1.3 Оптимальний коридор'),
                _LegendDot(color: c.amberAccent, text: '1.3–1.5 Обережно'),
                _LegendDot(color: c.coralAlert, text: '> 1.5 Високий темп навантаження'),
              ],
            )
          else
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _LegendDot(color: c.primaryAccent, text: 'Гостре навантаження (7 дн.)'),
                _LegendDot(color: c.mintAccent, text: 'Хронічна база (28 дн.)'),
              ],
            ),
          if (selectedPoint != null) ...[
            const SizedBox(height: 12),
            _SelectedDaySummary(point: selectedPoint!),
          ],
        ],
      ),
    );
  }
}

class _AcwrChart extends StatelessWidget {
  final List<DailyAcwrPoint> timeline;
  final AcwrChartViewMode mode;
  final int? selectedIndex;
  final ValueChanged<int?> onSelectIndex;

  const _AcwrChart({
    required this.timeline,
    required this.mode,
    required this.selectedIndex,
    required this.onSelectIndex,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    if (timeline.isEmpty) {
      return Center(
        child: Text('Немає даних за останні 28 днів', style: TextStyle(color: c.textMuted)),
      );
    }

    if (mode == AcwrChartViewMode.ratio) {
      final validSpots = <FlSpot>[];
      double maxAcwr = 1.7;
      for (int i = 0; i < timeline.length; i++) {
        final v = timeline[i].acwr;
        if (v != null) {
          validSpots.add(FlSpot(i.toDouble(), v));
          if (v + 0.25 > maxAcwr) maxAcwr = v + 0.25;
        }
      }

      if (validSpots.isEmpty) {
        return Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.nestedBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Text(
            'Для побудови кривої ACWR потрібно щонайменше 3 тренування за останні 28 днів.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
        );
      }

      return LineChart(
        LineChartData(
          minX: 0,
          maxX: (timeline.length - 1).toDouble(),
          minY: 0,
          maxY: math.min(2.6, maxAcwr),
          rangeAnnotations: RangeAnnotations(
            horizontalRangeAnnotations: [
              HorizontalRangeAnnotation(
                y1: 0.8,
                y2: 1.3,
                color: c.mintAccent.withAlpha(c.isDark ? 36 : 28),
              ),
            ],
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: 1.5,
                color: c.coralAlert.withAlpha(180),
                strokeWidth: 1.5,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: c.coralAlert,
                  ),
                  labelResolver: (_) => 'Межа ризику 1.5',
                ),
              ),
            ],
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 0.4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: c.border.withAlpha(120),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _buildTitles(c, intervalY: 0.5),
          lineTouchData: LineTouchData(
            touchCallback: (event, response) {
              if (event is FlTapUpEvent && response?.lineBarSpots != null && response!.lineBarSpots!.isNotEmpty) {
                onSelectIndex(response.lineBarSpots!.first.x.round());
              }
            },
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => c.elevatedBg,
              getTooltipItems: (spots) => spots.map((s) {
                final idx = s.x.round().clamp(0, timeline.length - 1);
                final pt = timeline[idx];
                return LineTooltipItem(
                  '${DateFormatter.formatDate(pt.date).substring(0, 5)}\nACWR: ${s.y.toStringAsFixed(2)}',
                  TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: validSpots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: c.primaryAccent,
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, _, _) {
                  final idx = spot.x.round();
                  final isSel = idx == selectedIndex;
                  final zone = ReadinessAcwrCalculator.classifyAcwrZone(spot.y);
                  final dotColor = _colorForAcwrZone(zone, c);
                  return FlDotCirclePainter(
                    radius: isSel ? 5.5 : 3.2,
                    color: dotColor,
                    strokeWidth: isSel ? 2.5 : 1.0,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: c.primaryAccent.withAlpha(24),
              ),
            ),
          ],
        ),
      );
    }

    // Dual chart: Acute (7d) vs Chronic (28d)
    final acuteSpots = <FlSpot>[];
    final chronicSpots = <FlSpot>[];
    double maxLoad = 60.0;
    for (int i = 0; i < timeline.length; i++) {
      final p = timeline[i];
      acuteSpots.add(FlSpot(i.toDouble(), p.acuteLoad7d));
      chronicSpots.add(FlSpot(i.toDouble(), p.chronicLoad28d));
      maxLoad = math.max(maxLoad, math.max(p.acuteLoad7d, p.chronicLoad28d));
    }

    final double maxY = (maxLoad * 1.2).ceilToDouble();
    final double intervalY = math.max(20.0, (maxY / 4).roundToDouble());

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (timeline.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: intervalY,
          getDrawingHorizontalLine: (_) => FlLine(
            color: c.border.withAlpha(120),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: _buildTitles(c, intervalY: intervalY, showDecimals: false),
        lineTouchData: LineTouchData(
          touchCallback: (event, response) {
            if (event is FlTapUpEvent && response?.lineBarSpots != null && response!.lineBarSpots!.isNotEmpty) {
              onSelectIndex(response.lineBarSpots!.first.x.round());
            }
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.elevatedBg,
            getTooltipItems: (spots) => spots.map((s) {
              final label = s.barIndex == 0 ? 'Гостре 7д' : 'База 28д';
              return LineTooltipItem(
                '$label: ${s.y.round()} AU/д',
                TextStyle(
                  color: s.barIndex == 0 ? c.primaryAccent : c.mintAccent,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: acuteSpots,
            isCurved: true,
            curveSmoothness: 0.25,
            color: c.primaryAccent,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: c.primaryAccent.withAlpha(24),
            ),
          ),
          LineChartBarData(
            spots: chronicSpots,
            isCurved: true,
            curveSmoothness: 0.25,
            color: c.mintAccent,
            barWidth: 2.5,
            dashArray: [6, 3],
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  FlTitlesData _buildTitles(
    AppColors c, {
    required double intervalY,
    bool showDecimals = true,
  }) {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 38,
          interval: intervalY,
          getTitlesWidget: (val, _) => Text(
            showDecimals ? val.toStringAsFixed(1) : val.round().toString(),
            style: TextStyle(fontSize: 10, color: c.textMuted),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 6,
          getTitlesWidget: (val, _) {
            final idx = val.round();
            if (idx < 0 || idx >= timeline.length) return const SizedBox.shrink();
            final d = timeline[idx].date;
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}',
                style: TextStyle(fontSize: 10, color: c.textMuted),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedDaySummary extends StatelessWidget {
  final DailyAcwrPoint point;

  const _SelectedDaySummary({required this.point});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final zone = ReadinessAcwrCalculator.classifyAcwrZone(point.acwr);
    final zoneColor = _colorForAcwrZone(zone, c);

    return Container(
      width: double.infinity,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormatter.formatDate(point.date),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              Text(
                point.acwr != null
                    ? 'ACWR: ${point.acwr!.toStringAsFixed(2)} (${zone.label})'
                    : 'ACWR: формується база',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: zoneColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Навантаження дня: ${point.dayLoad.round()} AU • Гостре (7 дн.): ${point.acuteLoad7d.round()} AU/д • Хронічне (28 дн.): ${point.chronicLoad28d.round()} AU/д',
            style: TextStyle(fontSize: 11.5, color: c.textSecondary),
          ),
          if (point.workoutTitles.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Тренування: ${point.workoutTitles.join(', ')}',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.primaryAccent),
            ),
          ],
        ],
      ),
    );
  }
}

class _RehabInsightsCard extends StatelessWidget {
  final List<ExerciseInsight> insights;

  const _RehabInsightsCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Інформаційні рекомендації щодо відновлення',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...insights.map((ins) {
            final (Color color, IconData icon) = switch (ins.severity) {
              ExerciseInsightSeverity.good => (c.mintAccent, Icons.verified_outlined),
              ExerciseInsightSeverity.info => (c.primaryAccent, Icons.lightbulb_outline),
              ExerciseInsightSeverity.warning => (c.coralAlert, Icons.warning_amber_rounded),
            };
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(c.isDark ? 24 : 18),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withAlpha(80)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ins.title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ins.description,
                          style: TextStyle(fontSize: 12.5, height: 1.4, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MethodologyCard extends StatelessWidget {
  final AppColors colors;

  const _MethodologyCard({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, size: 18, color: colors.primaryAccent),
              const SizedBox(width: 8),
              Text(
                'Методологія та наукове підґрунтя',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ReadinessAcwrCalculator.methodologyText,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final String subLabel;
  final Color accent;

  const _MiniMetricBox({
    required this.label,
    required this.value,
    required this.subLabel,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10.5, color: c.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: accent),
          ),
          const SizedBox(height: 2),
          Text(subLabel, style: TextStyle(fontSize: 10, color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 11, color: c.textSecondary)),
      ],
    );
  }
}

Color _colorForAcwrZone(AcwrZone zone, AppColors c) {
  return switch (zone) {
    AcwrZone.sweetSpot => c.mintAccent,
    AcwrZone.underload => c.primaryAccent,
    AcwrZone.caution => c.amberAccent,
    AcwrZone.highRisk => c.coralAlert,
    AcwrZone.insufficientData => c.textMuted,
  };
}
