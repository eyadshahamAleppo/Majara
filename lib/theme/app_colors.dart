import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  Raw colour palette (never use these directly
//  in widgets — use AppColors via context.colors)
// ─────────────────────────────────────────────
class _Palette {
  // Brand
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB);

  // Dark backgrounds
  static const slate900 = Color(0xFF0F172A);
  static const slate800 = Color(0xFF1E293B);
  static const slate700 = Color(0xFF334155);

  // Light backgrounds
  static const grey50  = Color(0xFFF5F6F7);
  static const blue50  = Color(0xFFEFF6FF);
  static const violet50 = Color(0xFFF5F3FF);

  // Neutral text
  static const grey900 = Color(0xFF111827);
  //static const grey800 = Color(0xFF2C2F30);
  static const grey700 = Color(0xFF374151);
  //static const grey600 = Color(0xFF4B5563);
  static const grey500 = Color(0xFF6B7280);
  static const grey400 = Color(0xFF9CA3AF);
  //static const grey300 = Color(0xFFD1D5DB);
  static const grey200 = Color(0xFFE5E7EB);
  static const grey100 = Color(0xFFF9FAFB);

  // Semantic
  static const red400   = Color(0xFFF87171);
  static const red500   = Color(0xFFEF4444);
  //static const red900bg = Color(0xFF450A0A);
  static const redLight = Color(0xFFFEF2F2);

  // Nav gradient
  //static const sky300  = Color(0xFF7DD3FC);
  //static const navy    = Color(0xFF0F172A);
}

