import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum PrismThemePreset {
  obsidianIndigo('Obsidian Indigo'),
  midnightEmerald('Midnight Emerald'),
  crimsonVelvet('Crimson Velvet'),
  arcticSlate('Arctic Slate'),
  pureMonochrome('Pure B/W');

  const PrismThemePreset(this.label);
  final String label;
}

class PrismPalette {
  const PrismPalette({
    required this.isDark,
    required this.canvasBase,
    required this.canvasDeep,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.orbAccent,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.glassTint,
    required this.glassHighlight,
    required this.glassBorder,
    required this.present,
    required this.absent,
    required this.warning,
    required this.cancelled,
  });

  final bool isDark;
  final Color canvasBase;
  final Color canvasDeep;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color orbAccent;
  final Color accent;
  final Color accentSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color glassTint;
  final Color glassHighlight;
  final Color glassBorder;
  final Color present;
  final Color absent;
  final Color warning;
  final Color cancelled;

  static PrismPalette of(PrismThemePreset preset, Brightness brightness) {
    final dark = brightness == Brightness.dark;

    switch (preset) {
      case PrismThemePreset.obsidianIndigo:
        return dark
            ? const PrismPalette(
          isDark: true,
          canvasBase: Color(0xFF07080F),
          canvasDeep: Color(0xFF0D1020),
          orbPrimary: Color(0xFF3E4BFF),
          orbSecondary: Color(0xFF7B3FE4),
          orbAccent: Color(0xFF1D7AFC),
          accent: Color(0xFF7A8CFF),
          accentSoft: Color(0xFF232B54),
          textPrimary: Color(0xFFF4F6FC),
          textSecondary: Color(0xFFB5BDD6),
          textMuted: Color(0xFF727B96),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF34D399),
          absent: Color(0xFFF87171),
          warning: Color(0xFFFBBF24),
          cancelled: Color(0xFF94A3B8),
        )
            : const PrismPalette(
          isDark: false,
          canvasBase: Color(0xFFF3F5FB),
          canvasDeep: Color(0xFFE6EBF7),
          orbPrimary: Color(0xFF92A2FF),
          orbSecondary: Color(0xFFC4A5FF),
          orbAccent: Color(0xFF8CC5FF),
          accent: Color(0xFF4455E6),
          accentSoft: Color(0xFFDCE1FF),
          textPrimary: Color(0xFF0E1324),
          textSecondary: Color(0xFF4A536E),
          textMuted: Color(0xFF7C85A0),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF059669),
          absent: Color(0xFFDC2626),
          warning: Color(0xFFD97706),
          cancelled: Color(0xFF64748B),
        );

