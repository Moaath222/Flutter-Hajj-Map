import 'package:flutter/material.dart';

/// Central design tokens so every screen shares one cohesive, professional look.
class AppColors {
  AppColors._();

  // Brand — a refined emerald with a gold accent (Kaaba palette).
  static const primary = Color(0xFF12895E);
  static const primaryDark = Color(0xFF0C5E40);
  static const primaryDarker = Color(0xFF083B29);
  static const accent = Color(0xFFC9A227);

  // Neutrals.
  static const ink = Color(0xFF14201B);
  static const muted = Color(0xFF6B7280);
  static const surface = Colors.white;
  static const canvas = Color(0xFFF3F5F3);
  static const mapCanvas = Color(0xFFE8E6E1);

  // Street status + ride colours (kept in sync with StreetStatus / rideBlue).
  static const open = Color(0xFF2BA45E);
  static const checkpoint = Color(0xFFF2A516);
  static const closed = Color(0xFFE24A3B);
  static const ride = Color(0xFF2D7FF9);

  static const onboardingGradient = <Color>[
    primaryDarker,
    primaryDark,
    primary,
  ];
}

/// Reusable soft shadows — subtle and consistent across the app.
class AppShadows {
  AppShadows._();

  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x1A000000), blurRadius: 22, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static const floating = <BoxShadow>[
    BoxShadow(color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const soft = <BoxShadow>[
    BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
  ];
}

/// Shared corner radii.
class AppRadii {
  AppRadii._();
  static const card = 22.0;
  static const pill = 28.0;
  static const button = 16.0;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.primary,
    secondary: AppColors.accent,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
  );

  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    splashFactory: InkSparkle.splashFactory,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: AppColors.ink,
      contentTextStyle:
          const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      elevation: 6,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
    ),
  );
}
