import '../../domain/entities/workout_enums.dart';

String equipmentLabel(EquipmentType equipment) {
  switch (equipment) {
    case EquipmentType.barbell:
      return 'Штанга';
    case EquipmentType.dumbbells:
      return 'Гантелі';
    case EquipmentType.machine:
      return 'Тренажер';
    case EquipmentType.bodyweight:
      return 'Власна вага';
  }
}
