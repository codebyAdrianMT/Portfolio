import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.inverse,
    required this.onInverse,
    required this.accentOnInverse,
    required this.danger,
  });

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;
  final Color accent;
  final Color onAccent;
  final Color accentText;
  final Color inverse;
  final Color onInverse;
  final Color accentOnInverse;
  final Color danger;

  static const light = AppPalette(
    background: Color(0xFFF2F6F5),
    surface: Color(0xFFE3ECEA),
    ink: Color(0xFF08110F),
    muted: Color(0xFF4F6360),
    line: Color(0xFFCFDAD7),
    accent: Color(0xFF14B8A6),
    onAccent: Color(0xFF021412),
    accentText: Color(0xFF0B766B),
    inverse: Color(0xFF08110F),
    onInverse: Color(0xFFF2F6F5),
    accentOnInverse: Color(0xFF2DD4BF),
    danger: Color(0xFFFF7A6B),
  );

  static const dark = AppPalette(
    background: Color(0xFF070D0C),
    surface: Color(0xFF0F1817),
    ink: Color(0xFFEFF6F4),
    muted: Color(0xFF98ADA9),
    line: Color(0xFF1E2C2A),
    accent: Color(0xFF2DD4BF),
    onAccent: Color(0xFF021412),
    accentText: Color(0xFF2DD4BF),
    inverse: Color(0xFFEFF6F4),
    onInverse: Color(0xFF070D0C),
    accentOnInverse: Color(0xFF0B766B),
    danger: Color(0xFFB3261E),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? line,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    Color? inverse,
    Color? onInverse,
    Color? accentOnInverse,
    Color? danger,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentText: accentText ?? this.accentText,
      inverse: inverse ?? this.inverse,
      onInverse: onInverse ?? this.onInverse,
      accentOnInverse: accentOnInverse ?? this.accentOnInverse,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      inverse: Color.lerp(inverse, other.inverse, t)!,
      onInverse: Color.lerp(onInverse, other.onInverse, t)!,
      accentOnInverse: Color.lerp(accentOnInverse, other.accentOnInverse, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
      ).copyWith(surface: p.background, onSurface: p.ink, primary: p.ink, onPrimary: p.background),
      textTheme: GoogleFonts.archivoTextTheme(
        base.textTheme,
      ).apply(bodyColor: p.ink, displayColor: p.ink),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStatePropertyAll(p.ink.withValues(alpha: 0.28)),
      ),
      extensions: [p],
    );
  }
}

class AppType {
  static TextStyle display(
    BuildContext context,
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w500,
    double height = 1.0,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: -size * 0.035,
      color: color ?? context.palette.ink,
    );
  }

  static TextStyle outline(BuildContext context, double size, {Color? color, double? stroke}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: FontWeight.w500,
      height: 1.0,
      letterSpacing: -size * 0.035,
      foreground:
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke ?? (size > 90 ? 2.0 : 1.3)
            ..color = color ?? context.palette.ink,
    );
  }

  static TextStyle body(
    BuildContext context, {
    double size = 17,
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.6,
  }) {
    return GoogleFonts.archivo(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? context.palette.muted,
    );
  }

  static TextStyle label(BuildContext context, {Color? color, double size = 12}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: FontWeight.w500,
      height: 1.2,
      letterSpacing: 1.8,
      color: color ?? context.palette.muted,
    );
  }
}
