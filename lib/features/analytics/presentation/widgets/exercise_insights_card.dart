import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/exercise_progress.dart';

class ExerciseInsightsCard extends StatelessWidget {
  final ExerciseProgressAnalytics analytics;

  const ExerciseInsightsCard({
    super.key,
    required this.analytics,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    final String recordLabel = analytics.isBodyweightMode
        ? '${analytics.allTimeBestReps} повт.'
        : '${analytics.allTimeBestWeight.toStringAsFixed(1).replaceAll('.0', '')} кг';

    final String oneRmLabel = analytics.allTimeBest1Rm > 0
        ? '${analytics.allTimeBest1Rm.toStringAsFixed(1)} кг'
        : '—';

    String deltaStr = '—';
    Color deltaColor = c.textSecondary;
    if (analytics.points.length >= 2) {
      final first = analytics.points.first;
      final last = analytics.points.last;
      if (analytics.isBodyweightMode) {
        final diff = last.maxReps - first.maxReps;
        deltaStr = diff > 0 ? '+$diff повт.' : (diff < 0 ? '$diff повт.' : '0 повт.');
        deltaColor = diff > 0 ? c.mintAccent : (diff < 0 ? c.coralAlert : c.textSecondary);
      } else {
        final diffW = last.maxWeight - first.maxWeight;
        if (diffW.abs() >= 0.5) {
          final formatted = diffW == diffW.roundToDouble()
              ? diffW.round().toString()
              : diffW.toStringAsFixed(1);
          deltaStr = diffW > 0 ? '+$formatted кг' : '$formatted кг';
          deltaColor = diffW > 0 ? c.mintAccent : c.coralAlert;
        } else {
          final diffR = last.repsAtMaxWeight - first.repsAtMaxWeight;
          deltaStr = diffR > 0 ? '+$diffR повт.' : (diffR < 0 ? '$diffR повт.' : 'Стабільно');
          deltaColor = diffR > 0 ? c.mintAccent : (diffR < 0 ? c.coralAlert : c.textSecondary);
        }
      }
    }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Силова аналітика та підказки',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              Text(
                '${analytics.points.length} трен.',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatMiniCard(
                  label: analytics.isBodyweightMode ? 'Рекорд повторів' : 'Макс. робоча вага',
                  value: recordLabel,
                  valueColor: c.amberAccent,
                  colors: c,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatMiniCard(
                  label: 'Зміна за період',
                  value: deltaStr,
                  valueColor: deltaColor,
                  colors: c,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (!analytics.isBodyweightMode) ...[
                Expanded(
                  child: _StatMiniCard(
                    label: 'Можливий макс. (1 раз / 1ПМ)',
                    value: oneRmLabel,
                    valueColor: c.primaryAccent,
                    colors: c,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _StatMiniCard(
                  label: 'Сер. сон перед трен.',
                  value: analytics.avgSleepScore != null
                      ? '${analytics.avgSleepScore!.round()}/100'
                      : '—',
                  valueColor: c.primarySoft,
                  colors: c,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < analytics.insights.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _InsightTile(insight: analytics.insights[i], colors: c),
          ],
        ],
      ),
    );
  }
}

class _StatMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final AppColors colors;

  const _StatMiniCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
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
          Text(label, style: TextStyle(fontSize: 10, color: c.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final ExerciseInsight insight;
  final AppColors colors;

  const _InsightTile({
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
          Icon(icon, color: accent, size: 19),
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
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
