import 'muscle_taxonomy.dart';
import 'workout_enums.dart';

class Exercise {
  final String id;
  final String name;
  final String category;
  final EquipmentType equipment;
  final String? description;

  /// Головні цільові м'язи (ваговий коефіцієнт 1.0, ключі у стандарті free-exercise-db)
  final List<String> primaryMuscles;

  /// Допоміжні м'язи-синергісти (ваговий коефіцієнт 0.5, ключі у стандарті free-exercise-db)
  final List<String> secondaryMuscles;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.equipment,
    this.description,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
  });

  List<String> get primaryMuscleLabels =>
      primaryMuscles.map(MuscleTaxonomy.label).toList();

  List<String> get secondaryMuscleLabels =>
      secondaryMuscles.map(MuscleTaxonomy.label).toList();
}
