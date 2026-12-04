import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../analytics/domain/services/sleep_analytics_calculator.dart';
import '../../domain/entities/sleep_session.dart';
import 'sleep_stages_chart.dart';

class SleepSessionCard extends StatelessWidget {
  final List<SleepSession> sessions;
  final DateTime selectedDate;
  final VoidCallback? onOpenAnalytics;

  const SleepSessionCard({
    super.key,
    required this.sessions,
    required this.selectedDate,
    this.onOpenAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
    final String sleepTitle =
        isToday ? 'Сон за минулу ніч' : 'Сон за ${DateFormatter.formatDate(selectedDate)}';

    if (sessions.isEmpty) {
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bedtime, color: c.primaryAccent),
                const SizedBox(width: 8),
                Text(
                  sleepTitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Сесій сну за цю добу не знайдено або дані ще синхронізуються.',
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
            if (onOpenAnalytics != null) ...[
              const SizedBox(height: 12),
              _OpenAnalyticsButton(onTap: onOpenAnalytics!),
            ],
          ],
        ),
      );
    }

    final nightSleep =
        sessions.reduce((curr, next) => curr.totalDuration > next.totalDuration ? curr : next);
    final dayNaps = sessions.where((s) => s != nightSleep).toList();

    final analysis = SleepAnalyticsCalculator.evaluateSingleNight(
      session: nightSleep,
      explicitDay: DateTime(selectedDate.year, selectedDate.month, selectedDate.day),
    );
    final breakdown = analysis.breakdown;
    final Color scoreColor = _scoreColor(breakdown.totalScore, c);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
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
                color: c.isDark
                    ? const Color(0xFF130E24).withAlpha(65)
                    : c.primaryAccent.withAlpha(22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Шапка: Загальний час сну + Бал оцінки
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormatter.formatDuration(nightSleep.asleepDuration),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sleepTitle.toUpperCase(),
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${breakdown.totalScore}',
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
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: scoreColor.withAlpha(35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: scoreColor.withAlpha(110)),
                        ),
                        child: Text(
                          breakdown.ratingLabel.toUpperCase(),
                          style: TextStyle(
                            color: scoreColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: c.border, height: 1),
              const SizedBox(height: 12),

              // Метрики ночі
              _SleepInfoRow(
                icon: Icons.bedtime_outlined,
                iconColor: c.primaryAccent,
                label: 'ЗАСИНАННЯ',
                value: DateFormatter.formatTime(nightSleep.startTime),
              ),
              const SizedBox(height: 10),
              _SleepInfoRow(
                icon: Icons.wb_sunny_outlined,
                iconColor: c.mintAccent,
                label: 'ПРОКИДАННЯ',
                value: DateFormatter.formatTime(nightSleep.endTime),
              ),
              const SizedBox(height: 10),
              _SleepInfoRow(
                icon: Icons.bar_chart_rounded,
                iconColor: const Color(0xFF6366F1),
                label: 'ЕФЕКТИВНІСТЬ',
                value: '${analysis.efficiencyPercent.round()}%',
                valueColor: c.mintAccent,
              ),
              if (nightSleep.avgHeartRate != null) ...[
                const SizedBox(height: 10),
                _SleepInfoRow(
                  icon: Icons.favorite_outline,
                  iconColor: c.pinkAccent,
                  label: 'НІЧНИЙ ПУЛЬС',
                  value: nightSleep.minHeartRate != null
                      ? '${nightSleep.avgHeartRate} bpm (мін. ${nightSleep.minHeartRate})'
                      : '${nightSleep.avgHeartRate} bpm',
                ),
              ],

              const SizedBox(height: 18),

              // Графік стадій сну
              SleepStagesChart(session: nightSleep),

              const SizedBox(height: 14),

              // Коротке пояснення оцінки
              Container(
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
                        Icon(Icons.auto_awesome, size: 15, color: c.primarySoft),
                        const SizedBox(width: 6),
                        Text(
                          'Чому така оцінка',
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      breakdown.explanationText,
                      style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.35),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniScoreBadge(
                          label: 'Трив. ${breakdown.durationScore}/${breakdown.maxDurationScore}',
                        ),
                        if (breakdown.hasStageData)
                          _MiniScoreBadge(
                            label: 'Фази ${breakdown.stagesScore}/${breakdown.maxStagesScore}',
                          ),
                        _MiniScoreBadge(
                          label: 'Ефект. ${breakdown.efficiencyScore}/${breakdown.maxEfficiencyScore}',
                        ),
                        _MiniScoreBadge(
                          label: 'Регул. ${breakdown.regularityScore}/${breakdown.maxRegularityScore}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (onOpenAnalytics != null) ...[
                const SizedBox(height: 12),
                _OpenAnalyticsButton(onTap: onOpenAnalytics!),
              ],
            ],
          ),
        ),

        // Додаткові картки: Денний сон (дрімота)
        for (var nap in dayNaps) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: c.nestedBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.amberAccent.withAlpha(85)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wb_sunny_outlined, color: c.amberAccent, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Денний сон (дрімота)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      DateFormatter.formatDuration(nap.totalDuration),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: c.amberAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'з ${DateFormatter.formatTime(nap.startTime)} до ${DateFormatter.formatTime(nap.endTime)}',
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Color _scoreColor(int score, AppColors c) {
    if (score >= 85) return c.mintAccent;
    if (score >= 70) return c.isDark ? const Color(0xFF34D399) : c.mintAccent;
    if (score >= 55) return c.amberAccent;
    return c.coralAlert;
  }
}

class _SleepInfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  const _SleepInfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withAlpha(34),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? c.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _MiniScoreBadge extends StatelessWidget {
  final String label;

  const _MiniScoreBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.elevatedBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: c.textSecondary, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _OpenAnalyticsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _OpenAnalyticsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.primaryAccent.withAlpha(c.isDark ? 45 : 22),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.primaryAccent.withAlpha(90)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Аналітика сну за 7 / 14 / 30 днів',
              style: TextStyle(
                color: c.primarySoft,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(Icons.arrow_forward_rounded, size: 18, color: c.primarySoft),
          ],
        ),
      ),
    );
  }
}
