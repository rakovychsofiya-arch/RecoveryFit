import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_toggle_button.dart';
import '../cubit/analytics_cubit.dart';
import '../cubit/analytics_state.dart';
import '../widgets/sleep_insights_card.dart';
import '../widgets/sleep_methodology_card.dart';
import '../widgets/sleep_period_chart.dart';
import '../widgets/sleep_period_summary_card.dart';

class SleepAnalyticsPage extends StatefulWidget {
  const SleepAnalyticsPage({super.key});

  @override
  State<SleepAnalyticsPage> createState() => _SleepAnalyticsPageState();
}

class _SleepAnalyticsPageState extends State<SleepAnalyticsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<AnalyticsCubit>();
    if (cubit.state is AnalyticsInitial) {
      cubit.loadAnalytics();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Аналітика сну'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити аналітику',
            onPressed: () => context.read<AnalyticsCubit>().loadAnalytics(forceRefresh: true),
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          if (state is AnalyticsLoading || state is AnalyticsInitial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Аналізуємо дані сну за останні 30 днів...',
                    style: TextStyle(color: c.textSecondary),
                  ),
                ],
              ),
            );
          }

          if (state is AnalyticsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 56, color: c.coralAlert),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<AnalyticsCubit>().loadAnalytics(forceRefresh: true),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is AnalyticsLoaded) {
            final analytics = state.sleepAnalytics;
            final cubit = context.read<AnalyticsCubit>();

            return RefreshIndicator(
              onRefresh: () => cubit.loadAnalytics(forceRefresh: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SleepPeriodSummaryCard(
                    analytics: analytics,
                    onPeriodChanged: cubit.changePeriod,
                  ),
                  const SizedBox(height: 16),
                  SleepPeriodChartCard(
                    analytics: analytics,
                    selectedDayIndex: state.selectedDayIndex,
                    onSelectDay: cubit.selectDayIndex,
                  ),
                  const SizedBox(height: 16),
                  SleepInsightsCard(insights: analytics.insights),
                  const SizedBox(height: 16),
                  SleepMethodologyCard(analytics: analytics),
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
