import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class HistoryMetricItem extends StatelessWidget {
  final String value;
  final String label;

  const HistoryMetricItem({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
      ],
    );
  }
}
