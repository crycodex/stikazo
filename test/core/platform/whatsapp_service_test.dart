import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:whatsapp_stickers_injector/exceptions.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_wa'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Creation make(
    String id, {
    int webpBytes = 1000,
    int trayBytes = 1000,
    bool animated = true,
    bool hasWebp = true,
    int? soundBytes,
  }) {
    final dir = Directory('${tmp.path}/$id')..createSync();
    final c = Creation(
      id: id,
      directory: dir.path,
      createdAt: DateTime(2026),
      duration: const Duration(seconds: 5),
      hasAudio: true,
      animatedWebp: animated,
      hasWebp: hasWebp,
      hasSound: soundBytes != null,
    );
    if (soundBytes != null && soundBytes > 0) {
      File(c.soundPath).writeAsBytesSync(List.filled(soundBytes, 0));
    }
    File(c.webpPath).writeAsBytesSync(List.filled(webpBytes, 0));
    File(c.trayPath).writeAsBytesSync(List.filled(trayBytes, 0));
    return c;
  }

  StickerPack packOf(
    List<Creation> stickers, {
    bool animated = true,
    String id = 'p1',
    String name = 'Amigos',
  }) => StickerPack(
    id: id,
    name: name,
    animated: animated,
    createdAt: DateTime(2026),
    stickerIds: [for (final c in stickers) c.id],
  );

  /// Stickers de [all] que entrarían en un pack con todos ellos.
  List<Creation> candidates(List<Creation> all, {required bool animated}) =>
      WhatsAppService.packStickers(packOf(all, animated: animated), all);

  group('packStickers', () {
    test('excluye la bandeja de más de 50 KB (bug iPhone HDR)', () {
      final ok = make('a');
      final heavyTray = make('b', trayBytes: StickerPackSpec.trayMaxBytes + 1);
      expect(candidates([ok, heavyTray], animated: true), [ok]);
    });

    test('excluye WebP que superan su límite y los que no cupieron', () {
      final ok = make('a');
      final big = make('b', webpBytes: AnimatedWebpSpec.maxBytes + 1);
      final staticBig = make(
        'c',
        animated: false,
        webpBytes: StaticWebpSpec.maxBytes + 1,
      );
      final noWebp = make('d', hasWebp: false);
      expect(candidates([ok, big, staticBig, noWebp], animated: true), [ok]);
      expect(candidates([staticBig], animated: false), isEmpty);
    });

    test('con sonido: entra si el .opus existe y pesa ≤ 1 MB', () {
      final ok = make('a', soundBytes: 40 * 1024);
      final missing = make('b', soundBytes: 0);
      final big = make('c', soundBytes: StickerSoundSpec.maxBytes + 1);
      expect(candidates([ok, missing, big], animated: true), [ok]);
    });

    test('máximo 30 stickers', () {
      final many = [for (var i = 0; i < 35; i++) make('s$i')];
      expect(
        candidates(many, animated: true),
        hasLength(StickerPackSpec.maxStickers),
      );
    });
  });

  group('packStickers por pack', () {
    test('respeta el orden del pack y omite ids borrados', () {
      final a = make('a');
      final b = make('b');
      final pack = StickerPack(
        id: 'p',
        name: 'x',
        animated: true,
        createdAt: DateTime(2026),
        stickerIds: const ['b', 'gone', 'a'],
      );
      expect(WhatsAppService.packStickers(pack, [a, b]), [b, a]);
    });

    test('un pack estático ignora stickers animados', () {
      final anim = make('a');
      final still = make('b', animated: false);
      expect(
        WhatsAppService.packStickers(packOf([anim, still], animated: false), [
          anim,
          still,
        ]),
        [still],
      );
    });
  });

  group('packIdentifier', () {
    test('estable para el mismo contenido, en cualquier orden', () {
      final a = make('1');
      final b = make('2');
      final c = make('3');
      final pack = packOf([a, b, c]);
      expect(
        WhatsAppService.packIdentifier(pack, [a, b, c]),
        WhatsAppService.packIdentifier(pack, [c, a, b]),
      );
    });

    test('cambia al agregar un sticker, entre packs y por tipo', () {
      final a = make('1');
      final b = make('2');
      final c = make('3');
      final d = make('4');
      final pack = packOf([a, b, c, d]);
      final three = WhatsAppService.packIdentifier(pack, [a, b, c]);
      final four = WhatsAppService.packIdentifier(pack, [a, b, c, d]);
      expect(three, isNot(four));
      expect(three, startsWith('stikazo_v3_anim_'));
      expect(
        WhatsAppService.packIdentifier(packOf([a, b, c], id: 'p2'), [a, b, c]),
        isNot(three),
      );
      expect(
        WhatsAppService.packIdentifier(packOf([a, b, c], animated: false), [
          a,
          b,
          c,
        ]),
        startsWith('stikazo_v3_static_'),
      );
      expect(three.length, lessThanOrEqualTo(128));
    });
  });

  test('traduce las excepciones del plugin', () {
    expect(
      WhatsAppService.problemFor(WhatsappStickersAlreadyAddedException('x')),
      StickerPackProblem.alreadyAdded,
    );
    expect(
      WhatsAppService.problemFor(WhatsappStickersCancelledException('x')),
      StickerPackProblem.cancelled,
    );
    expect(
      WhatsAppService.problemFor(WhatsappStickersImageTooBigException('x')),
      StickerPackProblem.invalidSticker,
    );
    expect(
      WhatsAppService.problemFor(WhatsappStickersException('x')),
      StickerPackProblem.other,
    );
  });

  test('menos de 3 válidos: notEnoughStickers sin llamar a WhatsApp', () {
    expect(
      () {
        final all = [make('a'), make('b', trayBytes: 60 * 1024), make('c')];
        return const WhatsAppService().sendPack(packOf(all), all);
      },
      throwsA(
        isA<StickerPackFailure>().having(
          (f) => f.problem,
          'problem',
          StickerPackProblem.notEnoughStickers,
        ),
      ),
    );
  });
}
