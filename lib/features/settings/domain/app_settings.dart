import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

/// Preferencias de la app guardadas en `settings.json`.
@immutable
class AppSettings {
  const new({this.themeMode = ThemeMode.system, this.onboardingSeen = false});

  factory fromJson(Map<String, Object?> json) => AppSettings(
    themeMode: ThemeMode.values.asNameMap()[json['themeMode']] ??
        ThemeMode.system,
    onboardingSeen: json['onboardingSeen'] as bool? ?? false,
  );

  final ThemeMode themeMode;
  final bool onboardingSeen;

  AppSettings copyWith({ThemeMode? themeMode, bool? onboardingSeen}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'onboardingSeen': onboardingSeen,
  };
}
