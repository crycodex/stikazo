import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/features/packs/presentation/pack_detail_screen.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/memory_stores.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_pd'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Creation make(String id, {bool animated = true}) {
    final dir = Directory('${tmp.path}/$id')..createSync();
    final c = Creation(
      id: id,
      directory: dir.path,
      createdAt: DateTime(2026),
      duration: const Duration(seconds: 5),
      hasAudio: false,
      animatedWebp: animated,
      hasWebp: true,
    );
    File(c.webpPath).writeAsBytesSync(List.filled(1000, 0));
    File(c.trayPath).writeAsBytesSync(List.filled(1000, 0));
    return c;
  }

  testWidgets('agregar stickers compatibles deja el pack listo', (
    tester,
  ) async {
    final creations = [
      make('a'),
      make('b'),
      make('c'),
      make('s', animated: false),
    ];
    final packs = MemoryPacksStore([
      StickerPack(
        id: 'p',
        name: 'Amigos',
        animated: true,
        createdAt: DateTime(2026),
        stickerIds: const ['a'],
      ),
    ]);

    await pumpWithRouter(
      tester,
      initial: const PackDetailScreen(packId: 'p'),
      overrides: [
        creationsProvider.overrideWith((ref) async => creations),
        packsStoreProvider.overrideWith((ref) async => packs),
        whatsAppInstalledProvider.overrideWith((ref) async => true),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Amigos'), findsOneWidget);
    expect(find.textContaining('Te faltan 2'), findsOneWidget);
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('sendPack')))
          .enabled,
      isFalse,
    );

    await tester.tap(find.byKey(const Key('packAddStickers')));
    await tester.pumpAndSettle();
    // El estático no se ofrece en un pack animado; «a» ya está.
    expect(find.byKey(const Key('pick-s')), findsNothing);
    expect(find.byKey(const Key('pick-a')), findsNothing);
    await tester.tap(find.byKey(const Key('pick-b')));
    await tester.tap(find.byKey(const Key('pick-c')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pickConfirm')));
    await tester.pumpAndSettle();

    expect(packs.packs!.single.stickerIds, ['a', 'b', 'c']);
    expect(find.text('Listo para WhatsApp'), findsOneWidget);
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('sendPack')))
          .enabled,
      isTrue,
    );
  });
}
