import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/create/presentation/home_screen.dart';
import 'package:stikazo/features/library/data/creations_store.dart';
import 'package:stikazo/features/library/domain/creation.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/memory_stores.dart';

/// Deja correr el IO real (archivos) y vuelve a pintar.
Future<void> settleIo(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_col'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Creation make(String id, {bool animated = true, bool audio = false}) {
    final dir = Directory('${tmp.path}/$id')..createSync();
    return Creation(
      id: id,
      directory: dir.path,
      createdAt: DateTime(2026, 1, int.parse(id)),
      duration: const Duration(seconds: 5),
      hasAudio: audio,
      animatedWebp: animated,
      hasWebp: true,
    );
  }

  testWidgets('filtros, selección múltiple y borrado', (tester) async {
    final store = CreationsStore(tmp);
    final all = [make('3', audio: true), make('2', animated: false), make('1')];
    for (final c in all) {
      await tester.runAsync(() => store.save(c));
    }

    await pumpWithRouter(
      tester,
      initial: const HomeScreen(),
      overrides: [
        creationsStoreProvider.overrideWith((ref) async => store),
        creationsProvider.overrideWith((ref) => store.list()),
        whatsAppInstalledProvider.overrideWith((ref) async => true),
        packsStoreProvider.overrideWith((ref) async => MemoryPacksStore()),
      ],
    );
    await settleIo(tester);

    expect(find.byKey(const Key('creation-1')), findsOneWidget);
    expect(find.byKey(const Key('creation-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('filter-sound')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('creation-3')), findsOneWidget);
    expect(find.byKey(const Key('creation-1')), findsNothing);

    await tester.tap(find.byKey(const Key('filter-static')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('creation-2')), findsOneWidget);
    expect(find.byKey(const Key('creation-3')), findsNothing);

    await tester.tap(find.byKey(const Key('filter-all')));
    await tester.pumpAndSettle();

    // Pulsación larga: modo selección.
    await tester.longPress(find.byKey(const Key('creation-1')));
    await tester.pumpAndSettle();
    expect(find.text('1 seleccionados'), findsOneWidget);
    expect(find.byKey(const Key('createFab')), findsNothing);
    await tester.tap(find.byKey(const Key('creation-2')));
    await tester.pumpAndSettle();
    expect(find.text('2 seleccionados'), findsOneWidget);

    await tester.tap(find.byKey(const Key('selectionDelete')));
    await tester.pumpAndSettle();
    expect(
      find.text('¿Borrar 2 stickers? No se puede deshacer.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirmDelete')));
    await settleIo(tester);

    expect(find.byKey(const Key('creation-1')), findsNothing);
    expect(find.byKey(const Key('creation-2')), findsNothing);
    expect(find.byKey(const Key('creation-3')), findsOneWidget);
    expect(find.byKey(const Key('createFab')), findsOneWidget);
    expect(await tester.runAsync(store.list), hasLength(1));
  });
}
