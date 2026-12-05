import 'package:flutter/material.dart';

/// Paleta oficial unificada "Mi Conductor" — alineada con la landing web.
/// Azul petróleo profundo (#012538 / #0B3B4A), petróleo medio (#12566B / #1B768E),
/// superficies limpias (#F2F5F6 / #FFFFFF) y acento naranja vibrante (#FB9833).
class McColors {
  // Fondos oscuros (hero, headers, pantallas auth)
  static const Color bgDeep = Color(0xFF012538);
  static const Color bgDarker = Color(0xFF04141F);
  static const Color cardDark = Color(0xFF082231);
  static const Color inputDark = Color(0xFF041722);

  // Escala azul petróleo corporativa
  static const Color petrolDark = Color(0xFF0B3B4A);
  static const Color petrolBase = Color(0xFF12566B);
  static const Color petrolLight = Color(0xFF1B768E);
  static const Color petrolPale = Color(0xFFE5F0F3);
  static const Color petrolTint = Color(0xFFF0F6F8);

  // Acento naranja oficial (landing + marca)
  static const Color accent = Color(0xFFFB9833);
  static const Color accentDeep = Color(0xFFE07A18);
  static const Color accentSoft = Color(0xFFFFF1E2);

  // Superficies claras y textos
  static const Color background = Color(0xFFF2F5F6);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFDFE7EA);
  static const Color textPrimary = Color(0xFF0E232E);
  static const Color textSecondary = Color(0xFF5A6D76);

  // Semánticos
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF047857);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerSoft = Color(0xFFFFE4E6);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF1B768E);

  // Gradientes reutilizables
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgDeep, petrolDark, petrolBase],
  );

  static const LinearGradient authBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDeep, bgDarker],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentDeep],
  );

  static const LinearGradient petrolButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [petrolLight, bgDeep],
  );

  static List<BoxShadow> softCardShadow({double opacity = 0.06}) => [
        BoxShadow(
          color: bgDeep.withValues(alpha: opacity),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> heroShadow() => [
        BoxShadow(
          color: bgDeep.withValues(alpha: 0.28),
          blurRadius: 26,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> accentShadow() => [
        BoxShadow(
          color: accent.withValues(alpha: 0.36),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];
}

class McTheme {
  static ThemeData buildTheme() {
    final base = ThemeData(
      fontFamily: 'Arial',
      useMaterial3: true,
      scaffoldBackgroundColor: McColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: McColors.petrolBase,
        primary: McColors.petrolBase,
        secondary: McColors.accent,
        surface: McColors.surface,
        error: McColors.danger,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Arial',
        fontFamilyFallback: const ['Arial', 'Helvetica', 'sans-serif'],
      ),
      primaryTextTheme: base.primaryTextTheme.apply(
        fontFamily: 'Arial',
        fontFamilyFallback: const ['Arial', 'Helvetica', 'sans-serif'],
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: McColors.bgDeep,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Arial',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: McColors.bgDeep,
        contentTextStyle: const TextStyle(
          fontFamily: 'Arial',
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
