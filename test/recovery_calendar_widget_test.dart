import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/core/theme/app_theme.dart';
import 'package:my_android_app/features/analytics/domain/entities/recovery_calendar.dart';
import 'package:my_android_app/features/analytics/presentation/widgets/recovery_calendar_card.dart';

void main() {
  testWidgets('RecoveryCalendarCard displays legend, handles day tap and builds in both themes',
      (tester) async {
    int? tappedDay;

    final days = List.generate(31, (i) {
      final d = i + 1;
      if (d == 1) {
        return RecoveryCalendarDay(
          date: DateTime(2026, 12, 1),
          dayNumber: 1,
          isFuture: false,
          sleepQuality: SleepQualityLevel.good,
          activityKind: CalendarDayActivityKind.workout,
          sleepScore: 91,
          sleepDuration: const Duration(hours: 8),
          steps: 8500,
          workoutsCount: 1,
          workoutTitles: const ['Груди + Трицепс'],
          statusTag: 'Ідеальний баланс',
          summaryText: 'Сон 8г 0хв (91/100) — чудовий баланс!',
        );
      }
      if (d == 2) {
        return RecoveryCalendarDay(
          date: DateTime(2026, 12, 2),
          dayNumber: 2,
          isFuture: false,
          sleepQuality: SleepQualityLevel.good,
          activityKind: CalendarDayActivityKind.calmRest,
          sleepScore: 86,
          sleepDuration: const Duration(hours: 7, minutes: 50),
          steps: 3400,
          workoutsCount: 0,
          workoutTitles: const [],
          statusTag: 'Якісний відпочинок',
          summaryText: 'Гарний день відновлення та суперкомпенсації!',
        );
      }
      return RecoveryCalendarDay(
        date: DateTime(2026, 12, d),
        dayNumber: d,
        isFuture: d > 5,
        sleepQuality: SleepQualityLevel.none,
        activityKind: CalendarDayActivityKind.empty,
        steps: 0,
        workoutsCount: 0,
        workoutTitles: const [],
        statusTag: 'Немає даних',
        summaryText: 'Немає даних',
      );
    });

    final monthData = RecoveryCalendarMonth(
      month: DateTime(2026, 12, 1),
      days: days,
      trainedDaysCount: 1,
      goodSleepDaysCount: 2,
      qualityRestDaysCount: 1,
      overloadRiskDaysCount: 0,
    );

    Widget buildHarness(ThemeData theme) {
      return MaterialApp(
        theme: theme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RecoveryCalendarCard(
              currentMonth: DateTime(2026, 12, 1),
              canGoNext: false,
              isLoading: false,
              monthData: monthData,
              selectedDayNumber: 2,
              onPreviousMonth: () {},
              onNextMonth: () {},
              onSelectDay: (day) => tappedDay = day,
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildHarness(AppTheme.darkTheme));
    expect(find.text('Грудень 2026'), findsOneWidget);
    expect(find.text('Нормальний 7+г'), findsOneWidget);
    expect(find.text('Помірний 6-7г'), findsOneWidget);
    expect(find.text('Недосип <6г'), findsOneWidget);
    expect(find.text('Без даних сну'), findsOneWidget);
    expect(find.text('Тренування'), findsOneWidget);
    expect(find.text('Відпочинок'), findsOneWidget);
    expect(find.text('Якісний відпочинок'), findsOneWidget);
    expect(find.textContaining('суперкомпенсації'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pump();
    expect(tappedDay, 1);

    // Перевірка світлої теми на коректне будування
    await tester.pumpWidget(buildHarness(AppTheme.lightTheme));
    await tester.pump();
    expect(find.text('Грудень 2026'), findsOneWidget);
  });
}
