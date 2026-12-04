import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/workout_enums.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/entities/workout_set.dart';
import '../cubit/workout_history_cubit.dart';
import '../cubit/workout_history_state.dart';
import 'equipment_label.dart';

void showPastExercisePerformance(BuildContext context, String exerciseName) {
  final historyState = context.read<WorkoutHistoryCubit>().state;
  final List<Map<String, dynamic>> pastLogs = [];

  if (historyState is WorkoutHistoryLoaded) {
    for (var session in historyState.sessions) {
      if (session is StrengthWorkoutSession) {
        for (var exercise in session.exercises) {
          if (exercise.name.toLowerCase() == exerciseName.toLowerCase()) {
            pastLogs.add({
              'date': session.date,
              'sessionTitle': session.title,
              'equipment': exercise.equipment,
              'notes': exercise.notes,
              'sets': exercise.sets,
            });
          }
        }
      }
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final c = AppTheme.of(ctx);
      return Container(
      height: MediaQuery.of(ctx).size.height * 0.65,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.history, color: c.primaryAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        exerciseName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
          Text(
            'Історія попередніх тренувань та робочих ваг',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const Divider(height: 20),
          Expanded(
            child: pastLogs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline, size: 48, color: c.textMuted),
                        const SizedBox(height: 12),
                        const Text(
                          'Попередніх записів не знайдено',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Це ваше перше тренування з цією вправою. Завершіть його, і робочі ваги збережуться!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: pastLogs.length,
                    itemBuilder: (context, idx) {
                      final log = pastLogs[idx];
                      final date = log['date'] as DateTime;
                      final sets = log['sets'] as List<WorkoutSet>;
                      final notes = log['notes'] as String?;
                      final eq = log['equipment'] as EquipmentType;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: c.elevatedBg,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormatter.formatDate(date),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: c.primarySoft,
                                    ),
                                  ),
                                  Text(
                                    equipmentLabel(eq),
                                    style: TextStyle(fontSize: 11, color: c.textSecondary),
                                  ),
                                ],
                              ),
                              if (notes != null && notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '💬 "$notes"',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: sets.map((st) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: c.nestedBg,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: c.border),
                                    ),
                                    child: Text(
                                      eq == EquipmentType.bodyweight
                                          ? '#${st.setNumber}: ${st.reps} повт.'
                                          : '#${st.setNumber}: ${st.weight.toStringAsFixed(1).replaceAll('.0', '')} кг × ${st.reps}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
    },
  );
}
