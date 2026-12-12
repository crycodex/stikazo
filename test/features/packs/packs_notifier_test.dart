import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/library/domain/creation.dart';

import '../../helpers/memory_stores.dart';

Creation creation(String id, int day) => Creation(
  id: id,
  directory: '/tmp/$id',
  createdAt: DateTime(2026, 1, day),
  duration: const Duration(seconds: 5),
  hasAudio: false,
  animatedWebp: true,
  hasWebp: true,
);

void main() {
  test('el primer sticker tras actualizar no se salta la migración', () async {
    final old = [creation('b', 2), creation('a', 1)];
    final fresh = creation('c', 3);
    final store = MemoryPacksStore(); // sin packs.json: usuario de Fase 1
    final container = ProviderContainer(
      overrides: [
        packsStoreProvider.overrideWith((ref) async => store),
        creationsProvider.overrideWith((ref) async => old),
      ],
    );
    addTearDown(container.dispose);

    // Lo que hace ExportScreen sin que nadie haya abierto «Packs».
    await container.read(packsProvider.notifier).placeNew(fresh);

    expect(store.packs!.single.stickerIds, ['a', 'b', 'c']);
  });
}
