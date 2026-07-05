import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Deep-space palette built around Flutter's own sky-blue,
/// with a violet counterweight for depth.
abstract class Palette {
  static const bg = Color(0xFF070B14); // near-black navy
  static const surface = Color(0xFF0E1524); // card base
  static const surfaceHi = Color(0xFF16203A); // raised card
  static const stroke = Color(0xFF223052); // hairline borders
  static const cyan = Color(0xFF4FC3F7); // Flutter sky
  static const blue = Color(0xFF2196F3);
  static const violet = Color(0xFF8B5CF6);
  static const amber = Color(0xFFFFC46B); // rare warm accent
  static const text = Color(0xFFEAF0FA);
  static const textDim = Color(0xFF8A96B4);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyan, blue, violet],
  );
}

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: Palette.bg,
      colorScheme: const ColorScheme.dark(
        primary: Palette.cyan,
        secondary: Palette.violet,
        surface: Palette.surface,
      ),
    );

    final body = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: Palette.text,
      displayColor: Palette.text,
    );

    // Space Grotesk for display — geometric, slightly technical,
    // reads "engineer" without falling back to a default sans.
    final display = GoogleFonts.spaceGrotesk();

    return base.copyWith(
      textTheme: body.copyWith(
        displayLarge: display.copyWith(
          fontSize: 64, fontWeight: FontWeight.w700, height: 1.02,
          letterSpacing: -1.5, color: Palette.text,
        ),
        displayMedium: display.copyWith(
          fontSize: 40, fontWeight: FontWeight.w700, height: 1.05,
          letterSpacing: -1.0, color: Palette.text,
        ),
        headlineMedium: display.copyWith(
          fontSize: 26, fontWeight: FontWeight.w600, color: Palette.text,
        ),
        titleMedium: display.copyWith(
          fontSize: 18, fontWeight: FontWeight.w600, color: Palette.text,
        ),
        bodyLarge: body.bodyLarge?.copyWith(
          fontSize: 16, height: 1.65, color: Palette.textDim,
        ),
        bodyMedium: body.bodyMedium?.copyWith(
          fontSize: 14, height: 1.6, color: Palette.textDim,
        ),
        labelSmall: body.labelSmall?.copyWith(
          fontSize: 11, letterSpacing: 2.5, fontWeight: FontWeight.w600,
          color: Palette.cyan,
        ),
      ),
    );
  }
}
