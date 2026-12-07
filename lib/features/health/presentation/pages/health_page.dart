import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../analytics/presentation/cubit/analytics_cubit.dart';
import '../../../analytics/presentation/cubit/readiness_acwr_cubit.dart';
import '../../../analytics/presentation/cubit/recovery_calendar_cubit.dart';
import '../cubit/health_cubit.dart';
import '../cubit/health_state.dart';
import '../widgets/daily_activity_card.dart';
import '../widgets/health_date_selector.dart';
import '../widgets/health_source_banner.dart';
import '../widgets/sleep_session_card.dart';

class HealthPage extends StatelessWidget {
  final VoidCallback? onOpenAnalytics;

  const HealthPage({super.key, this.onOpenAnalytics});

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Показники здоров\'я'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити дані',
            onPressed: () {
              context.read<HealthCubit>().refresh();
            },
          ),
          BlocBuilder<HealthCubit, HealthState>(
            builder: (context, state) {
              final bool isDemo = state is HealthLoaded && state.isDemoMode;
              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                tooltip: 'Джерело даних здоров\'я',
                onSelected: (value) async {
                  final nextDemo = value == 'enable_demo';
                  await context.read<HealthCubit>().toggleDemoMode(nextDemo);
                  if (!context.mounted) return;
                  context.read<AnalyticsCubit>().loadAnalytics(forceRefresh: true);
                  context.read<RecoveryCalendarCubit>().refresh();
                  context.read<ReadinessAcwrCubit>().refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.primaryColor,
                      content: Text(
                        nextDemo
                            ? 'Увімкнено демо-дані сну, кроків та нічного пульсу.'
                            : 'Повернуто реальне джерело (${defaultTargetPlatform == TargetPlatform.iOS ? 'Apple Health' : 'Health Connect'}).',
                      ),
                    ),
                  );
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    value: isDemo ? 'disable_demo' : 'enable_demo',
                    child: Row(
                      children: [
                        Icon(
                          isDemo ? Icons.sensors_rounded : Icons.science_outlined,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isDemo
                              ? 'Вимкнути демо-дані здоров\'я'
                              : 'Демо-дані сну та кроків',
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<HealthCubit, HealthState>(
        builder: (context, state) {
          if (state is HealthInitial) {
            final sourceLabel =
                defaultTargetPlatform == TargetPlatform.iOS ? 'Apple Health' : 'Health Connect';
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.health_and_safety, size: 72, color: c.primaryAccent),
                  const SizedBox(height: 16),
                  Text(
                    'Дані $sourceLabel ще не завантажено',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => context.read<HealthCubit>().fetchTodayHealth(),
                    icon: const Icon(Icons.sync),
                    label: const Text('Синхронізувати з хмарою'),
                  ),
                ],
              ),
            );
          }

          if (state is HealthLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Зчитування даних про кроки та сон...'),
                ],
              ),
            );
          }

          if (state is HealthError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<HealthCubit>().refresh(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HealthLoaded) {
            final metric = state.metric;
            final selectedDate = state.selectedDate;

            return RefreshIndicator(
              onRefresh: () => context.read<HealthCubit>().refresh(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  HealthDateSelector(selectedDate: selectedDate),
                  DailyActivityCard(
                    steps: metric.stepsCount,
                    calories: metric.activeCalories,
                    selectedDate: selectedDate,
                    weeklySteps: state.weeklySteps,
                  ),
                  const SizedBox(height: 16),
                  SleepSessionCard(
                    sessions: state.sleepSessions,
                    selectedDate: selectedDate,
                    onOpenAnalytics: onOpenAnalytics,
                  ),
                  const SizedBox(height: 16),
                  HealthSourceBanner(isDemoMode: state.isDemoMode),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
