import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/workout_session.dart';
import 'cardio_details_card.dart';
import 'history_exercise_detail_card.dart';
import 'strength_summary_card.dart';
import 'stretching_details_card.dart';

void showWorkoutDetailsSheet(BuildContext context, WorkoutSession session) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final c = AppTheme.of(ctx);
      return Container(
      height: MediaQuery.of(ctx).size.height * 0.85,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      '${DateFormatter.formatDate(session.date)} • ${DateFormatter.formatTime(session.date)}',
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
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
          const Divider(height: 20),
          Expanded(
            child: ListView(
              children: [
                if (session is StrengthWorkoutSession) ...[
                  StrengthSummaryCard(session: session),
                  const SizedBox(height: 16),
                  const Text(
                    'Вправи та виконані підходи:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  for (int i = 0; i < session.exercises.length; i++)
                    HistoryExerciseDetailCard(
                      exercise: session.exercises[i],
                      index: i + 1,
                    ),
                ] else if (session is CardioWorkoutSession) ...[
                  CardioDetailsCard(session: session),
                ] else if (session is StretchingWorkoutSession) ...[
                  StretchingDetailsCard(session: session),
                ],
                if (session.notes != null && session.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: c.amberAccent.withAlpha(c.isDark ? 24 : 20),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.notes, color: c.amberAccent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Загальні нотатки: ${session.notes}',
                              style: TextStyle(
                                fontSize: 13,
                                color: c.isDark ? const Color(0xFFFDE68A) : c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    },
  );
}
