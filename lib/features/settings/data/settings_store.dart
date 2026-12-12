import 'dart:convert';
import 'dart:io';

import 'package:stikazo/features/settings/domain/app_settings.dart';

/// Lee y guarda [AppSettings] en un archivo JSON.
class SettingsStore {
  const new(this.file);

  final File file;

  Future<AppSettings> load() async {
    if (!file.existsSync()) return const AppSettings();
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is Map<String, Object?>) return AppSettings.fromJson(json);
    } on FormatException {
      // Archivo dañado: se vuelve a los valores por defecto.
    }
    return const AppSettings();
  }

  Future<void> save(AppSettings settings) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(settings.toJson()));
  }
}
