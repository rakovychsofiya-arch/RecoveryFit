import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/entities/muscle_balance.dart';
import '../../domain/entities/sleep_analytics.dart';
import '../cubit/muscle_balance_cubit.dart';
import '../cubit/muscle_balance_state.dart';

class MuscleBalancePage extends StatefulWidget {
  const MuscleBalancePage({super.key});

  @override
  State<MuscleBalancePage> createState() => _MuscleBalancePageState();
}

class _MuscleBalancePageState extends State<MuscleBalancePage> {
  @override
  void initState() {
    super.initState();
    context.read<MuscleBalanceCubit>().load(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Баланс м\'язів'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити баланс',
            onPressed: () => context.read<MuscleBalanceCubit>().refresh(),
          ),
        ],
      ),
      body: BlocBuilder<MuscleBalanceCubit, MuscleBalanceState>(
        builder: (context, state) {
          if (state is MuscleBalanceInitial || state is MuscleBalanceLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 14),
                  Text('Рахуємо навантаження по м\'язових групах...'),
                ],
              ),
            );
          }

          if (state is MuscleBalanceError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 56, color: c.coralAlert),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.read<MuscleBalanceCubit>().refresh(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is MuscleBalanceLoaded) {
            final cubit = context.read<MuscleBalanceCubit>();
            final a = state.analytics;

            return RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // 1. Період + Павутинка (RadarChart)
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
                            for (final p in AnalyticsPeriod.values) ...[
                              if (p != AnalyticsPeriod.values.first)
                                const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(11),
                                  onTap: () => cubit.changePeriod(p),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: a.period == p
                                          ? c.primaryAccent
                                          : c.elevatedBg,
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: a.period == p ? c.primaryAccent : c.border,
                                      ),
                                    ),
                                    child: Text(
                                      p.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: a.period == p ? Colors.white : c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Павутинка м\'язового балансу',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              '${a.workoutsCount} трен.',
                              style: TextStyle(fontSize: 12, color: c.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Робочі підходи: основні м\'язи × 1.0 · допоміжні × 0.5',
                          style: TextStyle(fontSize: 11, color: c.textSecondary),
                        ),
                        const SizedBox(height: 18),

                        if (!a.hasData)
                          Container(
                            height: 200,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.nestedBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: c.border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Немає силових підходів за ${a.period.label}, щоб побудувати павутинку.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: c.textSecondary, fontSize: 13),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 260,
                            child: _MuscleRadarWebChart(
                              axes: a.radarAxes,
                              colors: c,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Текстові висновки по дисбалансах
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
                          'Висновки та рекомендації',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < a.insights.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _BalanceInsightTile(insight: a.insights[i], colors: c),
                        ],
                      ],
                    ),
                  ),

                  if (a.muscleDetails.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    // 3. Деталізація по кожній групі м'язів (від найбільшої до найменшої)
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
                            'Детально по м\'язах',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _MuscleBreakdownBars(details: a.muscleDetails, colors: c),
                        ],
                      ),
                    ),
                  ],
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

class _MuscleRadarWebChart extends StatelessWidget {
  final List<MuscleRadarAxis> axes;
  final AppColors colors;

  const _MuscleRadarWebChart({
    required this.axes,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final maxSets = axes.fold<double>(
      1.0,
      (prev, a) => math.max(prev, a.effectiveSets),
    );

    return RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        tickCount: 4,
        ticksTextStyle: TextStyle(color: c.textMuted, fontSize: 9),
        tickBorderData: BorderSide(color: c.border, width: 1),
        gridBorderData: BorderSide(color: c.border, width: 1),
        radarBorderData: BorderSide(color: c.primaryAccent.withAlpha(90), width: 1.4),
        titlePositionPercentageOffset: 0.20,
        titleTextStyle: TextStyle(
          color: c.textPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        getTitle: (index, angle) {
          final axis = axes[index];
          final setsStr = axis.effectiveSets == axis.effectiveSets.roundToDouble()
              ? axis.effectiveSets.round().toString()
              : axis.effectiveSets.toStringAsFixed(1);
          return RadarChartTitle(text: '${axis.label}\n($setsStr)');
        },
        dataSets: [
          RadarDataSet(
            fillColor: c.primaryAccent.withAlpha(c.isDark ? 85 : 55),
            borderColor: c.primaryAccent,
            borderWidth: 2.5,
            entryRadius: 3.5,
            dataEntries: axes
                .map(
                  (a) => RadarEntry(
                    value: math.max(0.0, a.effectiveSets) + (maxSets * 0.02),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _MuscleBreakdownBars extends StatelessWidget {
  final List<MuscleDetailLoad> details;
  final AppColors colors;

  const _MuscleBreakdownBars({
    required this.details,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final maxSets = details.fold<double>(
      1.0,
      (prev, d) => math.max(prev, d.effectiveSets),
    );

    return Column(
      children: [
        for (int i = 0; i < details.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _buildRow(details[i], maxSets, c),
        ],
      ],
    );
  }

  Widget _buildRow(MuscleDetailLoad item, double maxSets, AppColors c) {
    final ratio = (item.effectiveSets / maxSets).clamp(0.04, 1.0);
    final setsStr = item.effectiveSets == item.effectiveSets.roundToDouble()
        ? item.effectiveSets.round().toString()
        : item.effectiveSets.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                item.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$setsStr підх. (${item.primarySets} осн. + ${item.secondarySets} дод.)',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: c.elevatedBg,
            valueColor: AlwaysStoppedAnimation<Color>(
              ratio >= 0.7 ? c.primaryAccent : c.mintAccent,
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceInsightTile extends StatelessWidget {
  final ExerciseInsight insight;
  final AppColors colors;

  const _BalanceInsightTile({
    required this.insight,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final (IconData icon, Color accent) = switch (insight.severity) {
      ExerciseInsightSeverity.good => (Icons.balance_rounded, c.mintAccent),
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
