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

    final String bestLabel = analytics.isBodyweightMode
        ? '${analytics.allTimeBestReps} повт.'
        : '${analytics.allTimeBest1Rm.toStringAsFixed(1)} кг';

    String deltaStr = '—';
    Color deltaColor = c.textSecondary;
    if (analytics.points.length >= 2) {
      final first = analytics.points.first;
      final last = analytics.points.last;
      if (analytics.isBodyweightMode) {
        final diff = last.maxReps - first.maxReps;
        deltaStr = diff >= 0 ? '+$diff повт.' : '$diff повт.';
        deltaColor = diff > 0 ? c.mintAccent : (diff < 0 ? c.coralAlert : c.textSecondary);
      } else {
        final diff = last.estimated1Rm - first.estimated1Rm;
        final pct = first.estimated1Rm > 0 ? (diff / first.estimated1Rm) * 100.0 : 0.0;
        final sign = diff >= 0 ? '+' : '';
        deltaStr = '$sign${pct.toStringAsFixed(1)}%';
        deltaColor = diff >= 0.5 ? c.mintAccent : (diff <= -1.0 ? c.coralAlert : c.textSecondary);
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
                'Силова аналітика та інсайти',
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
                  label: analytics.isBodyweightMode ? 'Рекорд повт.' : 'Рекорд 1ПМ',
                  value: bestLabel,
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
              const SizedBox(width: 8),
              Expanded(
                child: _StatMiniCard(
                  label: 'Сер. сон',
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
