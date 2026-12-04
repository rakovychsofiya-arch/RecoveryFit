import '../../../health/domain/entities/sleep_session.dart';
import '../../../health/domain/repositories/health_repository.dart';

class GetSleepAnalyticsSessionsUseCase {
  final HealthRepository healthRepository;

  GetSleepAnalyticsSessionsUseCase(this.healthRepository);

  Future<List<SleepSession>> call({int days = 30}) async {
    final now = DateTime.now();
    // Починаємо на день раніше о 18:00, щоб перша ніч періоду захопилась повністю
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days, hours: 6));
    return await healthRepository.getSleepSessions(
      startDate: start,
      endDate: now,
    );
  }
}
