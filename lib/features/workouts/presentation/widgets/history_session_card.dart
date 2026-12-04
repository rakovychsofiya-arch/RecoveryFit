import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/workout_enums.dart';
import '../../domain/entities/workout_session.dart';
import 'workout_details_sheet.dart';

class HistorySessionCard extends StatelessWidget {
  final WorkoutSession session;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const HistorySessionCard({
    super.key,
    required this.session,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    final session = this.session;
    final Color typeColor;
    final String typeLabel;
    final IconData typeIcon;

    switch (session.type) {
      case WorkoutType.strength:
        typeColor = c.primaryAccent;
        typeLabel = 'Силове';
        typeIcon = Icons.fitness_center;
        break;
      case WorkoutType.cardio:
        typeColor = Colors.orange.shade700;
        typeLabel = 'Кардіо';
        typeIcon = Icons.directions_run;
        break;
      case WorkoutType.stretching:
        typeColor = Colors.teal.shade700;
        typeLabel = 'Розтяжка';
        typeIcon = Icons.self_improvement;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showWorkoutDetailsSheet(context, session),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: typeColor.withAlpha(32),
                          child: Icon(typeIcon, size: 20, color: typeColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                DateFormatter.formatDate(session.date),
                                style: TextStyle(color: c.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: typeColor.withAlpha(28),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      typeLabel,
                      style: TextStyle(color: typeColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              if (session is StrengthWorkoutSession) ...[
                Text(
                  'Вправ: ${session.exercises.length} • Загалом сетів: ${session.exercises.fold<int>(0, (sum, e) => sum + e.sets.length)}'
                  '${session.durationMinutes != null ? ' • ${session.durationMinutes} хв' : ''}',
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
                if (session.notes != null && session.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Нотатки: ${session.notes}',
                    style: TextStyle(
                      fontSize: 12,
                      color: c.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: session.exercises.map((e) {
                    return Chip(
                      label: Text(e.name, style: TextStyle(fontSize: 11, color: c.textPrimary)),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      backgroundColor: c.elevatedBg,
                      side: BorderSide(color: c.border),
                    );
                  }).toList(),
                ),
              ] else if (session is CardioWorkoutSession) ...[
                Text(
                  session.distanceInKm > 0
                      ? 'Дистанція: ${session.distanceInKm} км • Тривалість: ${session.durationMinutes} хв'
                      : 'Тривалість: ${session.durationMinutes} хв',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textSecondary),
                ),
              ] else if (session is StretchingWorkoutSession) ...[
                Text(
                  'Зона м\'язів: ${session.targetMuscleGroup} • Тривалість: ${session.durationMinutes} хв',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textSecondary),
                ),
              ],
              if (session.caloriesBurned != null ||
                  session.avgHeartRate != null ||
                  session.trainingLoadIndex != null ||
                  (session.notes != null && session.notes!.contains('годинника'))) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (session.caloriesBurned != null)
                      _MetricChip(
                        icon: Icons.local_fire_department,
                        iconColor: c.orangeAccent,
                        bgColor: c.orangeAccent.withAlpha(24),
                        borderColor: c.orangeAccent.withAlpha(80),
                        textColor: c.isDark ? const Color(0xFFFDBA74) : c.orangeAccent,
                        label: '${session.caloriesBurned} ккал',
                      ),
                    if (session.avgHeartRate != null)
                      _MetricChip(
                        icon: Icons.favorite,
                        iconColor: c.pinkAccent,
                        bgColor: c.pinkAccent.withAlpha(24),
                        borderColor: c.pinkAccent.withAlpha(80),
                        textColor: c.isDark ? const Color(0xFFF9A8D4) : c.pinkAccent,
                        label: '${session.avgHeartRate} bpm',
                      ),
                    if (session.trainingLoadIndex != null)
                      _MetricChip(
                        icon: Icons.bolt,
                        iconColor: c.primarySoft,
                        bgColor: c.primaryAccent.withAlpha(26),
                        borderColor: c.primaryAccent.withAlpha(90),
                        textColor: c.primarySoft,
                        label: 'Навант.: ${session.trainingLoadIndex!.toStringAsFixed(1)}/10 (${session.trainingLoadLabel})',
                      ),
                    if (session.notes != null && session.notes!.contains('годинника'))
                      _MetricChip(
                        icon: Icons.watch,
                        iconColor: c.mintAccent,
                        bgColor: c.mintAccent.withAlpha(24),
                        borderColor: c.mintAccent.withAlpha(80),
                        textColor: c.mintAccent,
                        label: 'з годинника ⌚',
                      ),
                  ],
                ),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, color: AppTheme.primaryColor, size: 20),
                    tooltip: 'Детальний огляд (Око)',
                    onPressed: () => showWorkoutDetailsSheet(context, session),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor, size: 20),
                    tooltip: 'Редагувати тренування',
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                    tooltip: 'Видалити тренування',
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final String label;

  const _MetricChip({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }
}
