import 'package:material_ui/material_ui.dart';

/// Tema Material 3 con modo claro y oscuro.
abstract final class AppTheme {
  static const _seed = Color(0xFF25D366);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
  );

  static final ThemeData dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
  );
}
