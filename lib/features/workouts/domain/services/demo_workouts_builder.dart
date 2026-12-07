import 'dart:math' as math;
import '../entities/workout_enums.dart';
import '../entities/workout_exercise.dart';
import '../entities/workout_session.dart';
import '../entities/workout_set.dart';
import '../entities/workout_template.dart';

class DemoWorkoutsBuilder {
  static const String demoIdPrefix = 'demo_seed_';

  static bool isDemoId(String id) => id.startsWith(demoIdPrefix);

  static List<StrengthWorkoutSession> buildCalibratedSessions({
    required DateTime now,
    required List<WorkoutSession> existingWorkouts,
    required List<WorkoutTemplate> existingTemplates,
  }) {
    final anchorWeights = _extractAnchorWeights(existingWorkouts, existingTemplates);
    final occupiedDays = existingWorkouts
        .where((w) => !isDemoId(w.id))
        .map((w) => DateTime(w.date.year, w.date.month, w.date.day))
        .toSet();

    DateTime pickFreeDay(int daysAgo) {
      var candidate = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: daysAgo));
      int shift = 0;
      while (occupiedDays.contains(candidate) && shift < 4) {
        shift++;
        candidate = candidate.subtract(const Duration(days: 1));
      }
      occupiedDays.add(candidate);
      return DateTime(candidate.year, candidate.month, candidate.day, 18, 15);
    }

    double w(String name, EquipmentType eq, double fallback, double factor) {
      final key = '${name.trim().toLowerCase()}|${eq.name}';
      final altKey = name.trim().toLowerCase();
      final base = anchorWeights[key] ?? anchorWeights[altKey] ?? fallback;
      return _roundToGymStep(base * factor, eq);
    }

    return [
      // 1. Ноги (42 дні тому) — з годинником
      StrengthWorkoutSession(
        id: '${demoIdPrefix}legs_1',
        title: 'Демо: Ноги та сідниці',
        date: pickFreeDay(42),
        durationMinutes: 52,
        caloriesBurned: 310,
        avgHeartRate: 148,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l1_1',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.65), reps: 10, category: SetCategory.warmup, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 4, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.85), reps: 7, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l1_2',
            name: 'Сідничний міст зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.85), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.85), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.85), reps: 9, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l1_3',
            name: 'Розгинання ніг у тренажері',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Розгинання ніг у тренажері', EquipmentType.machine, 25.0, 0.90), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Розгинання ніг у тренажері', EquipmentType.machine, 25.0, 0.90), reps: 12, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 2. Верх (38 днів тому) — з годинником
      StrengthWorkoutSession(
        id: '${demoIdPrefix}upper_1',
        title: 'Демо: Спина, груди та плечі',
        date: pickFreeDay(38),
        durationMinutes: 48,
        caloriesBurned: 245,
        avgHeartRate: 128,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u1_1',
            name: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 0.85), reps: 7, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u1_2',
            name: 'Жим гантелей на похилій лаві',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.85), reps: 8, category: SetCategory.working, isCompleted: true),
            ],
          ),
          const WorkoutExercise(
            id: '${demoIdPrefix}ex_u1_3',
            name: 'Підтягування на турніку',
            equipment: EquipmentType.bodyweight,
            sets: [
              WorkoutSet(setNumber: 1, weight: 0, reps: 5, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: 0, reps: 5, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 3. Верх + Низ / Full Body (33 дні тому) — з годинником
      StrengthWorkoutSession(
        id: '${demoIdPrefix}mixed_1',
        title: 'Демо: Full Body (Верх + Низ)',
        date: pickFreeDay(33),
        durationMinutes: 50,
        caloriesBurned: 280,
        avgHeartRate: 138,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_m1_1',
            name: 'Присідання зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 0.90), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 0.90), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 0.90), reps: 8, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_m1_2',
            name: 'Тяга нижнього блоку до пояса',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Тяга нижнього блоку до пояса', EquipmentType.machine, 25.0, 0.90), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Тяга нижнього блоку до пояса', EquipmentType.machine, 25.0, 0.90), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_m1_3',
            name: 'Махи гантелями в сторони',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Махи гантелями в сторони', EquipmentType.dumbbells, 4.0, 0.95), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Махи гантелями в сторони', EquipmentType.dumbbells, 4.0, 0.95), reps: 12, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 4. Ноги (27 днів тому) — з годинником (ріст тоннажу, нижчий пульс 143)
      StrengthWorkoutSession(
        id: '${demoIdPrefix}legs_2',
        title: 'Демо: Ноги (акцент сідниці)',
        date: pickFreeDay(27),
        durationMinutes: 50,
        caloriesBurned: 305,
        avgHeartRate: 143,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l2_1',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.92), reps: 8, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.92), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.92), reps: 8, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l2_2',
            name: 'Сідничний міст зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.92), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.92), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 0.92), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l2_3',
            name: 'Згинання ніг у тренажері',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Згинання ніг у тренажері', EquipmentType.machine, 22.5, 0.95), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Згинання ніг у тренажері', EquipmentType.machine, 22.5, 0.95), reps: 11, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 5. Верх (22 дні тому) — з годинником
      StrengthWorkoutSession(
        id: '${demoIdPrefix}upper_2',
        title: 'Демо: Верх (жими та руки)',
        date: pickFreeDay(22),
        durationMinutes: 46,
        caloriesBurned: 235,
        avgHeartRate: 124,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u2_1',
            name: 'Жим гантелей на похилій лаві',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 0.95), reps: 8, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u2_2',
            name: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 0.92), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 0.92), reps: 9, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u2_3',
            name: 'Згинання рук з гантелями на біцепс',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Згинання рук з гантелями на біцепс', EquipmentType.dumbbells, 5.0, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Згинання рук з гантелями на біцепс', EquipmentType.dumbbells, 5.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          const WorkoutExercise(
            id: '${demoIdPrefix}ex_u2_4',
            name: 'Підтягування на турніку',
            equipment: EquipmentType.bodyweight,
            sets: [
              WorkoutSet(setNumber: 1, weight: 0, reps: 7, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: 0, reps: 6, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 6. Ноги БЕЗ годинника (16 днів тому) — перевірка, що не малюється на графіку EF, але йде в тоннаж/м'язи
      StrengthWorkoutSession(
        id: '${demoIdPrefix}legs_no_watch',
        title: 'Демо: Ноги (без годинника)',
        date: pickFreeDay(16),
        durationMinutes: 45,
        caloriesBurned: null,
        avgHeartRate: null,
        notes: 'Демо-дані без пульсу з годинника',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l3_1',
            name: 'Присідання зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l3_2',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 0.95), reps: 9, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 7. Верх + Низ / Full Body (11 днів тому) — з годинником (кращий EF)
      StrengthWorkoutSession(
        id: '${demoIdPrefix}mixed_2',
        title: 'Демо: Full Body (прогрес)',
        date: pickFreeDay(11),
        durationMinutes: 48,
        caloriesBurned: 290,
        avgHeartRate: 132,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_m2_1',
            name: 'Присідання зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Присідання зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_m2_2',
            name: 'Метелик на груди (Pec-Deck)',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Метелик на груди (Pec-Deck)', EquipmentType.machine, 22.5, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Метелик на груди (Pec-Deck)', EquipmentType.machine, 22.5, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
            ],
          ),
          const WorkoutExercise(
            id: '${demoIdPrefix}ex_m2_3',
            name: 'Скручування на прес',
            equipment: EquipmentType.bodyweight,
            sets: [
              WorkoutSet(setNumber: 1, weight: 0, reps: 15, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: 0, reps: 15, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 8. Верх (6 днів тому) — з годинником (акцент на груди/плечі, менше спини -> живий баланс на павутинці та ACWR)
      StrengthWorkoutSession(
        id: '${demoIdPrefix}upper_3',
        title: 'Демо: Груди, плечі та руки',
        date: pickFreeDay(6),
        durationMinutes: 45,
        caloriesBurned: 230,
        avgHeartRate: 118,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u3_1',
            name: 'Жим гантелей на похилій лаві',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Жим гантелей на похилій лаві', EquipmentType.dumbbells, 8.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u3_2',
            name: 'Махи гантелями в сторони',
            equipment: EquipmentType.dumbbells,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Махи гантелями в сторони', EquipmentType.dumbbells, 4.0, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Махи гантелями в сторони', EquipmentType.dumbbells, 4.0, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_u3_3',
            name: 'Тяга верхнього блоку до грудей',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Тяга верхнього блоку до грудей', EquipmentType.machine, 25.0, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          const WorkoutExercise(
            id: '${demoIdPrefix}ex_u3_4',
            name: 'Підтягування на турніку',
            equipment: EquipmentType.bodyweight,
            sets: [
              WorkoutSet(setNumber: 1, weight: 0, reps: 9, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: 0, reps: 8, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),

      // 9. Ноги (3 дні тому) — з годинником (максимальний тоннаж і EF, вихід на 10 повторів -> порада додати вагу!)
      StrengthWorkoutSession(
        id: '${demoIdPrefix}legs_4',
        title: 'Демо: Ноги та сідниці (пік)',
        date: pickFreeDay(3),
        durationMinutes: 48,
        caloriesBurned: 295,
        avgHeartRate: 136,
        notes: 'Демо-дані для перевірки графіків',
        exercises: [
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l4_1',
            name: 'Румунська тяга зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Румунська тяга зі штангою', EquipmentType.barbell, 32.5, 1.0), reps: 10, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l4_2',
            name: 'Сідничний міст зі штангою',
            equipment: EquipmentType.barbell,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 1.0), reps: 12, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 3, weight: w('Сідничний міст зі штангою', EquipmentType.barbell, 40.0, 1.0), reps: 11, category: SetCategory.working, isCompleted: true),
            ],
          ),
          WorkoutExercise(
            id: '${demoIdPrefix}ex_l4_3',
            name: 'Розведення ніг у тренажері',
            equipment: EquipmentType.machine,
            sets: [
              WorkoutSet(setNumber: 1, weight: w('Розведення ніг у тренажері', EquipmentType.machine, 30.0, 1.0), reps: 15, category: SetCategory.working, isCompleted: true),
              WorkoutSet(setNumber: 2, weight: w('Розведення ніг у тренажері', EquipmentType.machine, 30.0, 1.0), reps: 15, category: SetCategory.working, isCompleted: true),
            ],
          ),
        ],
      ),
    ];
  }

  /// Витягує останні реальні робочі ваги користувача з історії тренувань та шаблонів
  static Map<String, double> _extractAnchorWeights(
    List<WorkoutSession> existingWorkouts,
    List<WorkoutTemplate> existingTemplates,
  ) {
    final Map<String, double> weights = {};

    // Спочатку заповнюємо з шаблонів (як базовий орієнтир, якщо в історії ще немає вправи)
    for (final t in existingTemplates) {
      for (final ex in t.exercises) {
        if (ex.defaultWeight <= 0) continue;
        final nameNorm = ex.nameLower(ex.exerciseName);
        weights['$nameNorm|${ex.equipment.name}'] = ex.defaultWeight;
        weights[nameNorm] = ex.defaultWeight;
      }
    }

    // Далі перезаписуємо фактичними вагами з реальних тренувань (від старіших до новіших, тож переможе остання!)
    final realStrength = existingWorkouts
        .where((w) => !isDemoId(w.id))
        .whereType<StrengthWorkoutSession>()
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    for (final session in realStrength) {
      for (final ex in session.exercises) {
        double maxW = 0.0;
        for (final s in ex.sets) {
          if (s.category == SetCategory.working && s.weight > maxW) {
            maxW = s.weight;
          }
        }
        if (maxW <= 0) {
          for (final s in ex.sets) {
            if (s.weight > maxW) maxW = s.weight;
          }
        }
        if (maxW > 0) {
          final nameNorm = ex.name.trim().toLowerCase();
          weights['$nameNorm|${ex.equipment.name}'] = maxW;
          weights[nameNorm] = maxW;
        }
      }
    }

    return weights;
  }

  static double _roundToGymStep(double raw, EquipmentType eq) {
    if (eq == EquipmentType.bodyweight) return 0.0;
    final double step = (eq == EquipmentType.dumbbells || raw <= 15.0) ? 1.0 : 2.5;
    final rounded = (raw / step).round() * step;
    return math.max(step, rounded);
  }
}

extension on TemplateExercise {
  String nameLower(String n) => n.trim().toLowerCase();
}
