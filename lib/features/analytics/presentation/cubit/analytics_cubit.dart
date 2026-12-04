import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../health/domain/entities/sleep_session.dart';
import '../../domain/entities/sleep_analytics.dart';
import '../../domain/services/sleep_analytics_calculator.dart';
import '../../domain/usecases/get_sleep_analytics_usecase.dart';
import 'analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  final GetSleepAnalyticsSessionsUseCase getSleepAnalyticsSessionsUseCase;

  AnalyticsPeriod _currentPeriod = AnalyticsPeriod.week;
  List<SleepSession>? _cached30DaySessions;
  DateTime? _lastFetchTime;

  AnalyticsCubit({
    required this.getSleepAnalyticsSessionsUseCase,
  }) : super(AnalyticsInitial());

  AnalyticsPeriod get currentPeriod => _currentPeriod;

  Future<void> loadAnalytics({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cached30DaySessions != null &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!).inMinutes < 5) {
      _emitCalculated();
      return;
    }

    emit(AnalyticsLoading());
    try {
      _cached30DaySessions = await getSleepAnalyticsSessionsUseCase(days: 30);
      _lastFetchTime = DateTime.now();
      _emitCalculated();
    } catch (e) {
      emit(AnalyticsError('Не вдалося сформувати аналітику сну: $e'));
    }
  }

  void changePeriod(AnalyticsPeriod period) {
    _currentPeriod = period;
    if (_cached30DaySessions == null) {
      loadAnalytics();
      return;
    }
    _emitCalculated();
  }

  void selectDayIndex(int? index) {
    final current = state;
    if (current is! AnalyticsLoaded) return;
    emit(AnalyticsLoaded(
      sleepAnalytics: current.sleepAnalytics,
      selectedDayIndex: current.selectedDayIndex == index ? null : index,
    ));
  }

  void _emitCalculated() {
    final sessions = _cached30DaySessions ?? const [];
    final analytics = SleepAnalyticsCalculator.analyzePeriod(
      period: _currentPeriod,
      allSessionsIn30Days: sessions,
      now: DateTime.now(),
    );

    int? latestIndex;
    for (int i = analytics.dailyPoints.length - 1; i >= 0; i--) {
      if (analytics.dailyPoints[i].analysis != null) {
        latestIndex = i;
        break;
      }
    }

    emit(AnalyticsLoaded(
      sleepAnalytics: analytics,
      selectedDayIndex: latestIndex,
    ));
  }
}
