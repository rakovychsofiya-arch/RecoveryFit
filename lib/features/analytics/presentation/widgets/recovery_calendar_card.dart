import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/recovery_calendar.dart';

class RecoveryCalendarCard extends StatelessWidget {
  final DateTime currentMonth;
  final bool canGoNext;
  final bool isLoading;
  final String? errorMessage;
  final RecoveryCalendarMonth? monthData;
  final int? selectedDayNumber;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<int> onSelectDay;
  final VoidCallback? onRetry;

  const RecoveryCalendarCard({
    super.key,
    required this.currentMonth,
    required this.canGoNext,
    required this.isLoading,
    this.errorMessage,
    this.monthData,
    this.selectedDayNumber,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDay,
    this.onRetry,
  });

  static const List<String> _monthNames = [
    'Січень',
    'Лютий',
    'Березень',
    'Квітень',
    'Травень',
    'Червень',
    'Липень',
    'Серпень',
    'Вересень',
    'Жовтень',
    'Листопад',
    'Грудень',
  ];

  static const List<String> _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final monthTitle = '${_monthNames[currentMonth.month - 1]} ${currentMonth.year}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
        boxShadow: c.isDark
            ? null
            : [
                BoxShadow(
                  color: c.primaryAccent.withAlpha(16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Шапка з навігацією по місяцях: < Місяць Рік >
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: isLoading ? null : onPreviousMonth,
                icon: Icon(Icons.arrow_back_rounded, size: 20, color: c.textPrimary),
                tooltip: 'Попередній місяць',
                visualDensity: VisualDensity.compact,
              ),
              Text(
                monthTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              IconButton(
                onPressed: (!canGoNext || isLoading) ? null : onNextMonth,
                icon: Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: canGoNext ? c.textPrimary : c.textMuted.withAlpha(90),
                ),
                tooltip: 'Наступний місяць',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Заголовки днів тижня
          Row(
            children: _weekdays
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),

          if (isLoading && monthData == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorMessage != null && monthData == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.coralAlert, fontSize: 12),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Спробувати знову'),
                    ),
                  ],
                ],
              ),
            )
          else if (monthData != null) ...[
            _buildCalendarGrid(context, monthData!, c),
            const SizedBox(height: 14),
            Divider(color: c.border, height: 1),
            const SizedBox(height: 12),
            _buildCompactLegend(c),
            if (_selectedDay != null) ...[
              const SizedBox(height: 12),
              _buildSelectedDayBanner(context, _selectedDay!, c),
            ],
          ],
        ],
      ),
    );
  }

  RecoveryCalendarDay? get _selectedDay {
    if (monthData == null || selectedDayNumber == null) return null;
    for (final d in monthData!.days) {
      if (d.dayNumber == selectedDayNumber) return d;
    }
    return null;
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    RecoveryCalendarMonth data,
    AppColors c,
  ) {
    final now = DateTime.now();
    final leadingEmptyCount = data.month.weekday - 1; // 0 для Пн .. 6 для Нд
    final totalCells = leadingEmptyCount + data.days.length;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rowCount, (rowIndex) {
        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex < rowCount - 1 ? 10 : 0),
          child: Row(
            children: List.generate(7, (colIndex) {
              final cellIndex = rowIndex * 7 + colIndex;
              final dayOffset = cellIndex - leadingEmptyCount;
              if (dayOffset < 0 || dayOffset >= data.days.length) {
                return const Expanded(child: SizedBox.shrink());
              }
              final day = data.days[dayOffset];
              final isToday = day.date.year == now.year &&
                  day.date.month == now.month &&
                  day.date.day == now.day;
              final isSelected = day.dayNumber == selectedDayNumber;

              return Expanded(
                child: _DayCircleCell(
                  day: day,
                  isToday: isToday,
                  isSelected: isSelected,
                  colors: c,
                  onTap: () => onSelectDay(day.dayNumber),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildCompactLegend(AppColors c) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            _LegendDotItem(
              color: c.isDark ? c.mintAccent : const Color(0xFF10B981),
              label: 'Нормальний 7+г',
              textColor: c.textSecondary,
            ),
            _LegendDotItem(
              color: c.isDark ? c.amberAccent : const Color(0xFFF59E0B),
              label: 'Помірний 6-7г',
              textColor: c.textSecondary,
            ),
            _LegendDotItem(
              color: c.isDark ? c.coralAlert : const Color(0xFFEF4444),
              label: 'Недосип <6г',
              textColor: c.textSecondary,
            ),
            _LegendDotItem(
              color: c.primaryAccent,
              label: 'Без даних сну',
              textColor: c.textSecondary,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            _LegendIconItem(
              icon: Icons.fitness_center_rounded,
              label: 'Тренування',
              c: c,
            ),
            _LegendIconItem(
              icon: Icons.directions_walk_rounded,
              label: 'Кроки 8к+',
              c: c,
            ),
            _LegendIconItem(
              icon: Icons.eco_rounded,
              label: 'Відпочинок',
              c: c,
            ),
            _LegendIconItem(
              icon: Icons.snooze_rounded,
              label: 'Втома',
              c: c,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedDayBanner(
    BuildContext context,
    RecoveryCalendarDay day,
    AppColors c,
  ) {
    final Color tagColor = switch (day.sleepQuality) {
      SleepQualityLevel.good => c.mintAccent,
      SleepQualityLevel.moderate => c.amberAccent,
      SleepQualityLevel.poor => c.coralAlert,
      SleepQualityLevel.none => c.primaryAccent,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              Text(
                '${day.dayNumber} ${_monthGenitive(day.date.month)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tagColor.withAlpha(c.isDark ? 40 : 28),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  day.statusTag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tagColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            day.summaryText,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _monthGenitive(int month) {
    const names = [
      'січня',
      'лютого',
      'березня',
      'квітня',
      'травня',
      'червня',
      'липня',
      'серпня',
      'вересня',
      'жовтня',
      'листопада',
      'грудня',
    ];
    return names[month - 1];
  }
}

class _DayCircleCell extends StatelessWidget {
  final RecoveryCalendarDay day;
  final bool isToday;
  final bool isSelected;
  final AppColors colors;
  final VoidCallback onTap;

  const _DayCircleCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final palette = _resolvePalette(day, c);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? c.textPrimary : palette.border,
                width: isSelected ? 2.0 : 1.1,
              ),
            ),
            child: Icon(
              _resolveIcon(day),
              size: day.activityKind == CalendarDayActivityKind.empty ? 16 : 17,
              color: palette.icon,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${day.dayNumber}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: (isToday || isSelected) ? FontWeight.bold : FontWeight.w500,
              color: isToday
                  ? c.primaryAccent
                  : (day.isFuture ? c.textMuted.withAlpha(110) : c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  IconData _resolveIcon(RecoveryCalendarDay day) {
    if (day.isFuture) return Icons.circle;
    return switch (day.activityKind) {
      CalendarDayActivityKind.workout => Icons.fitness_center_rounded,
      CalendarDayActivityKind.activeSteps => Icons.directions_walk_rounded,
      CalendarDayActivityKind.calmRest => Icons.eco_rounded,
      CalendarDayActivityKind.lowResource => Icons.snooze_rounded,
      CalendarDayActivityKind.empty => Icons.add_rounded,
    };
  }

  _CirclePalette _resolvePalette(RecoveryCalendarDay day, AppColors c) {
    if (day.isFuture) {
      return _CirclePalette(
        fill: c.elevatedBg.withAlpha(c.isDark ? 90 : 140),
        border: Colors.transparent,
        icon: c.textMuted.withAlpha(55),
      );
    }

    if (day.activityKind == CalendarDayActivityKind.empty) {
      return _CirclePalette(
        fill: c.isDark ? c.elevatedBg.withAlpha(140) : const Color(0xFFF3F1FA),
        border: c.border,
        icon: c.textMuted.withAlpha(140),
      );
    }

    switch (day.sleepQuality) {
      case SleepQualityLevel.good:
        return c.isDark
            ? _CirclePalette(
                fill: c.mintAccent.withAlpha(55),
                border: c.mintAccent.withAlpha(170),
                icon: const Color(0xFF6EE7B7),
              )
            : const _CirclePalette(
                fill: Color(0xFFD1FAE5),
                border: Color(0xFF6EE7B7),
                icon: Color(0xFF047857),
              );
      case SleepQualityLevel.moderate:
        return c.isDark
            ? _CirclePalette(
                fill: c.amberAccent.withAlpha(55),
                border: c.amberAccent.withAlpha(170),
                icon: const Color(0xFFFDE68A),
              )
            : const _CirclePalette(
                fill: Color(0xFFFEF3C7),
                border: Color(0xFFFCD34D),
                icon: Color(0xFFB45309),
              );
      case SleepQualityLevel.poor:
        return c.isDark
            ? _CirclePalette(
                fill: c.coralAlert.withAlpha(55),
                border: c.coralAlert.withAlpha(175),
                icon: const Color(0xFFFCA5A5),
              )
            : const _CirclePalette(
                fill: Color(0xFFFEE2E2),
                border: Color(0xFFFCA5A5),
                icon: Color(0xFFB91C1C),
              );
      case SleepQualityLevel.none:
        return c.isDark
            ? _CirclePalette(
                fill: c.primaryAccent.withAlpha(45),
                border: c.primaryAccent.withAlpha(150),
                icon: c.primarySoft,
              )
            : _CirclePalette(
                fill: const Color(0xFFEDE9FE),
                border: c.primaryAccent.withAlpha(120),
                icon: c.primaryAccent,
              );
    }
  }
}

class _CirclePalette {
  final Color fill;
  final Color border;
  final Color icon;

  const _CirclePalette({
    required this.fill,
    required this.border,
    required this.icon,
  });
}

class _LegendDotItem extends StatelessWidget {
  final Color color;
  final String label;
  final Color textColor;

  const _LegendDotItem({
    required this.color,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor),
        ),
      ],
    );
  }
}

class _LegendIconItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppColors c;

  const _LegendIconItem({
    required this.icon,
    required this.label,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: c.primarySoft),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.textSecondary),
        ),
      ],
    );
  }
}
