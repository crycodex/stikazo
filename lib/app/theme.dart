import 'package:material_ui/material_ui.dart';

/// Paleta de Stikazo: verde, negro y blanco, al estilo de WhatsApp.
abstract final class AppColors {
  /// Verde de marca (logo, acentos).
  static const green = Color(0xFF25D366);

  /// Verde oscuro para acciones en modo claro (contraste AA sobre blanco).
  static const greenDark = Color(0xFF008069);

  /// Verde de acento en modo oscuro.
  static const greenNight = Color(0xFF00A884);

  static const ink = Color(0xFF111B21);
  static const inkSoft = Color(0xFF54656F);
  static const black = Color(0xFF0B141A);
  static const surfaceNight = Color(0xFF111B21);
  static const surfaceNightHigh = Color(0xFF202C33);
  static const white = Color(0xFFFFFFFF);
  static const lightGrey = Color(0xFFF0F2F5);
  static const greenTint = Color(0xFFD9FDD3);

  /// Fondos sugeridos para stickers de texto.
  static const stickerBackgrounds = <Color>[
    Color(0x00000000),
    white,
    black,
    green,
    Color(0xFFFFD60A),
    Color(0xFFFF4D6D),
    Color(0xFF4D96FF),
  ];

  /// Colores sugeridos para el texto de un sticker.
  static const textColors = <Color>[
    white,
    black,
    green,
    Color(0xFFFFD60A),
    Color(0xFFFF4D6D),
    Color(0xFF4D96FF),
  ];
}

/// Tema Material 3 claro y oscuro con la paleta de [AppColors].
abstract final class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.greenDark,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.greenTint,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.green,
      onSecondary: AppColors.ink,
      secondaryContainer: AppColors.greenTint,
      onSecondaryContainer: AppColors.ink,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkSoft,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: Color(0xFFF7F8FA),
      surfaceContainer: AppColors.lightGrey,
      surfaceContainerHigh: Color(0xFFE9EDEF),
      surfaceContainerHighest: Color(0xFFE2E6E9),
      outline: Color(0xFF8696A0),
      outlineVariant: Color(0xFFD1D7DB),
      error: Color(0xFFD32F2F),
      onError: AppColors.white,
    ),
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.greenNight,
      onPrimary: AppColors.black,
      primaryContainer: Color(0xFF005C4B),
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.green,
      onSecondary: AppColors.black,
      secondaryContainer: Color(0xFF103529),
      onSecondaryContainer: AppColors.white,
      surface: AppColors.black,
      onSurface: Color(0xFFE9EDEF),
      onSurfaceVariant: Color(0xFF8696A0),
      surfaceContainerLowest: AppColors.black,
      surfaceContainerLow: AppColors.surfaceNight,
      surfaceContainer: AppColors.surfaceNight,
      surfaceContainerHigh: AppColors.surfaceNightHigh,
      surfaceContainerHighest: Color(0xFF2A3942),
      outline: Color(0xFF8696A0),
      outlineVariant: Color(0xFF2A3942),
      error: Color(0xFFF15C6D),
      onError: AppColors.black,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? const Color(0xFF103529)
            : AppColors.greenTint,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? (isDark ? AppColors.green : AppColors.ink)
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.greenNight : AppColors.green,
        foregroundColor: AppColors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      cardTheme: CardThemeData(
        shape: shape,
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primaryContainer,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.surfaceNightHigh : AppColors.ink,
        contentTextStyle: const TextStyle(color: AppColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
