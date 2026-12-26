import 'package:flutter/material.dart';

/// Semantic design tokens matching `brdysch/client/index.css`.
@immutable
class BrdyschColors extends ThemeExtension<BrdyschColors> {
  const BrdyschColors({
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.inkFaint,
    required this.surface,
    required this.surfaceSunken,
    required this.surfaceMuted,
    required this.canvas,
    required this.line,
    required this.lineStrong,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
    required this.danger,
    required this.dangerSoft,
    required this.success,
    required this.successSoft,
    required this.warn,
    required this.warnSoft,
  });

  final Color ink;
  final Color inkSoft;
  final Color inkMuted;
  final Color inkFaint;
  final Color surface;
  final Color surfaceSunken;
  final Color surfaceMuted;
  final Color canvas;
  final Color line;
  final Color lineStrong;
  final Color accent;
  final Color accentSoft;
  final Color accentInk;
  final Color danger;
  final Color dangerSoft;
  final Color success;
  final Color successSoft;
  final Color warn;
  final Color warnSoft;

  static const light = BrdyschColors(
    ink: Color(0xFF0F172A),
    inkSoft: Color(0xFF334155),
    inkMuted: Color(0xFF64748B),
    inkFaint: Color(0xFF94A3B8),
    surface: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF8FAFC),
    surfaceMuted: Color(0xFFF1F5F9),
    canvas: Color(0xFFEEF2F6),
    line: Color(0xFFE2E8F0),
    lineStrong: Color(0xFFCBD5E1),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFDBEAFE),
    accentInk: Color(0xFF1E40AF),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFEE2E2),
    success: Color(0xFF16A34A),
    successSoft: Color(0xFFDCFCE7),
    warn: Color(0xFFB45309),
    warnSoft: Color(0xFFFEF3C7),
  );

  static const dark = BrdyschColors(
    ink: Color(0xFFE7EDF5),
    inkSoft: Color(0xFFC2CCD9),
    inkMuted: Color(0xFF93A1B3),
    inkFaint: Color(0xFF64748B),
    surface: Color(0xFF1B2129),
    surfaceSunken: Color(0xFF151A20),
    surfaceMuted: Color(0xFF262E38),
    canvas: Color(0xFF101418),
    line: Color(0xFF2F3945),
    lineStrong: Color(0xFF445162),
    accent: Color(0xFF5B95F8),
    accentSoft: Color(0xFF1E3358),
    accentInk: Color(0xFFCFE0FF),
    danger: Color(0xFFF47171),
    dangerSoft: Color(0xFF3A1E20),
    success: Color(0xFF4ADE80),
    successSoft: Color(0xFF143524),
    warn: Color(0xFFFBBF24),
    warnSoft: Color(0xFF3A2C12),
  );

  @override
  BrdyschColors copyWith({
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? inkFaint,
    Color? surface,
    Color? surfaceSunken,
    Color? surfaceMuted,
    Color? canvas,
    Color? line,
    Color? lineStrong,
    Color? accent,
    Color? accentSoft,
    Color? accentInk,
    Color? danger,
    Color? dangerSoft,
    Color? success,
    Color? successSoft,
    Color? warn,
    Color? warnSoft,
  }) {
    return BrdyschColors(
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      surface: surface ?? this.surface,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      canvas: canvas ?? this.canvas,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentInk: accentInk ?? this.accentInk,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
    );
  }

  @override
  BrdyschColors lerp(ThemeExtension<BrdyschColors>? other, double t) {
    if (other is! BrdyschColors) return this;
    return BrdyschColors(
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
    );
  }
}

extension BrdyschThemeX on BuildContext {
  BrdyschColors get bc => Theme.of(this).extension<BrdyschColors>() ?? BrdyschColors.light;
}

ThemeData buildBrdyschTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? BrdyschColors.dark : BrdyschColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: Colors.white,
    secondary: c.surfaceMuted,
    onSecondary: c.ink,
    error: c.danger,
    onError: Colors.white,
    surface: c.surface,
    onSurface: c.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.canvas,
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: c.line)),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: c.line),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.inkSoft,
        backgroundColor: c.surface,
        side: BorderSide(color: c.line),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
