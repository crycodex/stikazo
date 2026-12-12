import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/export/presentation/export_screen.dart';
import 'package:stikazo/features/library/data/creations_store.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_runner.dart';
import '../../../helpers/memory_stores.dart';
import '../../../helpers/projects.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_w'));
  tearDown(() => tmp.deleteSync(recursive: true));

  testWidgets('exporta y navega a la pantalla del sticker', (tester) async {
    final pushed = <String, Object?>{};
    final store = CreationsStore(tmp);
    final packs = MemoryPacksStore(const []);
    await pumpWithRouter(
      tester,
      initial: ExportScreen(project: gifProject()),
      pushed: pushed,
      overrides: [
        stickerExporterProvider.overrideWith(
          (ref) async =>
              StickerExporter(runner: FakeRunner(), store: store, isIOS: true),
        ),
        creationsProvider.overrideWith((ref) => store.list()),
        packsStoreProvider.overrideWith((ref) async => packs),
      ],
    );
    // El exportador escribe archivos reales: deja correr el IO y re-pinta.
    for (var i = 0; i < 40 && pushed['creation'] == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('creation-route'), findsOneWidget);
    expect(pushed['creation'], isNotNull);
    final saved = await tester.runAsync(store.list);
    expect(saved, hasLength(1));
    // El GIF es animado: queda en un pack animado nuevo.
    expect(packs.packs!.single.animated, isTrue);
    expect(packs.packs!.single.stickerIds, [saved!.single.id]);
  });

  testWidgets('cancelar vuelve atrás sin guardar nada', (tester) async {
    final store = CreationsStore(tmp);
    final runner = FakeRunner()..cancelNext = true;
    await pumpWithRouter(
      tester,
      initial: ExportScreen(project: videoProject()),
      overrides: [
        stickerExporterProvider.overrideWith(
          (ref) async =>
              StickerExporter(runner: runner, store: store, isIOS: false),
        ),
      ],
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(find.text('home'), findsOneWidget);
    expect(await tester.runAsync(store.list), isEmpty);
  });
}
