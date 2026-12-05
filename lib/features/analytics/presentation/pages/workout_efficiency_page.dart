import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/entities/workout_efficiency.dart';
import '../../domain/services/workout_efficiency_calculator.dart';
import '../cubit/workout_efficiency_cubit.dart';
import '../cubit/workout_efficiency_state.dart';

class WorkoutEfficiencyPage extends StatefulWidget {
  const WorkoutEfficiencyPage({super.key});

  @override
  State<WorkoutEfficiencyPage> createState() => _WorkoutEfficiencyPageState();
}

class _WorkoutEfficiencyPageState extends State<WorkoutEfficiencyPage> {
  @override
  void initState() {
    super.initState();
    context.read<WorkoutEfficiencyCubit>().load(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Навантаження і пульс'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити дані',
            onPressed: () => context.read<WorkoutEfficiencyCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<WorkoutEfficiencyCubit, WorkoutEfficiencyState>(
        builder: (context, state) {
          if (state is WorkoutEfficiencyInitial || state is WorkoutEfficiencyLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Аналізуємо тоннаж та реакцію пульсу...'),
                ],
              ),
            );
          }

          if (state is WorkoutEfficiencyError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 56, color: c.coralAlert),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.read<WorkoutEfficiencyCubit>().refresh(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is WorkoutEfficiencyLoaded) {
            final cubit = context.read<WorkoutEfficiencyCubit>();
            final analytics = state.analytics;
            final chartPoints = state.activeChartPoints;

            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. Вибір категорії (Ноги / Верх / Верх + Низ) + Період + Графік
                  Container(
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
                          'Тип тренування (щоб порівнювати коректно)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final cat in WorkoutFocusCategory.values) ...[
                              if (cat != WorkoutFocusCategory.values.first)
                                const SizedBox(width: 8),
                              Expanded(
                                child: _SegmentPill(
                                  label:
                                      '${cat.label} (${analytics.categoryWorkoutCounts[cat] ?? 0})',
                                  selected: analytics.selectedCategory == cat,
                                  colors: c,
                                  onTap: () => cubit.changeCategory(cat),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final p in ExerciseProgressPeriod.values) ...[
                              if (p != ExerciseProgressPeriod.values.first)
                                const SizedBox(width: 8),
                              Expanded(
                                child: _SegmentPill(
                                  label: p.label,
                                  selected: analytics.period == p,
                                  colors: c,
                                  secondaryStyle: true,
                                  onTap: () => cubit.changePeriod(p),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: EfficiencyChartMetric.values.map((m) {
                            final selected = state.selectedMetric == m;
                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => cubit.changeMetric(m),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? c.primaryAccent.withAlpha(c.isDark ? 45 : 24)
                                      : c.nestedBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected ? c.primaryAccent : c.border,
                                  ),
                                ),
                                child: Text(
                                  m.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                                    color: selected ? c.primarySoft : c.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // Якщо немає точок із годинником для EF -> графік НЕ малюємо
                        if (chartPoints.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.nestedBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: c.border),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.watch_off_outlined, size: 36, color: c.textMuted),
                                const SizedBox(height: 10),
                                Text(
                                  state.selectedMetric == EfficiencyChartMetric.efficiencyFactor
                                      ? 'У категорії «${analytics.selectedCategory.label}» поки немає тренувань із даними пульсу та тривалості з годинника, тому графік EF не будується.'
                                      : 'У категорії «${analytics.selectedCategory.label}» поки немає тренувань із вагою (тоннажем).',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          SizedBox(
                            height: 210,
                            child: _EfficiencyLineChart(
                              points: chartPoints,
                              metric: state.selectedMetric,
                              selectedIndex: state.selectedPointIndex,
                              colors: c,
                              onPointSelected: cubit.selectPointIndex,
                            ),
                          ),
                          if (state.selectedPoint != null) ...[
                            const SizedBox(height: 14),
                            _SelectedEfficiencyDetail(
                              point: state.selectedPoint!,
                              colors: c,
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Зведені метрики та висновки
                  Container(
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
                          'Висновки (${analytics.selectedCategory.label})',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Сер. EF',
                                value: analytics.averageEf != null
                                    ? analytics.averageEf!.toStringAsFixed(2)
                                    : '—',
                                valueColor: c.mintAccent,
                                colors: c,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStat(
                                label: 'Щільність',
                                value: analytics.averageDensity != null
                                    ? '${analytics.averageDensity!.toStringAsFixed(0)} кг/хв'
                                    : '—',
                                valueColor: c.primarySoft,
                                colors: c,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MiniStat(
                                label: 'Сер. ЧСС',
                                value: analytics.averageHeartRate != null
                                    ? '${analytics.averageHeartRate!.round()} bpm'
                                    : '—',
                                valueColor: c.pinkAccent,
                                colors: c,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (int i = 0; i < analytics.insights.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _EfficiencyInsightCard(insight: analytics.insights[i], colors: c),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Наукова база (Остранд, Joe Friel, João et al. 2021, Foster 2001)
                  Container(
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
                            Icon(Icons.science_outlined, size: 19, color: c.primarySoft),
                            const SizedBox(width: 8),
                            Text(
                              'Наукова методика (Cardiac Cost та EF)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          WorkoutEfficiencyCalculator.scientificBasisText,
                          style: TextStyle(fontSize: 12, height: 1.45, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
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

class _EfficiencyLineChart extends StatelessWidget {
  final List<WorkoutEfficiencyPoint> points;
  final EfficiencyChartMetric metric;
  final int? selectedIndex;
  final AppColors colors;
  final ValueChanged<int> onPointSelected;

  const _EfficiencyLineChart({
    required this.points,
    required this.metric,
    required this.selectedIndex,
    required this.colors,
    required this.onPointSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final values = points.map((p) {
      return metric == EfficiencyChartMetric.efficiencyFactor
          ? (p.efficiencyFactor ?? 0.0)
          : p.totalTonnage;
    }).toList();

    final double rawMin = values.reduce(math.min);
    final double rawMax = values.reduce(math.max);
    final double defaultSpread = metric == EfficiencyChartMetric.efficiencyFactor ? 0.2 : 100.0;
    final double spread = math.max(defaultSpread, rawMax - rawMin);
    final double minY = math.max(0.0, rawMin - spread * 0.25);
    final double maxY = rawMax + spread * 0.25;
    final double yInterval = math.max(0.05, (maxY - minY) / 4);

    final Color lineColor = metric == EfficiencyChartMetric.efficiencyFactor
        ? c.mintAccent
        : c.primaryAccent;

    final spots = List<FlSpot>.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), values[i]),
    );

    final double minX = points.length == 1 ? -0.5 : 0;
    final double maxX = points.length == 1 ? 0.5 : (points.length - 1).toDouble();

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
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
              getTitlesWidget: (val, meta) {
                if (val < minY || val > maxY) return const SizedBox.shrink();
                final text = metric == EfficiencyChartMetric.efficiencyFactor
                    ? val.toStringAsFixed(2)
                    : (val >= 1000 ? '${(val / 1000).toStringAsFixed(1)}т' : val.round().toString());
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    text,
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
              getTitlesWidget: (val, meta) {
                final idx = val.round();
                if ((val - idx).abs() > 0.05 || idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                if (points.length > 5 &&
                    idx != 0 &&
                    idx != points.length - 1 &&
                    idx % (points.length / 4).ceil() != 0) {
                  return const SizedBox.shrink();
                }
                final d = points[idx].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: idx == selectedIndex ? c.textPrimary : c.textMuted,
                      fontSize: 10,
                      fontWeight: idx == selectedIndex ? FontWeight.bold : FontWeight.normal,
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
              if (event is FlTapUpEvent || event is FlPanUpdateEvent) {
                onPointSelected(response.lineBarSpots!.first.spotIndex);
              }
            }
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => c.elevatedBg,
            tooltipBorder: BorderSide(color: lineColor.withAlpha(140)),
            getTooltipItems: (spots) {
              return spots.map((s) {
                final pt = points[s.spotIndex];
                final label = metric == EfficiencyChartMetric.efficiencyFactor
                    ? 'EF ${(pt.efficiencyFactor ?? 0).toStringAsFixed(2)}'
                    : '${pt.totalTonnage.toStringAsFixed(0)} кг';
                return LineTooltipItem(
                  '$label\n${DateFormatter.formatDate(pt.date)}',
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
              getDotPainter: (spot, percent, bar, index) {
                final isSel = index == selectedIndex;
                return FlDotCirclePainter(
                  radius: isSel ? 6 : 4,
                  color: lineColor,
                  strokeWidth: isSel ? 2.5 : 1.5,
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
                  lineColor.withAlpha(c.isDark ? 70 : 45),
                  lineColor.withAlpha(0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedEfficiencyDetail extends StatelessWidget {
  final WorkoutEfficiencyPoint point;
  final AppColors colors;

  const _SelectedEfficiencyDetail({
    required this.point,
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
                  '${DateFormatter.formatDate(point.date)} • ${point.title}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.primaryAccent.withAlpha(32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  point.focus.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: c.primarySoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Тоннаж: ${point.totalTonnage.toStringAsFixed(0)} кг • Підходів: ${point.workingSetsCount}'
            '${point.durationMinutes != null ? ' • ${point.durationMinutes} хв' : ''}',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          if (point.hasWatchMetrics) ...[
            const SizedBox(height: 4),
            Text(
              'Пульс: ${point.avgHeartRate} bpm • Щільність: ${point.tonnageDensity!.toStringAsFixed(1)} кг/хв • EF: ${point.efficiencyFactor!.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.mintAccent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool selected;
  final AppColors colors;
  final bool secondaryStyle;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.colors,
    this.secondaryStyle = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? (secondaryStyle ? c.primaryAccent.withAlpha(c.isDark ? 45 : 24) : c.primaryAccent)
              : c.elevatedBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? c.primaryAccent : c.border),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected
                ? (secondaryStyle ? c.primarySoft : Colors.white)
                : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final AppColors colors;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: c.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: valueColor),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _EfficiencyInsightCard extends StatelessWidget {
  final ExerciseInsight insight;
  final AppColors colors;

  const _EfficiencyInsightCard({
    required this.insight,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final (IconData icon, Color accent) = switch (insight.severity) {
      ExerciseInsightSeverity.good => (Icons.trending_up_rounded, c.mintAccent),
      ExerciseInsightSeverity.info => (Icons.insights_rounded, c.primaryAccent),
      ExerciseInsightSeverity.warning => (Icons.warning_amber_rounded, c.amberAccent),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withAlpha(c.isDark ? 24 : 18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withAlpha(85)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  insight.description,
                  style: TextStyle(fontSize: 12, height: 1.35, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
