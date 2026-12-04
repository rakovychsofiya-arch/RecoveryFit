import 'package:equatable/equatable.dart';
import '../../domain/entities/recovery_calendar.dart';

abstract class RecoveryCalendarState extends Equatable {
  const RecoveryCalendarState();

  @override
  List<Object?> get props => [];
}

class RecoveryCalendarInitial extends RecoveryCalendarState {}

class RecoveryCalendarLoading extends RecoveryCalendarState {
  final DateTime month;

  const RecoveryCalendarLoading(this.month);

  @override
  List<Object?> get props => [month];
}

class RecoveryCalendarLoaded extends RecoveryCalendarState {
  final RecoveryCalendarMonth monthData;
  final int? selectedDayNumber;

  const RecoveryCalendarLoaded({
    required this.monthData,
    this.selectedDayNumber,
  });

  RecoveryCalendarDay? get selectedDay {
    if (selectedDayNumber == null) return null;
    for (final day in monthData.days) {
      if (day.dayNumber == selectedDayNumber) return day;
    }
    return null;
  }

  @override
  List<Object?> get props => [monthData, selectedDayNumber];
}

class RecoveryCalendarError extends RecoveryCalendarState {
  final DateTime month;
  final String message;

  const RecoveryCalendarError({
    required this.month,
    required this.message,
  });

  @override
  List<Object?> get props => [month, message];
}
