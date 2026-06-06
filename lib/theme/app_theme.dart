// lib/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Palette ──────────────────────────────────────────────────────────────────
  static const _darkBg      = Color(0xFF0A0A0A);
  static const _darkSurface = Color(0xFF141414);
  static const _darkCard    = Color(0xFF1C1C1C);
  static const _darkBorder  = Color(0xFF2A2A2A);
  static const _darkText    = Color(0xFFEEEEEE);
  static const _darkMuted   = Color(0xFF888888);

  static const _lightBg      = Color(0xFFF2F0EB);
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightCard    = Color(0xFFFFFFFF);
  static const _lightBorder  = Color(0xFFE8E5DF);
  static const _lightText    = Color(0xFF1A1A1A);
  static const _lightMuted   = Color(0xFF8A8780);

  static const accent = Color(0xFFD4C9B0);

  // ── Text styles ───────────────────────────────────────────────────────────────
  static TextTheme _textTheme(Color primary, Color secondary) => TextTheme(
        displayLarge: GoogleFonts.cormorantGaramond(
            fontSize: 36, fontWeight: FontWeight.w400, color: primary),
        displayMedium: GoogleFonts.cormorantGaramond(
            fontSize: 28, fontWeight: FontWeight.w400, color: primary),
        titleLarge: GoogleFonts.cormorantGaramond(
            fontSize: 22, fontWeight: FontWeight.w500, color: primary),
        titleMedium: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: FontWeight.w500, color: primary),
        bodyLarge: GoogleFonts.dmSans(fontSize: 15, color: primary),
        bodyMedium: GoogleFonts.dmSans(fontSize: 13, color: secondary),
        labelSmall: GoogleFonts.dmSans(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: secondary),
      );

  // ── Dark theme ────────────────────────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _darkBg,
        colorScheme: const ColorScheme.dark(
          surface: _darkSurface,
          onSurface: _darkText,
          primary: _darkText,
          onPrimary: _darkBg,
          secondary: _darkMuted,
          outline: _darkBorder,
        ),
        textTheme: _textTheme(_darkText, _darkMuted),
        cardColor: _darkCard,
        dividerColor: _darkBorder,
        inputDecorationTheme: _inputTheme(_darkCard, _darkBorder, _darkMuted, _darkText),
        elevatedButtonTheme: _elevatedBtn(_darkText, _darkBg),
        outlinedButtonTheme: _outlinedBtn(_darkBorder, _darkText),
        extensions: const [SpendColors(
          bg: _darkBg,
          surface: _darkSurface,
          card: _darkCard,
          border: _darkBorder,
          text: _darkText,
          muted: _darkMuted,
        )],
      );

  // ── Light theme ───────────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: _lightBg,
        colorScheme: const ColorScheme.light(
          surface: _lightSurface,
          onSurface: _lightText,
          primary: _lightText,
          onPrimary: _lightBg,
          secondary: _lightMuted,
          outline: _lightBorder,
        ),
        textTheme: _textTheme(_lightText, _lightMuted),
        cardColor: _lightCard,
        dividerColor: _lightBorder,
        inputDecorationTheme: _inputTheme(_lightCard, _lightBorder, _lightMuted, _lightText),
        elevatedButtonTheme: _elevatedBtn(_lightText, _lightBg),
        outlinedButtonTheme: _outlinedBtn(_lightBorder, _lightText),
        extensions: const [SpendColors(
          bg: _lightBg,
          surface: _lightSurface,
          card: _lightCard,
          border: _lightBorder,
          text: _lightText,
          muted: _lightMuted,
        )],
      );

  static InputDecorationTheme _inputTheme(
          Color fill, Color border, Color hint, Color text) =>
      InputDecorationTheme(
        filled: true,
        fillColor: fill,
        hintStyle: GoogleFonts.dmSans(color: hint, fontSize: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: text, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );

  static ElevatedButtonThemeData _elevatedBtn(Color bg, Color fg) =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      );

  static OutlinedButtonThemeData _outlinedBtn(Color border, Color fg) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w500, fontSize: 15),
        ),
      );
}

// ── Custom theme extension ────────────────────────────────────────────────────
class SpendColors extends ThemeExtension<SpendColors> {
  final Color bg, surface, card, border, text, muted;
  const SpendColors({
    required this.bg,
    required this.surface,
    required this.card,
    required this.border,
    required this.text,
    required this.muted,
  });

  @override
  SpendColors copyWith({Color? bg, Color? surface, Color? card, Color? border, Color? text, Color? muted}) =>
      SpendColors(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        card: card ?? this.card,
        border: border ?? this.border,
        text: text ?? this.text,
        muted: muted ?? this.muted,
      );

  @override
  SpendColors lerp(SpendColors? other, double t) {
    if (other == null) return this;
    return SpendColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

extension ThemeContext on BuildContext {
  SpendColors get colors => Theme.of(this).extension<SpendColors>()!;
  TextTheme get txt => Theme.of(this).textTheme;
}