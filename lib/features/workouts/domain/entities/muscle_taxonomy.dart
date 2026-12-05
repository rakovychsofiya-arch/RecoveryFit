import 'dart:convert';

enum BodyRegion {
  lower,
  upper,
  core,
}

class MuscleTaxonomy {
  /// Канонічні ключі м'язів у стандарті yuhonas/free-exercise-db -> українські назви
  static const Map<String, String> labels = {
    'glutes': 'Сідниці',
    'hamstrings': 'Задня частина стегна',
    'quadriceps': 'Квадрицепс',
    'adductors': 'Привідні стегна',
    'abductors': 'Відвідні стегна',
    'calves': 'Литкові (ікри)',
    'lats': 'Широкі м\'язи спини',
    'middle back': 'Середина спини',
    'lower back': 'Поперек',
    'traps': 'Трапеції',
    'chest': 'Груди',
    'shoulders': 'Плечі (дельти)',
    'biceps': 'Біцепс',
    'triceps': 'Трицепс',
    'forearms': 'Передпліччя',
    'abdominals': 'Прес / Кор',
    'neck': 'Шия',
  };

  static const Set<String> lowerBodyMuscles = {
    'glutes',
    'hamstrings',
    'quadriceps',
    'adductors',
    'abductors',
    'calves',
  };

  static const Set<String> upperBodyMuscles = {
    'lats',
    'middle back',
    'lower back',
    'traps',
    'chest',
    'shoulders',
    'biceps',
    'triceps',
    'forearms',
    'neck',
  };

  static String label(String key) {
    final normalized = key.trim().toLowerCase();
    return labels[normalized] ?? key;
  }

  static BodyRegion regionForMuscle(String key) {
    final normalized = key.trim().toLowerCase();
    if (lowerBodyMuscles.contains(normalized)) return BodyRegion.lower;
    if (normalized == 'abdominals') return BodyRegion.core;
    return BodyRegion.upper;
  }

  static String encodeList(List<String> muscles) => jsonEncode(muscles);

  static List<String> decodeList(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) {
      return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    final str = raw.toString().trim();
    if (str.isEmpty || str == '[]') return const [];
    try {
      final decoded = jsonDecode(str);
      if (decoded is List) {
        return decoded
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {
      return str
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
