import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class HealthSourceBanner extends StatelessWidget {
  final bool isDemoMode;

  const HealthSourceBanner({super.key, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    final platformSource = isIos ? 'Apple Health (HealthKit)' : 'Google Health Connect';

    final String message = isDemoMode
        ? 'Активний демо-режим ($platformSource): відображаються тестові дані сну, стадій, пульсу та кроків для перевірки на симуляторі або без годинника.'
        : 'Дані надходять у реальному часі через $platformSource із вашого смарт-годинника або фітнес-браслета.';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: c.nestedBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDemoMode ? c.amberAccent : c.primaryAccent).withAlpha(75),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isDemoMode ? Icons.science_outlined : Icons.info_outline,
            color: isDemoMode ? c.amberAccent : c.primarySoft,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
