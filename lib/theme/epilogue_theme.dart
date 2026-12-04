import 'package:flutter/material.dart';
import '../config/reader_config.dart';

class ThemePalette {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color starGold;
  final Color cyanAccent;
  final Color greenAccent;
  final Color dangerAccent;
  final Brightness brightness;

  const ThemePalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.starGold,
    required this.cyanAccent,
    required this.greenAccent,
    required this.dangerAccent,
    required this.brightness,
  });

  static const ThemePalette paperLight = ThemePalette(
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEEEFF2),
    border: Color(0x00000000),
    borderStrong: Color(0x00000000),
    textPrimary: Color(0xFF181A1F),
    textSecondary: Color(0xFF565B66),
    textMuted: Color(0xFF8E94A0),
    accent: Color(0xFF334155),
    starGold: Color(0xFFB5853E),
    cyanAccent: Color(0xFF3B7A8C),
    greenAccent: Color(0xFF47835B),
    dangerAccent: Color(0xFFB55050),
    brightness: Brightness.light,
  );

  static const ThemePalette sepiaWarm = ThemePalette(
    background: Color(0xFFF8EED9),
    surface: Color(0xFFF3E6CA),
    surfaceElevated: Color(0xFFEAD9B7),
    border: Color(0x00000000),
    borderStrong: Color(0x00000000),
    textPrimary: Color(0xFF2F2619),
    textSecondary: Color(0xFF63543E),
    textMuted: Color(0xFF938166),
    accent: Color(0xFF7B4F2C),
    starGold: Color(0xFFB77B35),
    cyanAccent: Color(0xFF3D7D76),
    greenAccent: Color(0xFF49764E),
    dangerAccent: Color(0xFFA44844),
    brightness: Brightness.light,
  );

  static const ThemePalette slateGray = ThemePalette(
    background: Color(0xFF111622),
    surface: Color(0xFF192030),
    surfaceElevated: Color(0xFF222B3F),
    border: Color(0x00000000),
    borderStrong: Color(0x00000000),
    textPrimary: Color(0xFFE9EDF5),
    textSecondary: Color(0xFF9BA5B8),
    textMuted: Color(0xFF697489),
    accent: Color(0xFF6FA8C7),
    starGold: Color(0xFFCFA75E),
    cyanAccent: Color(0xFF6FA8C7),
    greenAccent: Color(0xFF6DA67E),
    dangerAccent: Color(0xFFC96F74),
    brightness: Brightness.dark,
  );

  static const ThemePalette oledDark = ThemePalette(
    background: Color(0xFF000000),
    surface: Color(0xFF111214),
    surfaceElevated: Color(0xFF1B1D21),
    border: Color(0x00000000),
    borderStrong: Color(0x00000000),
    textPrimary: Color(0xFFECEEF2),
    textSecondary: Color(0xFFA0A4AE),
    textMuted: Color(0xFF6D717C),
    accent: Color(0xFF72A8C9),
    starGold: Color(0xFFD1AA63),
    cyanAccent: Color(0xFF5FA6B5),
    greenAccent: Color(0xFF6CA880),
    dangerAccent: Color(0xFFCA7276),
    brightness: Brightness.dark,
  );

  static ThemePalette fourthWall(String hexCode) {
    Color bg = _parseColor(hexCode, const Color(0xFF0A192F));
    final surface = Color.alphaBlend(Colors.white.withValues(alpha: 0.05), bg);
    final surfaceElevated = Color.alphaBlend(Colors.white.withValues(alpha: 0.10), bg);

    return ThemePalette(
      background: bg,
      surface: surface,
      surfaceElevated: surfaceElevated,
      border: Colors.transparent,
      borderStrong: Colors.transparent,
      textPrimary: const Color(0xFFE4ECF7),
      textSecondary: const Color(0xFF8C98B3),
      textMuted: const Color(0xFF5F6C87),
      accent: const Color(0xFF6CC7B6),
      starGold: const Color(0xFFD6B46C),
      cyanAccent: const Color(0xFF6CC7B6),
      greenAccent: const Color(0xFF6CC7B6),
      dangerAccent: const Color(0xFFD16D7D),
      brightness: Brightness.dark,
    );
  }

  static Color _parseColor(String hex, Color fallback) {
    try {
      String clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) {
        clean = 'FF$clean';
      }
      if (clean.length == 8) {
        return Color(int.parse(clean, radix: 16));
      }
    } catch (_) {}
    return fallback;
  }
}

class EpilogueTheme {
  static const double radiusCard = 20.0;
  static const double radiusSheet = 28.0;
  static const double radiusControl = 14.0;
  static const double radiusPill = 999.0;

  static ThemePalette _currentPalette = ThemePalette.paperLight;

  static List<BoxShadow> get softFloatingShadow => [
        BoxShadow(
          color: Colors.black.withValues(
            alpha: _currentPalette.brightness == Brightness.dark ? 0.36 : 0.08,
          ),
          blurRadius: 24,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
      ];

  static void applyConfig(ReaderConfig config) {
    if (config.fourthWallActive) {
      _currentPalette = ThemePalette.fourthWall(config.fourthWallHexColor);
    } else {
      switch (config.themePreset) {
        case ReaderThemePreset.paperLight:
          _currentPalette = ThemePalette.paperLight;
          break;
        case ReaderThemePreset.sepiaWarm:
          _currentPalette = ThemePalette.sepiaWarm;
          break;
        case ReaderThemePreset.slateGray:
          _currentPalette = ThemePalette.slateGray;
          break;
        case ReaderThemePreset.oledDark:
          _currentPalette = ThemePalette.oledDark;
          break;
      }
    }
  }

  static Color get background => _currentPalette.background;
  static Color get surface => _currentPalette.surface;
  static Color get surfaceElevated => _currentPalette.surfaceElevated;
  static Color get border => _currentPalette.border;
  static Color get borderStrong => _currentPalette.borderStrong;

  static Color get textPrimary => _currentPalette.textPrimary;
  static Color get textSecondary => _currentPalette.textSecondary;
  static Color get textMuted => _currentPalette.textMuted;

  static Color get accent => _currentPalette.accent;
  static Color get starGold => _currentPalette.starGold;
  static Color get cyanAccent => _currentPalette.cyanAccent;
  static Color get greenAccent => _currentPalette.greenAccent;
  static Color get dangerAccent => _currentPalette.dangerAccent;

  static Brightness get brightness => _currentPalette.brightness;

  static ThemeData lightTheme() => buildThemeData(const ReaderConfig());

  static ThemeData buildThemeData([ReaderConfig? config]) {
    if (config != null) {
      applyConfig(config);
    }

    final isDark = _currentPalette.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: _currentPalette.brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: _currentPalette.brightness,
        primary: accent,
        onPrimary: isDark ? const Color(0xFF0A192F) : Colors.white,
        secondary: cyanAccent,
        onSecondary: isDark ? const Color(0xFF0A192F) : Colors.white,
        tertiary: greenAccent,
        onTertiary: Colors.white,
        error: dangerAccent,
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        outline: border,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusSheet)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Colors.transparent,
        thickness: 0,
        space: 12,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevated,
        selectedColor: accent.withValues(alpha: 0.16),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusPill),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusControl),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        elevation: 0,
      ),
    );
  }
}
