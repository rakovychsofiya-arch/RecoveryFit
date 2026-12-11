import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sleep_analytics.dart';
import '../../domain/services/sleep_analytics_calculator.dart';

class SleepPeriodSummaryCard extends StatelessWidget {
  final SleepPeriodAnalytics analytics;
  final ValueChanged<AnalyticsPeriod> onPeriodChanged;

  const SleepPeriodSummaryCard({
    super.key,
    required this.analytics,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final scoreColor = _scoreColor(analytics.averageScore, c);
    final avgBedtime = analytics.averageBedtimeMinutesFromMidnight != null
        ? SleepAnalyticsCalculator.formatMinutesFromMidnight(
            analytics.averageBedtimeMinutesFromMidnight!,
          )
        : '—';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.cardGradientStart, c.cardGradientEnd],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: (c.isDark ? Colors.black : const Color(0xFF7C3AED)).withAlpha(c.isDark ? 65 : 20),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Перемикач періодів: 7 / 14 / 30 днів
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.elevatedBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: AnalyticsPeriod.values.map((p) {
                final selected = p == analytics.period;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onPeriodChanged(p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryDeep : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        p.label,
                        style: TextStyle(
                          color: selected ? Colors.white : c.textSecondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'СЕРЕДНЯ ТРИВАЛІСТЬ',
                    style: TextStyle(
                      color: c.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    analytics.hasData
                        ? DateFormatter.formatDuration(analytics.averageDuration)
                        : '—',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Записано ночей: ${analytics.nights.length} з ${analytics.period.days}',
                    style: TextStyle(color: c.textMuted, fontSize: 12),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'СЕРЕДНІЙ БАЛ',
                    style: TextStyle(
                      color: c.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: analytics.hasData ? '${analytics.averageScore}' : '—',
                          style: TextStyle(
                            color: scoreColor,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextSpan(
                          text: ' /100',
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _PeriodStatChip(
                  icon: Icons.schedule,
                  iconColor: c.primaryAccent,
                  label: 'Засинання',
                  value: avgBedtime,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PeriodStatChip(
                  icon: Icons.repeat_rounded,
                  iconColor: c.mintAccent,
                  label: 'Стабільність засинання',
                  value: analytics.sleepRegularityIndex != null
                      ? '${analytics.sleepRegularityIndex!.round()}%'
                      : '—',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PeriodStatChip(
                  icon: Icons.favorite_border,
                  iconColor: c.pinkAccent,
                  label: 'Ніч. пульс',
                  value: analytics.periodAvgNightHr != null
                      ? '${analytics.periodAvgNightHr!.round()} bpm'
                      : '—',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _scoreColor(int score, AppColors c) {
    if (score >= 85) return c.mintAccent;
    if (score >= 70) return c.mintAccent;
    if (score >= 55) return c.amberAccent;
    return c.coralAlert;
  }
}

class _PeriodStatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _PeriodStatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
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
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: c.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
