import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class HealthSourceBanner extends StatelessWidget {
  const HealthSourceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.primaryAccent.withAlpha(70)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: c.primarySoft),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Дані надходять у реальному часі через Google Health Connect із вашого смарт-годинника або фітнес-браслета.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