      case PrismThemePreset.midnightEmerald:
        return dark
            ? const PrismPalette(
          isDark: true,
          canvasBase: Color(0xFF060C0B),
          canvasDeep: Color(0xFF0B1815),
          orbPrimary: Color(0xFF10B981),
          orbSecondary: Color(0xFF0D9488),
          orbAccent: Color(0xFF2563EB),
          accent: Color(0xFF4ADEB0),
          accentSoft: Color(0xFF13382E),
          textPrimary: Color(0xFFF2FAF7),
          textSecondary: Color(0xFFA9C4BC),
          textMuted: Color(0xFF6A857D),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF34D399),
          absent: Color(0xFFF87171),
          warning: Color(0xFFFBBF24),
          cancelled: Color(0xFF94A3B8),
        )
            : const PrismPalette(
          isDark: false,
          canvasBase: Color(0xFFF1F8F5),
          canvasDeep: Color(0xFFE1F0EA),
          orbPrimary: Color(0xFF6EE7B7),
          orbSecondary: Color(0xFF5EEAD4),
          orbAccent: Color(0xFF93C5FD),
          accent: Color(0xFF059669),
          accentSoft: Color(0xFFD1FAE5),
          textPrimary: Color(0xFF0A1F1A),
          textSecondary: Color(0xFF3E5E55),
          textMuted: Color(0xFF6F8F86),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF059669),
          absent: Color(0xFFDC2626),
          warning: Color(0xFFD97706),
          cancelled: Color(0xFF64748B),
        );

      case PrismThemePreset.crimsonVelvet:
        return dark
            ? const PrismPalette(
          isDark: true,
          canvasBase: Color(0xFF0D070A),
          canvasDeep: Color(0xFF1A0D14),
          orbPrimary: Color(0xFFE11D48),
          orbSecondary: Color(0xFF9333EA),
          orbAccent: Color(0xFFF43F5E),
          accent: Color(0xFFFB7185),
          accentSoft: Color(0xFF421825),
          textPrimary: Color(0xFFFCF4F6),
          textSecondary: Color(0xFFD1B3BC),
          textMuted: Color(0xFF8C6D77),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF34D399),
          absent: Color(0xFFFB7185),
          warning: Color(0xFFFBBF24),
          cancelled: Color(0xFF9CA3AF),
        )
            : const PrismPalette(
          isDark: false,
          canvasBase: Color(0xFFFBF4F6),
          canvasDeep: Color(0xFFF4E4E9),
          orbPrimary: Color(0xFFFDA4AF),
          orbSecondary: Color(0xFFD8B4FE),
          orbAccent: Color(0xFFFECDD3),
          accent: Color(0xFFE11D48),
          accentSoft: Color(0xFFFFE4E6),
          textPrimary: Color(0xFF210C13),
          textSecondary: Color(0xFF63434E),
          textMuted: Color(0xFF947580),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF059669),
          absent: Color(0xFFDC2626),
          warning: Color(0xFFD97706),
          cancelled: Color(0xFF64748B),
        );

      case PrismThemePreset.arcticSlate:
        return dark
            ? const PrismPalette(
          isDark: true,
          canvasBase: Color(0xFF070B10),
          canvasDeep: Color(0xFF0F1722),
          orbPrimary: Color(0xFF0EA5E9),
          orbSecondary: Color(0xFF64748B),
          orbAccent: Color(0xFF38BDF8),
          accent: Color(0xFF56CCF2),
          accentSoft: Color(0xFF153042),
          textPrimary: Color(0xFFF1F7FC),
          textSecondary: Color(0xFFAEC0D1),
          textMuted: Color(0xFF6C7E91),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF34D399),
          absent: Color(0xFFF87171),
          warning: Color(0xFFFBBF24),
          cancelled: Color(0xFF94A3B8),
        )
            : const PrismPalette(
          isDark: false,
          canvasBase: Color(0xFFF2F6FA),
          canvasDeep: Color(0xFFE3ECF5),
          orbPrimary: Color(0xFF7DD3FC),
          orbSecondary: Color(0xFFCBD5E1),
          orbAccent: Color(0xFFBAE6FD),
          accent: Color(0xFF0284C7),
          accentSoft: Color(0xFFE0F2FE),
          textPrimary: Color(0xFF0C1824),
          textSecondary: Color(0xFF475B6E),
          textMuted: Color(0xFF7B8FA3),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF059669),
          absent: Color(0xFFDC2626),
          warning: Color(0xFFD97706),
          cancelled: Color(0xFF64748B),
        );

      case PrismThemePreset.pureMonochrome:
        return dark
            ? const PrismPalette(
          isDark: true,
          canvasBase: Color(0xFF000000),
          canvasDeep: Color(0xFF0A0A0A),
          orbPrimary: Color(0xFF3A3A3A),
          orbSecondary: Color(0xFF222222),
          orbAccent: Color(0xFF4A4A4A),
          accent: Color(0xFFFFFFFF),
          accentSoft: Color(0xFF262626),
          textPrimary: Color(0xFFFFFFFF),
          textSecondary: Color(0xFFB3B3B3),
          textMuted: Color(0xFF737373),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFFFFFFFF),
          present: Color(0xFF4ADE80),
          absent: Color(0xFFF87171),
          warning: Color(0xFFFBBF24),
          cancelled: Color(0xFF8E8E93),
        )
            : const PrismPalette(
          isDark: false,
          canvasBase: Color(0xFFFFFFFF),
          canvasDeep: Color(0xFFF2F2F2),
          orbPrimary: Color(0xFFD4D4D4),
          orbSecondary: Color(0xFFE5E5E5),
          orbAccent: Color(0xFFC8C8C8),
          accent: Color(0xFF0A0A0A),
          accentSoft: Color(0xFFE5E5E5),
          textPrimary: Color(0xFF000000),
          textSecondary: Color(0xFF4A4A4A),
          textMuted: Color(0xFF7A7A7A),
          glassTint: Color(0xFFFFFFFF),
          glassHighlight: Color(0xFFFFFFFF),
          glassBorder: Color(0xFF000000),
          present: Color(0xFF15803D),
          absent: Color(0xFFB91C1C),
          warning: Color(0xFFB45309),
          cancelled: Color(0xFF525252),
        );
    }
  }
}

class PrismThemeExtension extends ThemeExtension<PrismThemeExtension> {
  const PrismThemeExtension({required this.palette});
  final PrismPalette palette;

  @override
  PrismThemeExtension copyWith({PrismPalette? palette}) =>
      PrismThemeExtension(palette: palette ?? this.palette);

  @override
  PrismThemeExtension lerp(ThemeExtension<PrismThemeExtension>? other, double t) {
    if (other is! PrismThemeExtension) return this;
    return t < 0.5 ? this : other;
  }
}

extension PrismContextX on BuildContext {
  PrismPalette get prism =>
      Theme.of(this).extension<PrismThemeExtension>()!.palette;
}

ThemeData buildPrismTheme(PrismThemePreset preset, Brightness brightness) {
  final palette = PrismPalette.of(preset, brightness);
  final baseText = GoogleFonts.plusJakartaSansTextTheme(
    brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.canvasBase,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      primary: palette.accent,
      surface: palette.canvasDeep,
    ),
    textTheme: baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        color: palette.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        color: palette.textPrimary,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: palette.textPrimary,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        color: palette.textSecondary,
      ),
      labelMedium: baseText.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    extensions: [PrismThemeExtension(palette: palette)],
  );
}