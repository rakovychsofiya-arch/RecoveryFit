import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../analytics/presentation/cubit/readiness_acwr_cubit.dart';
import '../../../analytics/presentation/cubit/recovery_calendar_cubit.dart';
import '../../domain/services/demo_workouts_builder.dart';
import '../cubit/workout_history_cubit.dart';
import '../cubit/workout_history_state.dart';
import '../widgets/edit_workout_dialog.dart';
import '../widgets/history_date_filter_banner.dart';
import '../widgets/history_session_card.dart';

class WorkoutHistoryPage extends StatefulWidget {
  const WorkoutHistoryPage({super.key});

  @override
  State<WorkoutHistoryPage> createState() => _WorkoutHistoryPageState();
}

class _WorkoutHistoryPageState extends State<WorkoutHistoryPage> {
  DateTime? _selectedDateFilter;

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія тренувань'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: Icon(
              Icons.calendar_month,
              color: _selectedDateFilter != null ? Colors.amberAccent : Colors.white,
            ),
            tooltip: _selectedDateFilter != null ? 'Фільтр за датою (активний)' : 'Обрати дату тренування',
            onPressed: () => _pickFilterDate(context),
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Синхронізувати з годинником',
            onPressed: () => _handleSync(context),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Демо-дані для аналітики',
            onSelected: (value) async {
              if (value == 'seed_demo') {
                final count = await context.read<WorkoutHistoryCubit>().seedDemoWorkouts();
                if (!context.mounted) return;
                context.read<RecoveryCalendarCubit>().refresh();
                context.read<ReadinessAcwrCubit>().refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.primaryColor,
                    content: Text(
                      'Додано $count демо-тренувань (каліброваних під ваші робочі ваги)!',
                    ),
                  ),
                );
              } else if (value == 'clear_demo') {
                final removed = await context.read<WorkoutHistoryCubit>().clearDemoWorkouts();
                if (!context.mounted) return;
                context.read<RecoveryCalendarCubit>().refresh();
                context.read<ReadinessAcwrCubit>().refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      removed > 0
                          ? 'Видалено $removed демо-тренувань (ваші власні дані збережено).'
                          : 'Демо-тренувань не знайдено.',
                    ),
                  ),
                );
              }
            },
            itemBuilder: (ctx) {
              final histState = context.read<WorkoutHistoryCubit>().state;
              final hasDemo = histState is WorkoutHistoryLoaded &&
                  histState.sessions.any((s) => DemoWorkoutsBuilder.isDemoId(s.id));
              return [
                const PopupMenuItem<String>(
                  value: 'seed_demo',
                  child: Row(
                    children: [
                      Icon(Icons.auto_graph_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('Додати демо-тренування'),
                    ],
                  ),
                ),
                if (hasDemo)
                  const PopupMenuItem<String>(
                    value: 'clear_demo',
                    child: Row(
                      children: [
                        Icon(Icons.cleaning_services_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Очистити демо-дані'),
                      ],
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
      body: BlocBuilder<WorkoutHistoryCubit, WorkoutHistoryState>(
        builder: (context, state) {
          if (state is WorkoutHistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WorkoutHistoryLoaded) {
            if (state.sessions.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 72, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'Історія тренувань порожня',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Проведіть своє перше тренування або натисніть кнопку синхронізації вгорі для імпорту з годинника.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _handleSync(context),
                        icon: const Icon(Icons.sync),
                        label: const Text('Синхронізувати з годинником'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final displayedSessions = _selectedDateFilter == null
                ? state.sessions
                : state.sessions.where((s) =>
                    s.date.year == _selectedDateFilter!.year &&
                    s.date.month == _selectedDateFilter!.month &&
                    s.date.day == _selectedDateFilter!.day).toList();

            return RefreshIndicator(
              onRefresh: () => _handleSync(context),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_selectedDateFilter != null)
                    HistoryDateFilterBanner(
                      date: _selectedDateFilter!,
                      onClear: () {
                        setState(() {
                          _selectedDateFilter = null;
                        });
                      },
                    ),
                  if (displayedSessions.isEmpty && _selectedDateFilter != null)
                    Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(Icons.event_busy, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'На ${DateFormatter.formatDate(_selectedDateFilter!)} тренувань не знайдено.',
                            style: TextStyle(color: c.textSecondary, fontSize: 15),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedDateFilter = null;
                              });
                            },
                            child: const Text('Показати всі тренування'),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var session in displayedSessions)
                      HistorySessionCard(
                        session: session,
                        onEdit: () => showEditWorkoutDialog(context, session),
                        onDelete: () => _confirmDelete(context, session.id),
                      ),
                ],
              ),
            );
          }

          if (state is WorkoutHistoryError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Future<void> _pickFilterDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateFilter ?? DateTime.now(),
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _selectedDateFilter = picked;
      });
    }
  }

  Future<void> _handleSync(BuildContext context) async {
    final cubit = context.read<WorkoutHistoryCubit>();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('Синхронізація з годинником...'),
          ],
        ),
        duration: Duration(milliseconds: 1500),
      ),
    );

    final result = await cubit.syncWithHealthConnect();
    if (!context.mounted) return;

    if (result != null) {
      if (result.hasChanges) {
        final List<String> details = [];
        if (result.enrichedCount > 0) {
          details.add('додано пульс/калорії для ${result.enrichedCount} тренувань');
        }
        if (result.importedCount > 0) {
          details.add('імпортовано ${result.importedCount} тренувань з годинника');
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.primaryColor,
            content: Text('⌚ Готово! ${details.join(", ")}.'),
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⌚ Дані актуальні: нових тренувань на годиннику не виявлено.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити запис?'),
        content: const Text('Це тренування буде назавжди видалено з історії.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<WorkoutHistoryCubit>().deleteWorkout(id);
            },
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
  }
}
