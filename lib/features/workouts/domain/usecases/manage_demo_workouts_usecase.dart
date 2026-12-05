import '../repositories/workout_repository.dart';
import '../services/demo_workouts_builder.dart';

class ManageDemoWorkoutsUseCase {
  final WorkoutRepository workoutRepository;

  ManageDemoWorkoutsUseCase({required this.workoutRepository});

  Future<int> seedDemoWorkouts() async {
    final existingWorkouts = await workoutRepository.getWorkouts();
    final existingTemplates = await workoutRepository.getTemplates();

    // Видаляємо попередні демо-записи, щоб не плодити дублікати
    for (final w in existingWorkouts) {
      if (DemoWorkoutsBuilder.isDemoId(w.id)) {
        await workoutRepository.deleteWorkout(w.id);
      }
    }

    final demoSessions = DemoWorkoutsBuilder.buildCalibratedSessions(
      now: DateTime.now(),
      existingWorkouts: existingWorkouts,
      existingTemplates: existingTemplates,
    );

    for (final session in demoSessions) {
      await workoutRepository.saveWorkout(session);
    }

    return demoSessions.length;
  }

  Future<int> clearDemoWorkouts() async {
    final existingWorkouts = await workoutRepository.getWorkouts();
    int removed = 0;
    for (final w in existingWorkouts) {
      if (DemoWorkoutsBuilder.isDemoId(w.id)) {
        await workoutRepository.deleteWorkout(w.id);
        removed++;
      }
    }
    return removed;
  }
}
