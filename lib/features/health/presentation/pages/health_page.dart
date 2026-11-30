import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sleep_session.dart';
import '../cubit/health_cubit.dart';
import '../cubit/health_state.dart';

class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Показники здоров\'я'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Оновити дані',
            onPressed: () {
              context.read<HealthCubit>().fetchTodayHealth();
            },
          ),
        ],
      ),
      body: BlocBuilder<HealthCubit, HealthState>(
        builder: (context, state) {
          if (state is HealthInitial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.health_and_safety, size: 72, color: AppTheme.primaryColor),
                  const SizedBox(height: 16),
                  const Text(
                    'Дані Health Connect ще не завантажено',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      onPressed: () => context.read<HealthCubit>().fetchTodayHealth(),
                      child: const Text('Спробувати знову'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HealthLoaded) {
            final metric = state.metric;
            final sessions = state.sleepSessions;
            final selectedDate = state.selectedDate;

            return RefreshIndicator(
              onRefresh: () => context.read<HealthCubit>().fetchHealthForDate(selectedDate),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Перемикач дати (Стрілочки та вибір у календарі)
                  _buildDateSelector(context, selectedDate),

                  // 1. Картка активності (Кроки)
                  _buildStepsCard(metric.stepsCount, metric.activeCalories, selectedDate),
                  const SizedBox(height: 16),

                  // 2. Картка сну
                  _buildSleepCard(sessions, selectedDate),
                  const SizedBox(height: 16),

                  // 3. Інформаційна підказка
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Дані надходять у реальному часі через Google Health Connect із вашого смарт-годинника або фітнес-браслета.',
                              style: TextStyle(fontSize: 13, color: Colors.blue.shade900),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, DateTime selectedDate) {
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
            onTap: () => _pickDate(context, selectedDate),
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

  Future<void> _pickDate(BuildContext context, DateTime initialDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null && context.mounted) {
      context.read<HealthCubit>().fetchHealthForDate(picked);
    }
  }

  Widget _buildStepsCard(int steps, double calories, DateTime selectedDate) {
    const targetSteps = 10000;
    final progress = (steps / targetSteps).clamp(0.0, 1.0);
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_walk, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      isToday ? 'Активність за сьогодні' : 'Активність за ${DateFormatter.formatDate(selectedDate)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  '${(progress * 100).toInt()}% норми',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      '$steps',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text('Кроків', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
                Container(width: 1, height: 36, color: Colors.grey.shade300),
                Column(
                  children: [
                    Text(
                      calories.toStringAsFixed(0),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text('Активні ккал', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepCard(List<SleepSession> sessions, DateTime selectedDate) {
    final now = DateTime.now();
    final bool isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
    final String sleepTitle = isToday ? 'Сон за минулу ніч' : 'Сон за ${DateFormatter.formatDate(selectedDate)}';

    if (sessions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bedtime, color: Colors.indigo),
                  const SizedBox(width: 8),
                  Text(
                    sleepTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Сесій сну не знайдено або дані ще синхронізуються.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    // Визначаємо основний нічний сон (найбільш тривала сесія) та можливий денний сон
    final nightSleep = sessions.reduce((curr, next) => curr.totalDuration > next.totalDuration ? curr : next);
    final dayNaps = sessions.where((s) => s != nightSleep).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Головна картка: Нічний сон
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bedtime, color: Colors.indigo),
                        const SizedBox(width: 8),
                        Text(
                          sleepTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      DateFormatter.formatDuration(nightSleep.totalDuration),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'з ${DateFormatter.formatTime(nightSleep.startTime)} до ${DateFormatter.formatTime(nightSleep.endTime)}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPhaseItem('Глибокий', nightSleep.deepSleep, Colors.blue.shade800),
                    _buildPhaseItem('Швидкий (REM)', nightSleep.remSleep, Colors.purple),
                    _buildPhaseItem('Легкий', nightSleep.lightSleep, Colors.teal),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Додаткові картки: Денний сон (якщо зафіксовано на годиннику)
        for (var nap in dayNaps) ...[
          const SizedBox(height: 12),
          Card(
            color: Colors.amber.shade50.withAlpha(120),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.wb_sunny_outlined, color: Colors.orange.shade800, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'Денний сон (дрімота)',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Text(
                        DateFormatter.formatDuration(nap.totalDuration),
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'з ${DateFormatter.formatTime(nap.startTime)} до ${DateFormatter.formatTime(nap.endTime)}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                  if (nap.deepSleep > Duration.zero || nap.remSleep > Duration.zero) ...[
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPhaseItem('Глибокий', nap.deepSleep, Colors.blue.shade800),
                        _buildPhaseItem('Швидкий (REM)', nap.remSleep, Colors.purple),
                        _buildPhaseItem('Легкий', nap.lightSleep, Colors.teal),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhaseItem(String label, Duration duration, Color color) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: 6),
        Text(
          DateFormatter.formatDuration(duration),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
