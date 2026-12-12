import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/features/settings/data/settings_store.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_settings'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('valores por defecto, guardar y leer', () async {
    final store = SettingsStore(File('${tmp.path}/settings.json'));
    final initial = await store.load();
    expect(initial.themeMode, ThemeMode.system);
    expect(initial.onboardingSeen, isFalse);

    await store.save(
      initial.copyWith(themeMode: ThemeMode.dark, onboardingSeen: true),
    );
    final loaded = await store.load();
    expect(loaded.themeMode, ThemeMode.dark);
    expect(loaded.onboardingSeen, isTrue);
  });

  test('archivo dañado: valores por defecto', () async {
    final file = File('${tmp.path}/settings.json')..writeAsStringSync('[');
    expect((await SettingsStore(file).load()).onboardingSeen, isFalse);
  });
}
