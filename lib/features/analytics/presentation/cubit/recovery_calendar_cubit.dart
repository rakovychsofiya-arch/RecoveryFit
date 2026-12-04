import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/recovery_calendar.dart';
import '../../domain/usecases/get_recovery_calendar_usecase.dart';
import 'recovery_calendar_state.dart';

class RecoveryCalendarCubit extends Cubit<RecoveryCalendarState> {
  final GetRecoveryCalendarUseCase getRecoveryCalendarUseCase;

  DateTime _currentMonth;
  final Map<String, RecoveryCalendarMonth> _cache = {};

  RecoveryCalendarCubit({
    required this.getRecoveryCalendarUseCase,
    DateTime? initialMonth,
  })  : _currentMonth = DateTime(
          (initialMonth ?? DateTime.now()).year,
          (initialMonth ?? DateTime.now()).month,
          1,
        ),
        super(RecoveryCalendarInitial());

  DateTime get currentMonth => _currentMonth;

  bool get canGoNext {
    final now = DateTime.now();
    return _currentMonth.year < now.year ||
        (_currentMonth.year == now.year && _currentMonth.month < now.month);
  }

  Future<void> loadMonth(DateTime month, {bool forceRefresh = false}) async {
    final normalized = DateTime(month.year, month.month, 1);
    _currentMonth = normalized;
    final key = _monthKey(normalized);

    if (!forceRefresh && _cache.containsKey(key)) {
      _emitLoaded(_cache[key]!);
      return;
    }

    emit(RecoveryCalendarLoading(normalized));
    try {
      final data = await getRecoveryCalendarUseCase(normalized);
      _cache[key] = data;
      // Перевіряємо, чи користувач уже не перемкнув місяць за час завантаження
      if (_monthKey(_currentMonth) == key) {
        _emitLoaded(data);
      }
    } catch (e) {
      if (_monthKey(_currentMonth) == key) {
        emit(RecoveryCalendarError(
          month: normalized,
          message: 'Не вдалося завантажити календар: $e',
        ));
      }
    }
  }

  Future<void> previousMonth() {
    return loadMonth(DateTime(_currentMonth.year, _currentMonth.month - 1, 1));
  }

  Future<void> nextMonth() {
    if (!canGoNext) return Future.value();
    return loadMonth(DateTime(_currentMonth.year, _currentMonth.month + 1, 1));
  }

  Future<void> refresh() {
    return loadMonth(_currentMonth, forceRefresh: true);
  }

  void selectDay(int dayNumber) {
    final current = state;
    if (current is! RecoveryCalendarLoaded) return;
    emit(RecoveryCalendarLoaded(
      monthData: current.monthData,
      selectedDayNumber: current.selectedDayNumber == dayNumber ? null : dayNumber,
    ));
  }

  void _emitLoaded(RecoveryCalendarMonth data) {
    int? defaultDay;
    for (int i = data.days.length - 1; i >= 0; i--) {
      if (!data.days[i].isFuture && data.days[i].hasAnyData) {
        defaultDay = data.days[i].dayNumber;
        break;
      }
    }
    if (defaultDay == null) {
      final now = DateTime.now();
      if (data.month.year == now.year && data.month.month == now.month) {
        defaultDay = now.day;
      }
    }
    emit(RecoveryCalendarLoaded(
      monthData: data,
      selectedDayNumber: defaultDay,
    ));
  }

  String _monthKey(DateTime m) => '${m.year}-${m.month.toString().padLeft(2, '0')}';
}
