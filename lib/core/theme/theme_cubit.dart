import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../database/database_helper.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeSettingKey = 'theme_mode';
  final DatabaseHelper dbHelper;

  ThemeCubit({
    required this.dbHelper,
    ThemeMode initialMode = ThemeMode.dark,
  }) : super(initialMode);

  static Future<ThemeMode> loadSavedThemeMode(DatabaseHelper dbHelper) async {
    try {
      final saved = await dbHelper.getSetting(_themeSettingKey);
      if (saved == 'light') return ThemeMode.light;
      return ThemeMode.dark;
    } catch (_) {
      return ThemeMode.dark;
    }
  }

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggleTheme() async {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(nextMode);
    try {
      await dbHelper.setSetting(
        _themeSettingKey,
        nextMode == ThemeMode.light ? 'light' : 'dark',
      );
    } catch (_) {}
  }
}
