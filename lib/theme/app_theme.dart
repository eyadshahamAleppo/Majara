import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Builds the full [ThemeData] for both light and dark modes.
/// Attach the matching [AppColors] extension so every widget
/// can call `context.colors` instead of hard-coding colours.
class AppTheme {
  AppTheme._();

  // ── Light ────────────────────────────────────
  static ThemeData get light => _build(
        brightness: Brightness.light,
        seedColor: AppColors.light.primary,
        appColors: AppColors.light,
        scaffoldBg: AppColors.light.scaffoldBg,
      );

  // ── Dark ─────────────────────────────────────
  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        seedColor: AppColors.dark.primary,
        appColors: AppColors.dark,
        scaffoldBg: AppColors.dark.scaffoldBg,
        surfaceColor: AppColors.dark.surface,
      );

  // ── Builder ───────────────────────────────────
  static ThemeData _build({
    required Brightness brightness,
    required Color seedColor,
    required AppColors appColors,
    required Color scaffoldBg,
    Color? surfaceColor,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      surface: surfaceColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,

      // ── AppBar ──────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: appColors.surface,
        foregroundColor: appColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // ── Card ────────────────────────────────
      cardTheme: CardThemeData(
        color: appColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: appColors.border),
        ),
      ),

      // ── Elevated button ─────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: appColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ── TextButton ──────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appColors.primary,
        ),
      ),

      // ── Input / TextField ───────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: appColors.inputBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: appColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: appColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: appColors.primary, width: 1.5),
        ),
        hintStyle: TextStyle(color: appColors.textHint, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),

      // ── Divider ─────────────────────────────
      dividerTheme: DividerThemeData(color: appColors.divider),

      // ── Switch ──────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? appColors.primary
              : Colors.grey,
        ),
      ),

      // ── Drawer ──────────────────────────────
      drawerTheme: DrawerThemeData(backgroundColor: appColors.drawerBg),

      // ── SnackBar ────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: appColors.surface,
        contentTextStyle: TextStyle(color: appColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // ── Custom extension ────────────────────
      extensions: <ThemeExtension<dynamic>>[appColors],
    );
  }
}
