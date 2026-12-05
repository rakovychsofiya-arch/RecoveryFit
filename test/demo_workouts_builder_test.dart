import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/core/database/default_exercises_data.dart';
import 'package:my_android_app/features/analytics/domain/entities/workout_efficiency.dart';
import 'package:my_android_app/features/analytics/domain/services/workout_efficiency_calculator.dart';
import 'package:my_android_app/features/workouts/domain/entities/exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_enums.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_exercise.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_session.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_set.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_template.dart';
import 'package:my_android_app/features/workouts/domain/services/demo_workouts_builder.dart';

List<Exercise> _catalog() => defaultExercisesCatalog.map((s) {
      final eq = EquipmentType.values.firstWhere((e) => e.name == s.equipment);
      return Exercise(
        id: s.name,
        name: s.name,
        category: s.category,
        equipment: eq,
        primaryMuscles: s.primaryMuscles,
        secondaryMuscles: s.secondaryMuscles,
      );
    }).toList();

void main() {
  group('DemoWorkoutsBuilder', () {
    test('calibrates demo weights to user existing workout weights and avoids date collisions', () {
      final now = DateTime(2026, 12, 5, 14, 0);
      final userRealWorkout = StrengthWorkoutSession(
        id: 'real_user_workout_1',
        title: 'Моє реальне тренування',
        date: now.subtract(const Duration(days: 3)),
        durationMinutes: 45,
        exercises: const [
          WorkoutExercise(
            id: 'ue1',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(weight: 45.0, reps: 8, category: SetCategory.working),
            ],
          ),
        ],
      );

      final userTemplate = WorkoutTemplate(
        id: 'tpl_1',
        title: 'Верх',
        createdAt: now.subtract(const Duration(days: 10)),
        exercises: const [
          TemplateExercise(
            id: 'te1',
            exerciseName: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            orderIndex: 0,
            defaultSets: 3,
            defaultReps: 10,
            defaultWeight: 30.0,
          ),
        ],
      );

      final demoSessions = DemoWorkoutsBuilder.buildCalibratedSessions(
        now: now,
        existingWorkouts: [userRealWorkout],
        existingTemplates: [userTemplate],
      );

      expect(demoSessions.length, 9);
      expect(demoSessions.every((s) => DemoWorkoutsBuilder.isDemoId(s.id)), isTrue);

      // Жодне демо не має сісти на той самий календарний день, що й реальне тренування користувача
      final realDay = DateTime(userRealWorkout.date.year, userRealWorkout.date.month, userRealWorkout.date.day);
      expect(
        demoSessions.any(
          (s) => DateTime(s.date.year, s.date.month, s.date.day) == realDay,
        ),
        isFalse,
      );

      // Перевіряємо калібрування ваги Румунської тяги (якір 45 кг -> прогресія до 45 кг, без різких стрибків)
      final latestLegs = demoSessions.firstWhere((s) => s.id == '${DemoWorkoutsBuilder.demoIdPrefix}legs_4');
      final rdlLatest = latestLegs.exercises.firstWhere((e) => e.name == 'Румунська тяга зі штангою');
      expect(rdlLatest.sets.first.weight, 45.0);

      final firstLegs = demoSessions.firstWhere((s) => s.id == '${DemoWorkoutsBuilder.demoIdPrefix}legs_1');
      final rdlFirstWorking = firstLegs.exercises
          .firstWhere((e) => e.name == 'Румунська тяга зі штангою')
          .sets
          .firstWhere((s) => s.category == SetCategory.working);
      expect(rdlFirstWorking.weight, closeTo(37.5, 2.5));

      // Перевіряємо наявність усіх 3 категорій (Ноги, Верх, Верх + Низ)
      final catalogMap = WorkoutEfficiencyCalculator.indexCatalogByName(_catalog());
      final categories = demoSessions
          .map((s) => WorkoutEfficiencyCalculator.classifyWorkoutFocus(s, catalogMap))
          .toSet();
      expect(
        categories,
        containsAll([
          WorkoutFocusCategory.legs,
          WorkoutFocusCategory.upper,
          WorkoutFocusCategory.mixed,
        ]),
      );
    });
  });
}
