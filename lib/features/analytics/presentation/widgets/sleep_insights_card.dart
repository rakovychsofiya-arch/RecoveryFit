import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sleep_analytics.dart';

class SleepInsightsCard extends StatelessWidget {
  final List<SleepInsight> insights;

  const SleepInsightsCard({
    super.key,
    required this.insights,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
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
            children: [
              Icon(Icons.psychology_alt_outlined, color: c.primaryAccent, size: 22),
              const SizedBox(width: 8),
              Text(
                'Висновки відновлення',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < insights.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _InsightRow(insight: insights[i]),
          ],
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final SleepInsight insight;

  const _InsightRow({required this.insight});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final Color accent;
    final IconData icon;
    switch (insight.severity) {
      case SleepInsightSeverity.good:
        accent = c.mintAccent;
        icon = Icons.check_circle_outline;
        break;
      case SleepInsightSeverity.warning:
        accent = c.amberAccent;
        icon = Icons.warning_amber_rounded;
        break;
      case SleepInsightSeverity.alert:
        accent = c.coralAlert;
        icon = Icons.error_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withAlpha(c.isDark ? 22 : 18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withAlpha(75)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: TextStyle(
                    color: accent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight.description,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 12,
                    height: 1.35,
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
