import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color scaffoldBg;
  final Color cardBg;
  final Color elevatedBg;
  final Color nestedBg;
  final Color cardGradientStart;
  final Color cardGradientEnd;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color primaryAccent;
  final Color primarySoft;
  final Color mintAccent;
  final Color amberAccent;
  final Color pinkAccent;
  final Color orangeAccent;
  final Color coralAlert;
  final Color completedRowBg;
  final bool isDark;

  const AppColors({
    required this.scaffoldBg,
    required this.cardBg,
    required this.elevatedBg,
    required this.nestedBg,
    required this.cardGradientStart,
    required this.cardGradientEnd,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.primaryAccent,
    required this.primarySoft,
    required this.mintAccent,
    required this.amberAccent,
    required this.pinkAccent,
    required this.orangeAccent,
    required this.coralAlert,
    required this.completedRowBg,
    required this.isDark,
  });

  static const AppColors dark = AppColors(
    scaffoldBg: Color(0xFF0D0A1B),
    cardBg: Color(0xFF151029),
    elevatedBg: Color(0xFF211A42),
    nestedBg: Color(0xFF1A1533),
    cardGradientStart: Color(0xFF130E24),
    cardGradientEnd: Color(0xFF1F183D),
    textPrimary: Colors.white,
    textSecondary: Color(0xFFB4AFCE),
    textMuted: Color(0xFF8E88AC),
    border: Color(0x26FFFFFF),
    primaryAccent: Color(0xFF8B5CF6),
    primarySoft: Color(0xFFC4B5FD),
    mintAccent: Color(0xFF10B981),
    amberAccent: Color(0xFFFBBF24),
    pinkAccent: Color(0xFFF472B6),
    orangeAccent: Color(0xFFFB923C),
    coralAlert: Color(0xFFF87171),
    completedRowBg: Color(0x2E10B981),
    isDark: true,
  );

  static const AppColors light = AppColors(
    scaffoldBg: Color(0xFFF5F4FA),
    cardBg: Colors.white,
    elevatedBg: Color(0xFFEDEAF8),
    nestedBg: Color(0xFFF8F7FC),
    cardGradientStart: Colors.white,
    cardGradientEnd: Color(0xFFEEEBFA),
    textPrimary: Color(0xFF191430),
    textSecondary: Color(0xFF4D466B),
    textMuted: Color(0xFF766F94),
    border: Color(0xFFDCD6F2),
    primaryAccent: Color(0xFF7C3AED),
    primarySoft: Color(0xFF6D28D9),
    mintAccent: Color(0xFF059669),
    amberAccent: Color(0xFFD97706),
    pinkAccent: Color(0xFFDB2777),
    orangeAccent: Color(0xFFEA580C),
    coralAlert: Color(0xFFDC2626),
    completedRowBg: Color(0x2410B981),
    isDark: false,
  );

  @override
  AppColors copyWith({
    Color? scaffoldBg,
    Color? cardBg,
    Color? elevatedBg,
    Color? nestedBg,
    Color? cardGradientStart,
    Color? cardGradientEnd,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? primaryAccent,
    Color? primarySoft,
    Color? mintAccent,
    Color? amberAccent,
    Color? pinkAccent,
    Color? orangeAccent,
    Color? coralAlert,
    Color? completedRowBg,
    bool? isDark,
  }) {
    return AppColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      cardBg: cardBg ?? this.cardBg,
      elevatedBg: elevatedBg ?? this.elevatedBg,
      nestedBg: nestedBg ?? this.nestedBg,
      cardGradientStart: cardGradientStart ?? this.cardGradientStart,
      cardGradientEnd: cardGradientEnd ?? this.cardGradientEnd,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      primarySoft: primarySoft ?? this.primarySoft,
      mintAccent: mintAccent ?? this.mintAccent,
      amberAccent: amberAccent ?? this.amberAccent,
      pinkAccent: pinkAccent ?? this.pinkAccent,
      orangeAccent: orangeAccent ?? this.orangeAccent,
      coralAlert: coralAlert ?? this.coralAlert,
      completedRowBg: completedRowBg ?? this.completedRowBg,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      elevatedBg: Color.lerp(elevatedBg, other.elevatedBg, t)!,
      nestedBg: Color.lerp(nestedBg, other.nestedBg, t)!,
      cardGradientStart: Color.lerp(cardGradientStart, other.cardGradientStart, t)!,
      cardGradientEnd: Color.lerp(cardGradientEnd, other.cardGradientEnd, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      mintAccent: Color.lerp(mintAccent, other.mintAccent, t)!,
      amberAccent: Color.lerp(amberAccent, other.amberAccent, t)!,
      pinkAccent: Color.lerp(pinkAccent, other.pinkAccent, t)!,
      orangeAccent: Color.lerp(orangeAccent, other.orangeAccent, t)!,
      coralAlert: Color.lerp(coralAlert, other.coralAlert, t)!,
      completedRowBg: Color.lerp(completedRowBg, other.completedRowBg, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

class AppTheme {
  static const primaryColor = Color(0xFF8B5CF6);
  static const primaryDeep = Color(0xFF7C3AED);
  static const primaryLight = Color(0xFF10B981);
  static const accentColor = Color(0xFFFBBF24);
  static const backgroundColor = Color(0xFF0D0A1B);
  static const surfaceColor = Color(0xFF151029);
  static const surfaceElevated = Color(0xFF211A42);

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? AppColors.dark;
  }

  static ThemeData get darkTheme => _buildTheme(AppColors.dark, Brightness.dark);

  static ThemeData get lightTheme => _buildTheme(AppColors.light, Brightness.light);

  static ThemeData _buildTheme(AppColors c, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primaryAccent,
      onPrimary: Colors.white,
      secondary: c.mintAccent,
      onSecondary: Colors.white,
      error: c.coralAlert,
      onError: Colors.white,
      surface: c.cardBg,
      onSurface: c.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [c],
      scaffoldBackgroundColor: c.scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF120D26) : primaryDeep,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border),
      dialogTheme: DialogThemeData(
        backgroundColor: c.cardBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.cardBg,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF120D26) : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryAccent.withAlpha(isDark ? 65 : 35),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: c.primarySoft);
          }
          return IconThemeData(color: c.textMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: c.primarySoft,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            );
          }
          return TextStyle(color: c.textMuted, fontSize: 12);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primarySoft,
          side: BorderSide(color: c.primaryAccent, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primarySoft,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.elevatedBg,
        selectedColor: c.primaryAccent.withAlpha(60),
        side: BorderSide(color: c.border),
        labelStyle: TextStyle(color: c.textPrimary, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? c.elevatedBg : const Color(0xFF211A42),
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.elevatedBg,
        hintStyle: TextStyle(color: c.textMuted),
        labelStyle: TextStyle(color: c.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primaryAccent, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
