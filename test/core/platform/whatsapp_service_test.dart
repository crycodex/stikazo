import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/library/domain/creation.dart';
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

  group('packCandidates', () {
    test('excluye la bandeja de más de 50 KB (bug iPhone HDR)', () {
      final ok = make('a');
      final heavyTray = make('b', trayBytes: StickerPackSpec.trayMaxBytes + 1);
      expect(WhatsAppService.packCandidates([ok, heavyTray], animated: true), [
        ok,
      ]);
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
      expect(
        WhatsAppService.packCandidates([
          ok,
          big,
          staticBig,
          noWebp,
        ], animated: true),
        [ok],
      );
      expect(
        WhatsAppService.packCandidates([staticBig], animated: false),
        isEmpty,
      );
    });

    test('con sonido: entra si el .opus existe y pesa ≤ 1 MB', () {
      final ok = make('a', soundBytes: 40 * 1024);
      final missing = make('b', soundBytes: 0);
      final big = make('c', soundBytes: StickerSoundSpec.maxBytes + 1);
      expect(
        WhatsAppService.packCandidates([ok, missing, big], animated: true),
        [ok],
      );
    });

    test('máximo 30 stickers', () {
      final many = [for (var i = 0; i < 35; i++) make('s$i')];
      expect(
        WhatsAppService.packCandidates(many, animated: true),
        hasLength(StickerPackSpec.maxStickers),
      );
    });
  });

  group('packIdentifier', () {
    test('estable para el mismo contenido, en cualquier orden', () {
      final a = make('1');
      final b = make('2');
      final c = make('3');
      expect(
        WhatsAppService.packIdentifier([a, b, c], animated: true),
        WhatsAppService.packIdentifier([c, a, b], animated: true),
      );
    });

    test('cambia al agregar un sticker y separa animado/estático', () {
      final a = make('1');
      final b = make('2');
      final c = make('3');
      final d = make('4');
      final three = WhatsAppService.packIdentifier([a, b, c], animated: true);
      final four = WhatsAppService.packIdentifier([a, b, c, d], animated: true);
      expect(three, isNot(four));
      expect(three, startsWith('stikazo_anim_v2_'));
      expect(
        WhatsAppService.packIdentifier([a, b, c], animated: false),
        startsWith('stikazo_static_v2_'),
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
      () => const WhatsAppService().sendPack([
        make('a'),
        make('b', trayBytes: 60 * 1024),
        make('c'),
      ], animated: true),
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
