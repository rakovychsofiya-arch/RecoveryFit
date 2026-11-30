import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/usecases/get_daily_health_usecase.dart';
import '../../domain/usecases/get_sleep_sessions_usecase.dart';
import 'health_state.dart';

class HealthCubit extends Cubit<HealthState> {
  final GetDailyHealthUseCase getDailyHealthUseCase;
  final GetSleepSessionsUseCase getSleepSessionsUseCase;

  HealthCubit({
    required this.getDailyHealthUseCase,
    required this.getSleepSessionsUseCase,
  }) : super(HealthInitial());

  Future<void> fetchTodayHealth() => fetchHealthForDate(DateTime.now());

  Future<void> fetchHealthForDate(DateTime date) async {
    emit(HealthLoading());
    try {
      final now = DateTime.now();
      final bool isToday = date.year == now.year && date.month == now.month && date.day == now.day;

      final startOfDay = DateTime(date.year, date.month, date.day);
      // Вікно для сну за добу: від 18:00 дня напередодні
      final sleepWindowStart = startOfDay.subtract(const Duration(hours: 6));
      final sleepWindowEnd = isToday ? now : startOfDay.add(const Duration(hours: 18));

      final metric = await getDailyHealthUseCase(date) ??
          HealthMetric(date: date, stepsCount: 0, activeCalories: 0);

      final sleepSessions = await getSleepSessionsUseCase(
        startDate: sleepWindowStart,
        endDate: sleepWindowEnd,
      );

      emit(HealthLoaded(
        metric: metric,
        sleepSessions: sleepSessions,
        selectedDate: date,
      ));
    } catch (e) {
      emit(HealthError('Не вдалося завантажити дані: $e'));
    }
  }
}
