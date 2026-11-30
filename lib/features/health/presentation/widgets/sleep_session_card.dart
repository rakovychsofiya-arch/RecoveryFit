import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/sleep_session.dart';

class SleepSessionCard extends StatelessWidget {
  final List<SleepSession> sessions;
  final DateTime selectedDate;

  const SleepSessionCard({
    super.key,
    required this.sessions,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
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

    final nightSleep = sessions.reduce((curr, next) => curr.totalDuration > next.totalDuration ? curr : next);
    final dayNaps = sessions.where((s) => s != nightSleep).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                    _SleepPhaseItem(label: 'Глибокий', duration: nightSleep.deepSleep, color: Colors.blue.shade800),
                    _SleepPhaseItem(label: 'Швидкий (REM)', duration: nightSleep.remSleep, color: Colors.purple),
                    _SleepPhaseItem(label: 'Легкий', duration: nightSleep.lightSleep, color: Colors.teal),
                  ],
                ),
              ],
            ),
          ),
        ),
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
                        _SleepPhaseItem(label: 'Глибокий', duration: nap.deepSleep, color: Colors.blue.shade800),
                        _SleepPhaseItem(label: 'Швидкий (REM)', duration: nap.remSleep, color: Colors.purple),
                        _SleepPhaseItem(label: 'Легкий', duration: nap.lightSleep, color: Colors.teal),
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
}

class _SleepPhaseItem extends StatelessWidget {
  final String label;
  final Duration duration;
  final Color color;

  const _SleepPhaseItem({
    required this.label,
    required this.duration,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
