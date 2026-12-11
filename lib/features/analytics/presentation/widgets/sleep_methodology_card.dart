import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sleep_analytics.dart';

class SleepMethodologyCard extends StatelessWidget {
  final SleepPeriodAnalytics analytics;

  const SleepMethodologyCard({
    super.key,
    required this.analytics,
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
              Icon(Icons.info_outline, color: c.mintAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Чому така оцінка та як її покращити',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.nestedBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border),
            ),
            child: Text(
              analytics.summaryExplanation,
              style: TextStyle(color: c.textPrimary, fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Як формується оцінка (0–100):',
            style: TextStyle(
              color: c.primarySoft,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            analytics.methodologyDescription,
            style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.primaryAccent.withAlpha(c.isDark ? 22 : 16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.primaryAccent.withAlpha(75)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Соціальний джетлаг (Social Jetlag) та циркадна стабільність',
                  style: TextStyle(
                    color: c.primarySoft,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Роботи з хронобіології (Тілль Рьоннеберг) та кембриджські дослідження описують соціальний джетлаг як різницю між серединою сну у будні та у вихідні. Зсув на 1.5–2 год у вихідні створює для нервової системи ефект перельоту через кілька часових поясів — через це на старті тижня падають концентрація, вибухова сила та якість відновлення.',
                  style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.mintAccent.withAlpha(c.isDark ? 20 : 18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.mintAccent.withAlpha(70)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Як підвищити бал на наступний тиждень:',
                  style: TextStyle(
                    color: c.mintAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '• Лягайте та прокидайтеся в межах ±30 хв щодня (піднімає індекс стабільності засинання).\n'
                  '• Тримайте тривалість сну 7.5–8.5 год для повних циклів глибокого та REM-сну.\n'
                  '• Уникайте важкої їжі та екранів за 60 хв до сну — це знижує нічний пульс і додає глибокий сон.',
                  style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
