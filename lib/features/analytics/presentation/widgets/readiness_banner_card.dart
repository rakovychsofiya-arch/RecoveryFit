import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/readiness_acwr.dart';
import '../cubit/readiness_acwr_cubit.dart';
import '../cubit/readiness_acwr_state.dart';
import '../pages/readiness_acwr_page.dart';

class ReadinessBannerCard extends StatelessWidget {
  const ReadinessBannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return BlocBuilder<ReadinessAcwrCubit, ReadinessAcwrState>(
      builder: (context, state) {
        if (state is! ReadinessAcwrLoaded) {
          return const SizedBox.shrink();
        }
        final readiness = state.analytics.readiness;
        if (!readiness.hasData && state.analytics.currentAcwr == null) {
          return const SizedBox.shrink();
        }

        final score = readiness.score;
        final level = readiness.level;
        final Color accent = switch (level) {
          ReadinessLevel.high => c.mintAccent,
          ReadinessLevel.moderate => c.amberAccent,
          ReadinessLevel.low => c.coralAlert,
          null => c.primaryAccent,
        };

        final acwr = state.analytics.currentAcwr;
        final zone = state.analytics.acwrZone;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReadinessAcwrPage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withAlpha(110), width: 1.3),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: accent.withAlpha(26),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          score != null ? '$score%' : '—',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  level != null
                                      ? 'Готовність: ${level.label}'
                                      : 'Безпека навантаження',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (acwr != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: c.nestedBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: c.border),
                                  ),
                                  child: Text(
                                    'ACWR ${acwr.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            readiness.recommendationTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: c.textSecondary),
                          ),
                          if (acwr != null)
                            Text(
                              'Статус темпу: ${zone.label}',
                              style: TextStyle(fontSize: 11, color: c.textMuted),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, color: c.textMuted),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