// ─────────────────────────────────────────────
//  AppColors — ThemeExtension consumed by all
//  widgets via `context.colors`
// ─────────────────────────────────────────────
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceVariant,
    required this.border,
    required this.primary,
    required this.primaryLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.iconPrimary,
    required this.iconMuted,
    required this.navBg,
    required this.navShadow,
    required this.drawerBg,
    required this.inputBg,
    required this.divider,
    required this.error,
    required this.errorBg,
    required this.starColor,
    required this.starOpacity,
    required this.gradientStart,
    required this.gradientMid,
    required this.gradientEnd,
  });

  final Color scaffoldBg;
  final Color surface;
  final Color surfaceVariant;
  final Color border;
  final Color primary;
  final Color primaryLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color iconPrimary;
  final Color iconMuted;
  final Color navBg;
  final Color navShadow;
  final Color drawerBg;
  final Color inputBg;
  final Color divider;
  final Color error;
  final Color errorBg;
  final Color starColor;
  final double starOpacity;
  final Color gradientStart;
  final Color gradientMid;
  final Color gradientEnd;

  // ── Light theme ──────────────────────────────
  static const light = AppColors(
    scaffoldBg    : _Palette.grey50,
    surface       : Colors.white,
    surfaceVariant: _Palette.grey100,
    border        : _Palette.grey200,
    primary       : _Palette.blue600,
    primaryLight  : _Palette.blue400,
    textPrimary   : _Palette.grey900,
    textSecondary : _Palette.grey500,
    textHint      : _Palette.grey400,
    iconPrimary   : _Palette.grey700,
    iconMuted     : _Palette.grey400,
    navBg         : Colors.white,
    navShadow     : Color(0x1A000000), // black 10 %
    drawerBg      : Colors.white,
    inputBg       : _Palette.grey100,
    divider       : _Palette.grey200,
    error         : _Palette.red500,
    errorBg       : _Palette.redLight,
    starColor     : _Palette.blue600,
    starOpacity   : 0.8,
    gradientStart : _Palette.blue50,
    gradientMid   : Colors.white,
    gradientEnd   : _Palette.violet50,
  );

  // ── Dark theme ───────────────────────────────
  static const dark = AppColors(
    scaffoldBg    : _Palette.slate900,
    surface       : _Palette.slate800,
    surfaceVariant: _Palette.slate700,
    border        : Color(0x1AFFFFFF), // white 10 %
    primary       : _Palette.blue500,
    primaryLight  : _Palette.blue400,
    textPrimary   : Colors.white,
    textSecondary : Color(0xB3FFFFFF), // white 70 %
    textHint      : Color(0x61FFFFFF), // white 38 %
    iconPrimary   : Color(0xFF9CA3AF),
    iconMuted     : Color(0xFF4B5563),
    navBg         : _Palette.slate800,
    navShadow     : Color(0x66000000), // black 40 %
    drawerBg      : _Palette.slate900,
    inputBg       : _Palette.slate800,
    divider       : Color(0x1AFFFFFF),
    error         : _Palette.red400,
    errorBg       : Color(0x33450A0A),
    starColor     : Colors.white,
    starOpacity   : 0.6,
    gradientStart : _Palette.slate900,
    gradientMid   : _Palette.slate800,
    gradientEnd   : _Palette.slate900,
  );

  // ── Interpolation (required by ThemeExtension) ──
  @override
  AppColors copyWith({
    Color? scaffoldBg, Color? surface, Color? surfaceVariant,
    Color? border, Color? primary, Color? primaryLight,
    Color? textPrimary, Color? textSecondary, Color? textHint,
    Color? iconPrimary, Color? iconMuted, Color? navBg,
    Color? navShadow, Color? drawerBg, Color? inputBg,
    Color? divider, Color? error, Color? errorBg,
    Color? starColor, double? starOpacity,
    Color? gradientStart, Color? gradientMid, Color? gradientEnd,
  }) {
    return AppColors(
      scaffoldBg    : scaffoldBg    ?? this.scaffoldBg,
      surface       : surface       ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border        : border        ?? this.border,
      primary       : primary       ?? this.primary,
      primaryLight  : primaryLight  ?? this.primaryLight,
      textPrimary   : textPrimary   ?? this.textPrimary,
      textSecondary : textSecondary ?? this.textSecondary,
      textHint      : textHint      ?? this.textHint,
      iconPrimary   : iconPrimary   ?? this.iconPrimary,
      iconMuted     : iconMuted     ?? this.iconMuted,
      navBg         : navBg         ?? this.navBg,
      navShadow     : navShadow     ?? this.navShadow,
      drawerBg      : drawerBg      ?? this.drawerBg,
      inputBg       : inputBg       ?? this.inputBg,
      divider       : divider       ?? this.divider,
      error         : error         ?? this.error,
      errorBg       : errorBg       ?? this.errorBg,
      starColor     : starColor     ?? this.starColor,
      starOpacity   : starOpacity   ?? this.starOpacity,
      gradientStart : gradientStart ?? this.gradientStart,
      gradientMid   : gradientMid   ?? this.gradientMid,
      gradientEnd   : gradientEnd   ?? this.gradientEnd,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBg    : Color.lerp(scaffoldBg,    other.scaffoldBg,    t)!,
      surface       : Color.lerp(surface,       other.surface,       t)!,
      surfaceVariant: Color.lerp(surfaceVariant,other.surfaceVariant, t)!,
      border        : Color.lerp(border,        other.border,        t)!,
      primary       : Color.lerp(primary,       other.primary,       t)!,
      primaryLight  : Color.lerp(primaryLight,  other.primaryLight,  t)!,
      textPrimary   : Color.lerp(textPrimary,   other.textPrimary,   t)!,
      textSecondary : Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint      : Color.lerp(textHint,      other.textHint,      t)!,
      iconPrimary   : Color.lerp(iconPrimary,   other.iconPrimary,   t)!,
      iconMuted     : Color.lerp(iconMuted,     other.iconMuted,     t)!,
      navBg         : Color.lerp(navBg,         other.navBg,         t)!,
      navShadow     : Color.lerp(navShadow,     other.navShadow,     t)!,
      drawerBg      : Color.lerp(drawerBg,      other.drawerBg,      t)!,
      inputBg       : Color.lerp(inputBg,       other.inputBg,       t)!,
      divider       : Color.lerp(divider,       other.divider,       t)!,
      error         : Color.lerp(error,         other.error,         t)!,
      errorBg       : Color.lerp(errorBg,       other.errorBg,       t)!,
      starColor     : Color.lerp(starColor,     other.starColor,     t)!,
      starOpacity   : lerpDouble(starOpacity,   other.starOpacity,   t)!,
      gradientStart : Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientMid   : Color.lerp(gradientMid,   other.gradientMid,   t)!,
      gradientEnd   : Color.lerp(gradientEnd,   other.gradientEnd,   t)!,
    );
  }
}

// ─────────────────────────────────────────────
//  Convenience extension — use `context.colors`
//  anywhere instead of Theme.of(context).extension<AppColors>()!
// ─────────────────────────────────────────────
extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

// Expose nav gradient colours as a const so widgets can reference them
// without needing context (e.g. inside const constructors).
const kNavGradient = [
  Color(0xFF7DD3FC), // sky-300
  Color(0xFF2563EB), // blue-600
  Color(0xFF0F172A), // slate-900
];
