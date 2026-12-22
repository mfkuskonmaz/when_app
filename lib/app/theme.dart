import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  static const _seed = Color(0xFF1E40AF);
  static const _fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final colors = isLight ? AppColors.light : AppColors.dark;
    final background =
        isLight ? const Color(0xFFF4F6FA) : const Color(0xFF0F172A);

    final base = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final scheme = isLight
        ? base.copyWith(
            primary: _seed,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFDBE6FE),
            onPrimaryContainer: const Color(0xFF1E3A8A),
            secondaryContainer: const Color(0xFFDBE6FE),
            onSecondaryContainer: const Color(0xFF1E3A8A),
            tertiary: const Color(0xFF9A3412),
            surface: background,
            surfaceContainerLow: colors.surfaceCard,
            surfaceContainer: colors.surfaceCard,
            surfaceContainerHigh: colors.surfaceCard,
            surfaceContainerHighest: const Color(0xFFE2E8F0),
            onSurface: const Color(0xFF0F172A),
            onSurfaceVariant: const Color(0xFF475569),
            outline: const Color(0xFF64748B),
            outlineVariant: colors.border,
            error: const Color(0xFFB91C1C),
          )
        : base.copyWith(
            primary: const Color(0xFF93B8FD),
            onPrimary: const Color(0xFF0F172A),
            primaryContainer: const Color(0xFF1E3A6E),
            onPrimaryContainer: const Color(0xFFDBE6FE),
            secondaryContainer: const Color(0xFF1E3A6E),
            onSecondaryContainer: const Color(0xFFDBE6FE),
            tertiary: const Color(0xFFFDBA74),
            surface: background,
            surfaceContainerLow: colors.surfaceCard,
            surfaceContainer: colors.surfaceCard,
            surfaceContainerHigh: colors.surfaceCard,
            surfaceContainerHighest: const Color(0xFF2A3650),
            onSurface: const Color(0xFFF1F5F9),
            onSurfaceVariant: const Color(0xFFB4C0D3),
            outline: const Color(0xFF94A3B8),
            outlineVariant: colors.border,
            error: const Color(0xFFFCA5A5),
          );

    OutlineInputBorder fieldBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _fontFamily,
      textTheme: _textTheme,
      scaffoldBackgroundColor: background,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: _textTheme.headlineSmall!.copyWith(
          fontFamily: _fontFamily,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surfaceCard,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceCard,
        indicatorColor: scheme.secondaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceCard,
        border: fieldBorder(colors.border),
        enabledBorder: fieldBorder(colors.border),
        focusedBorder: fieldBorder(scheme.primary, 2),
        errorBorder: fieldBorder(scheme.error),
        focusedErrorBorder: fieldBorder(scheme.error, 2),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: colors.surfaceCard,
          foregroundColor: scheme.onSurface,
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
          side: BorderSide(color: colors.border),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(48, 48),
          shape: buttonShape,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceCard,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide(color: colors.border),
        showCheckmark: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          side: BorderSide(color: colors.border),
          backgroundColor: colors.surfaceCard,
          shape: buttonShape,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  // Tutarlar alt alta hizalansın diye rakamlar eş genişliklidir.
  static const _tabular = [FontFeature.tabularFigures()];

  static const _textTheme = TextTheme(
    displaySmall: TextStyle(
      fontSize: 38,
      height: 1.15,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      fontFeatures: _tabular,
    ),
    headlineMedium: TextStyle(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      fontFeatures: _tabular,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabular,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      fontFeatures: _tabular,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      fontFeatures: _tabular,
    ),
    bodyLarge: TextStyle(letterSpacing: 0),
    bodyMedium: TextStyle(letterSpacing: 0, fontFeatures: _tabular),
    bodySmall: TextStyle(
      fontSize: 13,
      letterSpacing: 0,
      fontFeatures: _tabular,
    ),
    labelLarge: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0),
    labelSmall: TextStyle(
      fontSize: 12,
      letterSpacing: 0,
      fontFeatures: _tabular,
    ),
  );
}
