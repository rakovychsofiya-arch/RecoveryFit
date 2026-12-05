import '../../../workouts/domain/entities/exercise.dart';
import '../../../workouts/domain/entities/workout_session.dart';
import '../../../workouts/domain/repositories/workout_repository.dart';

class WorkoutAnalyticsSourceData {
  final List<WorkoutSession> workouts;
  final List<Exercise> exerciseCatalog;

  const WorkoutAnalyticsSourceData({
    required this.workouts,
    required this.exerciseCatalog,
  });
}

class GetWorkoutAnalyticsUseCase {
  final WorkoutRepository workoutRepository;

  GetWorkoutAnalyticsUseCase({required this.workoutRepository});

  Future<WorkoutAnalyticsSourceData> call() async {
    final results = await Future.wait([
      workoutRepository.getWorkouts(),
      workoutRepository.getExercises(),
    ]);

    return WorkoutAnalyticsSourceData(
      workouts: results[0] as List<WorkoutSession>,
      exerciseCatalog: results[1] as List<Exercise>,
    );
  }
}
