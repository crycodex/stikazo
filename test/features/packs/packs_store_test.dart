import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/data/packs_store.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';

Creation creation(
  String id, {
  bool animated = true,
  bool hasWebp = true,
  int day = 1,
}) => Creation(
  id: id,
  directory: '/tmp/$id',
  createdAt: DateTime(2026, 1, day),
  duration: const Duration(seconds: 5),
  hasAudio: false,
  animatedWebp: animated,
  hasWebp: hasWebp,
);

StickerPack pack(
  String id, {
  bool animated = true,
  List<String> ids = const [],
  int day = 1,
}) => StickerPack(
  id: id,
  name: id,
  animated: animated,
  createdAt: DateTime(2026, 1, day),
  stickerIds: ids,
);

void main() {
  final now = DateTime(2026, 12, 12);

  group('PacksStore archivo', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_packs'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('sin archivo devuelve null; guarda y vuelve a leer', () async {
      final store = PacksStore(File('${tmp.path}/packs.json'));
      expect(await store.load(), isNull);
      await store.save([
        pack('a', ids: ['1', '2']),
      ]);
      final loaded = await store.load();
      expect(loaded!.single.id, 'a');
      expect(loaded.single.stickerIds, ['1', '2']);
      expect(loaded.single.animated, isTrue);
    });

    test('archivo dañado: null (se vuelve a migrar)', () async {
      final file = File('${tmp.path}/packs.json')..writeAsStringSync('{oops');
      expect(await PacksStore(file).load(), isNull);
    });
  });

  test('migrate: un pack animado y otro estático, del más viejo al nuevo', () {
    // creationsProvider entrega la más reciente primero.
    final packs = PacksStore.migrate([
      creation('s1', animated: false, day: 4),
      creation('a2', day: 3),
      creation('nowebp', hasWebp: false, day: 2),
      creation('a1'),
    ], now: now);
    expect(packs, hasLength(2));
    expect(packs[0].animated, isTrue);
    expect(packs[0].name, PacksStore.defaultAnimatedName);
    expect(packs[0].stickerIds, ['a1', 'a2']);
    expect(packs[1].animated, isFalse);
    expect(packs[1].stickerIds, ['s1']);
  });

  test('migrate sin stickers: sin packs', () {
    expect(PacksStore.migrate(const [], now: now), isEmpty);
  });

  test('prune quita ids borrados y deja intactos los demás packs', () {
    final keep = pack('keep', ids: ['1']);
    final result = PacksStore.prune(
      [
        keep,
        pack('p', ids: ['1', '2', '3']),
      ],
      ['1', '3'],
    );
    expect(identical(result[0], keep), isTrue);
    expect(result[1].stickerIds, ['1', '3']);
  });

  test('addStickers no duplica y respeta el máximo de 30', () {
    final full = [for (var i = 0; i < 29; i++) '$i'];
    final result = PacksStore.addStickers(
      [pack('p', ids: full)],
      'p',
      ['0', 'x', 'y'],
    );
    expect(result.single.stickerIds, hasLength(StickerPackSpec.maxStickers));
    expect(result.single.stickerIds.last, 'x');
  });

  group('placeNew', () {
    test('va al pack más nuevo de su tipo con espacio', () {
      final result = PacksStore.placeNew(
        [
          pack('old', ids: ['1']),
          pack('new', ids: ['2'], day: 5),
          pack('static', animated: false, day: 9),
        ],
        creation('n'),
        now: now,
      );
      expect(result[1].stickerIds, ['2', 'n']);
      expect(result[0].stickerIds, ['1']);
    });

    test('sin pack compatible crea «Mis stickers» con nombre libre', () {
      final full = [for (var i = 0; i < 30; i++) '$i'];
      final result = PacksStore.placeNew(
        [
          StickerPack(
            id: 'f',
            name: PacksStore.defaultAnimatedName,
            animated: true,
            createdAt: DateTime(2026),
            stickerIds: full,
          ),
        ],
        creation('n'),
        now: now,
      );
      expect(result, hasLength(2));
      expect(result.last.name, '${PacksStore.defaultAnimatedName} 2');
      expect(result.last.stickerIds, ['n']);
    });

    test('un sticker sin WebP no entra en ningún pack', () {
      final packs = [pack('p')];
      expect(
        PacksStore.placeNew(packs, creation('n', hasWebp: false), now: now),
        same(packs),
      );
    });
  });
}
