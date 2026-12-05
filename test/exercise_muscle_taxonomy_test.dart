import 'package:flutter_test/flutter_test.dart';
import 'package:my_android_app/core/database/default_exercises_data.dart';
import 'package:my_android_app/features/workouts/domain/entities/muscle_taxonomy.dart';
import 'package:my_android_app/features/workouts/domain/entities/workout_enums.dart';

void main() {
  group('Default exercises catalog & MuscleTaxonomy', () {
    test('every seed exercise has valid equipment, unique name, and known free-exercise-db muscles', () {
      final seenNames = <String>{};

      for (final seed in defaultExercisesCatalog) {
        final normName = seed.name.toLowerCase().replaceAll(' ', '');
        expect(seenNames.add(normName), isTrue, reason: 'Duplicate exercise: ${seed.name}');
        expect(seed.primaryMuscles, isNotEmpty, reason: '${seed.name} missing primaryMuscles');

        expect(
          EquipmentType.values.any((e) => e.name == seed.equipment),
          isTrue,
          reason: '${seed.name} has invalid equipment ${seed.equipment}',
        );

        for (final m in [...seed.primaryMuscles, ...seed.secondaryMuscles]) {
          expect(
            MuscleTaxonomy.labels.containsKey(m),
            isTrue,
            reason: 'Unknown muscle key "$m" in ${seed.name}',
          );
        }
      }
    });

    test('encodes/decodes muscle lists and maps Romanian deadlift & lat pulldown accurately', () {
      final rdl = defaultExercisesCatalog.firstWhere(
        (e) => e.name == 'Румунська тяга зі штангою',
      );
      expect(rdl.primaryMuscles, containsAll(['hamstrings', 'glutes']));
      expect(rdl.secondaryMuscles, contains('lower back'));

      final latPulldown = defaultExercisesCatalog.firstWhere(
        (e) => e.name == 'Тяга верхнього блоку до грудей',
      );
      expect(latPulldown.primaryMuscles, contains('lats'));
      expect(latPulldown.secondaryMuscles, containsAll(['biceps', 'shoulders']));

      final encoded = MuscleTaxonomy.encodeList(rdl.primaryMuscles);
      expect(MuscleTaxonomy.decodeList(encoded), rdl.primaryMuscles);
      expect(MuscleTaxonomy.decodeList('[]'), isEmpty);
      expect(MuscleTaxonomy.decodeList('glutes, hamstrings'), ['glutes', 'hamstrings']);

      expect(MuscleTaxonomy.regionForMuscle('glutes'), BodyRegion.lower);
      expect(MuscleTaxonomy.regionForMuscle('lats'), BodyRegion.upper);
      expect(MuscleTaxonomy.regionForMuscle('abdominals'), BodyRegion.core);
    });
  });
}
