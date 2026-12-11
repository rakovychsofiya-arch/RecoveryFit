import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../../../../core/utils/date_formatter.dart';
import '../cubit/analytics_cubit.dart';
import '../cubit/analytics_state.dart';
import '../cubit/readiness_acwr_cubit.dart';
import '../cubit/readiness_acwr_state.dart';
import '../cubit/recovery_calendar_cubit.dart';
import '../cubit/recovery_calendar_state.dart';
import '../widgets/analytics_hub_button.dart';
import '../widgets/recovery_calendar_card.dart';
import 'exercise_progress_page.dart';
import 'muscle_balance_page.dart';
import 'readiness_acwr_page.dart';
import 'sleep_analytics_page.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<AnalyticsCubit>();
    if (cubit.state is AnalyticsInitial) {
      cubit.loadAnalytics();
    }
    final calendarCubit = context.read<RecoveryCalendarCubit>();
    if (calendarCubit.state is RecoveryCalendarInitial) {
      calendarCubit.loadMonth(DateTime.now());
    }
    final readinessCubit = context.read<ReadinessAcwrCubit>();
    if (readinessCubit.state is ReadinessAcwrInitial) {
      readinessCubit.load();
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      context.read<RecoveryCalendarCubit>().refresh(),
      context.read<AnalyticsCubit>().loadAnalytics(forceRefresh: true),
      context.read<ReadinessAcwrCubit>().refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Аналітика'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити календар та аналітику',
            onPressed: _refreshAll,
          ),
        ],
      ),
      body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          String sleepSubtitle = 'Оцінка сну, графік за 7 / 14 / 30 днів та висновки';
          if (state is AnalyticsLoaded && state.sleepAnalytics.hasData) {
            final a = state.sleepAnalytics;
            sleepSubtitle =
                '${a.period.label}: сер. бал ${a.averageScore}/100 • ${DateFormatter.formatDuration(a.averageDuration)}';
          }

          return RefreshIndicator(
            onRefresh: _refreshAll,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Календар балансу навантаження та відновлення
                BlocBuilder<RecoveryCalendarCubit, RecoveryCalendarState>(
                  builder: (context, calState) {
                    final calCubit = context.read<RecoveryCalendarCubit>();
                    return RecoveryCalendarCard(
                      currentMonth: calCubit.currentMonth,
                      canGoNext: calCubit.canGoNext,
                      isLoading: calState is RecoveryCalendarLoading ||
                          calState is RecoveryCalendarInitial,
                      errorMessage:
                          calState is RecoveryCalendarError ? calState.message : null,
                      monthData:
                          calState is RecoveryCalendarLoaded ? calState.monthData : null,
                      selectedDayNumber: calState is RecoveryCalendarLoaded
                          ? calState.selectedDayNumber
                          : null,
                      onPreviousMonth: calCubit.previousMonth,
                      onNextMonth: calCubit.nextMonth,
                      onSelectDay: calCubit.selectDay,
                      onRetry: calCubit.refresh,
                    );
                  },
                ),

                const SizedBox(height: 20),

                Text(
                  'Модулі аналітики',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'Оберіть напрямок для детального аналізу відновлення та тренувань',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
              ),
              const SizedBox(height: 16),

              // Головна кнопка-банер: АНАЛІТИКА СНУ > (як на макеті користувача)
              AnalyticsHubButton(
                title: 'АНАЛІТИКА СНУ',
                subtitle: sleepSubtitle,
                icon: Icons.area_chart_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SleepAnalyticsPage()),
                  );
                },
              ),

              const SizedBox(height: 14),

              // Модуль силового прогресу: ПРОГРЕС У ВПРАВАХ >
              AnalyticsHubButton(
                title: 'ПРОГРЕС У ВПРАВАХ',
                subtitle: 'Робоча вага, повторення, можливий максимум (1ПМ) та підказки',
                icon: Icons.show_chart_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ExerciseProgressPage()),
                  );
                },
              ),

              const SizedBox(height: 14),

              // Модуль готовності та безпеки прогресу: ГОТОВНІСТЬ І БЕЗПЕКА (ACWR) >
              BlocBuilder<ReadinessAcwrCubit, ReadinessAcwrState>(
                builder: (context, rState) {
                  String readinessSubtitle =
                      'Готовність до навантаження (0–100%) та баланс темпу ACWR 7/28 днів';
                  if (rState is ReadinessAcwrLoaded) {
                    final r = rState.analytics.readiness;
                    final acwr = rState.analytics.currentAcwr;
                    final parts = <String>[];
                    if (r.score != null) {
                      parts.add('Готовність ${r.score}% (${r.level!.label})');
                    }
                    if (acwr != null) {
                      parts.add('ACWR ${acwr.toStringAsFixed(2)} • ${rState.analytics.acwrZone.label}');
                    }
                    if (parts.isNotEmpty) {
                      readinessSubtitle = parts.join(' • ');
                    }
                  }
                  return AnalyticsHubButton(
                    title: 'ГОТОВНІСТЬ І НАВАНТАЖЕННЯ (ACWR)',
                    subtitle: readinessSubtitle,
                    icon: Icons.shield_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ReadinessAcwrPage()),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 14),

              // Модуль м'язового балансу: БАЛАНС М'ЯЗІВ >
              AnalyticsHubButton(
                title: 'БАЛАНС М\'ЯЗІВ',
                subtitle: 'Павутинка навантаження по групах м\'язів та виявлення дисбалансів',
                icon: Icons.radar_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MuscleBalancePage()),
                  );
                },
              ),
            ],
          ),
        );
        },
      ),
    );
  }
}
