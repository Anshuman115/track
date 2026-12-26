import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/onboarding/application/user_profile_controller.dart';
import '../../features/onboarding/domain/user_profile.dart';

final traceThemeProvider = Provider<ThemeData>((ref) {
  final accent = ref.watch(
    userProfileControllerProvider.select((profile) => profile.accentColor),
  );

  return buildTraceTheme(accent);
});

ThemeData buildTraceTheme(TraceAccent accent) {
  final palette = accent.palette;
  final baseTextTheme = Typography.whiteMountainView.apply(
    bodyColor: TraceColors.textPrimary,
    displayColor: TraceColors.textPrimary,
    fontFamily: TraceFonts.spaceGrotesk,
  );

  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: TraceColors.background,
    canvasColor: TraceColors.background,
    colorScheme: ColorScheme.dark(
      primary: palette.primary,
      primaryContainer: palette.dark,
      secondary: palette.light,
      surface: TraceColors.surface,
      error: TraceColors.error,
    ),
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      labelSmall: baseTextTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
      ),
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: TraceColors.border,
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: TraceColors.border),
        borderRadius: BorderRadius.zero,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.primary, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: TraceColors.border),
        borderRadius: BorderRadius.zero,
      ),
      hintStyle: const TextStyle(
        fontFamily: TraceFonts.spaceGrotesk,
        color: TraceColors.textMuted,
        fontSize: 14,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}

class TraceFonts {
  static const spaceGrotesk = 'SpaceGrotesk';
  static const mono = 'IBMPlexMono';
}

class TraceColors {
  static const background = Color(0xFF111312);
  static const surface = Color(0xFF1A1C1B);
  static const border = Color(0xFF3E4240);
  static const textPrimary = Color(0xFFF3F4F6);
  static const textMuted = Color(0xFF9CA3AF);
  static const error = Color(0xFFEF4444);
}

@immutable
class TraceAccentPalette {
  const TraceAccentPalette({
    required this.primary,
    required this.light,
    required this.dark,
  });

  final Color primary;
  final Color light;
  final Color dark;
}

extension TraceAccentPaletteX on TraceAccent {
  TraceAccentPalette get palette {
    switch (this) {
      case TraceAccent.emerald:
        return const TraceAccentPalette(
          primary: Color(0xFF10B981),
          light: Color(0xFF34D399),
          dark: Color(0xFF059669),
        );
      case TraceAccent.violet:
        return const TraceAccentPalette(
          primary: Color(0xFF8B5CF6),
          light: Color(0xFFA78BFA),
          dark: Color(0xFF6D28D9),
        );
      case TraceAccent.purple:
        return const TraceAccentPalette(
          primary: Color(0xFFA855F7),
          light: Color(0xFFD8B4FE),
          dark: Color(0xFF7E22CE),
        );
      case TraceAccent.crimson:
        return const TraceAccentPalette(
          primary: Color(0xFFE11D48),
          light: Color(0xFFFB7185),
          dark: Color(0xFFBE123C),
        );
      case TraceAccent.red:
        return const TraceAccentPalette(
          primary: Color(0xFFEF4444),
          light: Color(0xFFF87171),
          dark: Color(0xFFB91C1C),
        );
      case TraceAccent.sapphire:
        return const TraceAccentPalette(
          primary: Color(0xFF2563EB),
          light: Color(0xFF60A5FA),
          dark: Color(0xFF1D4ED8),
        );
      case TraceAccent.amber:
        return const TraceAccentPalette(
          primary: Color(0xFFF59E0B),
          light: Color(0xFFFBBF24),
          dark: Color(0xFFD97706),
        );
    }
  }
}

TextStyle monoStyle({
  required double size,
  FontWeight weight = FontWeight.w500,
  Color color = TraceColors.textPrimary,
  double? height,
}) {
  return TextStyle(
    fontFamily: TraceFonts.mono,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
