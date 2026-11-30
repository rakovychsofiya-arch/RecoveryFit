import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../cubit/health_cubit.dart';

class HealthDateSelector extends StatelessWidget {
  final DateTime selectedDate;

  const HealthDateSelector({super.key, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final bool isYesterday = selectedDate.year == yesterday.year &&
        selectedDate.month == yesterday.month &&
        selectedDate.day == yesterday.day;

    String dateLabel;
    if (isToday) {
      dateLabel = 'Сьогодні, ${DateFormatter.formatDate(selectedDate)}';
    } else if (isYesterday) {
      dateLabel = 'Вчора, ${DateFormatter.formatDate(selectedDate)}';
    } else {
      dateLabel = DateFormatter.formatDate(selectedDate);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: AppTheme.primaryColor),
            tooltip: 'Попередній день',
            onPressed: () {
              context.read<HealthCubit>().fetchHealthForDate(
                    selectedDate.subtract(const Duration(days: 1)),
                  );
            },
          ),
          InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    dateLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.chevron_right,
                  color: isToday ? Colors.grey.shade300 : AppTheme.primaryColor,
                ),
                tooltip: 'Наступний день',
                onPressed: isToday
                    ? null
                    : () {
                        context.read<HealthCubit>().fetchHealthForDate(
                              selectedDate.add(const Duration(days: 1)),
                            );
                      },
              ),
              if (!isToday)
                ActionChip(
                  label: const Text('Сьогодні', style: TextStyle(fontSize: 11)),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.read<HealthCubit>().fetchTodayHealth(),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null && context.mounted) {
      context.read<HealthCubit>().fetchHealthForDate(picked);
    }
  }
}
