import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/health_metric.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/usecases/get_daily_health_usecase.dart';
import '../../domain/usecases/get_sleep_sessions_usecase.dart';
import 'health_state.dart';

class HealthCubit extends Cubit<HealthState> {
  final GetDailyHealthUseCase getDailyHealthUseCase;
  final GetSleepSessionsUseCase getSleepSessionsUseCase;
  final HealthRepository? healthRepository;

  DateTime _viewDate = DateTime.now();

  HealthCubit({
    required this.getDailyHealthUseCase,
    required this.getSleepSessionsUseCase,
    this.healthRepository,
  }) : super(HealthInitial());

  Future<void> fetchTodayHealth() => fetchHealthForDate(DateTime.now());

  /// Повторно читає день, який зараз відкритий. Не скидає вибір на сьогодні.
  Future<void> refresh() => fetchHealthForDate(_viewDate);

  Future<void> fetchHealthForDate(DateTime date) async {
    _viewDate = date;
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

      final List<HealthMetric> weeklySteps = healthRepository != null
          ? await healthRepository!.getWeeklySteps(date, days: 7)
          : const [];

      final bool isDemo = healthRepository != null
          ? await healthRepository!.isDemoHealthEnabled()
          : false;

      emit(HealthLoaded(
        metric: metric,
        weeklySteps: weeklySteps,
        sleepSessions: sleepSessions,
        selectedDate: date,
        isDemoMode: isDemo,
      ));
    } catch (e) {
      emit(HealthError('Не вдалося завантажити дані: $e'));
    }
  }

  Future<void> toggleDemoMode(bool enabled) async {
    if (healthRepository == null) return;
    await healthRepository!.setDemoHealthEnabled(enabled);
    await fetchHealthForDate(_viewDate);
  }
}
