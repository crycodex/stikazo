import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/app.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/settings/domain/app_settings.dart';

import 'helpers/memory_stores.dart';

void main() {
  Future<MemorySettingsStore> pumpApp(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(onboardingSeen: true),
  }) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'EC')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final store = MemorySettingsStore(settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creationsProvider.overrideWith((ref) async => const []),
          whatsAppInstalledProvider.overrideWith((ref) async => false),
          settingsStoreProvider.overrideWith((ref) async => store),
          packsStoreProvider.overrideWith((ref) async => MemoryPacksStore()),
          developerAppsProvider.overrideWith((ref) async => const []),
        ],
        child: const StikazoApp(),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('la app arranca en español con la colección vacía', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Stikazo'), findsOneWidget);
    expect(find.text('Tu colección está vacía'), findsOneWidget);
    expect(find.text('Stickers'), findsOneWidget);
    expect(find.text('Packs'), findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.byKey(const Key('createFab')), findsOneWidget);
  });

  testWidgets('la primera vez muestra la introducción y luego no', (
    tester,
  ) async {
    final store = await pumpApp(tester, settings: const AppSettings());

    expect(find.text('Crea stickers en segundos'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboardingNext')));
    await tester.pumpAndSettle();
    expect(find.text('Ponles sonido'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboardingSkip')));
    await tester.pumpAndSettle();
    expect(find.text('Tu colección está vacía'), findsOneWidget);
    expect(store.settings.onboardingSeen, isTrue);
  });

  testWidgets('pestañas Packs y Ajustes; el tema se guarda', (tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.byKey(const Key('tab-packs')));
    await tester.pumpAndSettle();
    expect(
      find.text('Aún no tienes packs. Crea uno y agrega tus stickers.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('tab-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();
    expect(store.settings.themeMode, ThemeMode.dark);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('el FAB abre la hoja con las cuatro fuentes', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('createFab')));
    await tester.pumpAndSettle();
    for (final label in ['Galería', 'Cámara', 'Foto', 'Texto']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('con el teléfono en inglés, la app sale en inglés', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creationsProvider.overrideWith((ref) async => const []),
          whatsAppInstalledProvider.overrideWith((ref) async => false),
          settingsStoreProvider.overrideWith(
            (ref) async =>
                MemorySettingsStore(const AppSettings(onboardingSeen: true)),
          ),
          packsStoreProvider.overrideWith((ref) async => MemoryPacksStore()),
          developerAppsProvider.overrideWith((ref) async => const []),
        ],
        child: const StikazoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
