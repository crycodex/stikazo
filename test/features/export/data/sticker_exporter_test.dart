import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/library/data/creations_store.dart';

import '../../../helpers/fake_runner.dart';
import '../../../helpers/projects.dart';

void main() {
  late Directory tmp;
  late CreationsStore store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('stikazo_test');
    store = CreationsStore(tmp);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('exporta MP4, WebP animado y bandeja, y lo guarda', () async {
    final runner = FakeRunner();
    final exporter = StickerExporter(runner: runner, store: store, isIOS: true);
    final result = await exporter.export(gifProject());

    expect(File(result.creation.mp4Path).existsSync(), isTrue);
    expect(File(result.creation.webpPath).existsSync(), isTrue);
    expect(File(result.creation.trayPath).existsSync(), isTrue);
    expect(result.creation.animatedWebp, isTrue);
    expect(result.creation.hasWebp, isTrue);
    expect(runner.calls.first, contains(Mp4Spec.iosEncoder));
    expect(await store.list(), hasLength(1));
  });

  test('si falla el hardware: sigue sin MP4 y sin respaldo', () async {
    final runner = FakeRunner(failEncoders: {Mp4Spec.androidEncoder});
    final exporter = StickerExporter(
      runner: runner,
      store: store,
      isIOS: false,
    );
    final result = await exporter.export(videoProject());
    expect(result.creation.hasMp4, isFalse);
    expect(result.creation.hasWebp, isTrue);
    expect(File(result.creation.mp4Path).existsSync(), isFalse);
    // Un solo intento de MP4: ningún codificador por software.
    expect(runner.calls.where((c) => c.last.endsWith('.mp4')), hasLength(1));
    expect((await store.list()).single.hasMp4, isFalse);
  });

  test('sin MP4 ni WebP: EncodingFailure y limpia', () async {
    final runner = FakeRunner(
      failEncoders: {Mp4Spec.androidEncoder, 'libwebp_anim'},
    );
    final exporter = StickerExporter(
      runner: runner,
      store: store,
      isIOS: false,
    );
    await expectLater(
      exporter.export(videoProject()),
      throwsA(isA<EncodingFailure>()),
    );
    expect(tmp.listSync(), isEmpty);
  });

  test('cancelar: CancelledFailure y no deja carpeta', () async {
    final runner = FakeRunner()..cancelNext = true;
    final exporter = StickerExporter(runner: runner, store: store, isIOS: true);
    await expectLater(
      exporter.export(videoProject()),
      throwsA(isA<CancelledFailure>()),
    );
    expect(tmp.listSync(), isEmpty);
  });

  test(
    'WebP que nunca cabe: se guarda sin WebP y con pasos aplicados',
    () async {
      final exporter = StickerExporter(
        runner: FakeRunner(webpBytes: 10000),
        store: store,
        isIOS: true,
        reducer: const WebpReducer(maxBytes: 100),
      );
      final result = await exporter.export(videoProject());
      expect(result.creation.hasWebp, isFalse);
      expect(File(result.creation.webpPath).existsSync(), isFalse);
      expect(result.webpReduction!.applied, isNotEmpty);
    },
  );

  test('con audio: genera sticker.opus y marca hasSound', () async {
    final runner = FakeRunner();
    final exporter = StickerExporter(runner: runner, store: store, isIOS: true);
    final result = await exporter.export(
      videoProject(audio: const AudioSelection(type: AudioSourceType.original)),
    );
    expect(result.creation.hasSound, isTrue);
    expect(File(result.creation.soundPath).existsSync(), isTrue);
    expect(runner.calls.last, contains('libopus'));
    final saved = (await store.list()).single;
    expect(saved.hasSound, isTrue);
  });

  test('sin audio: no hay sonido', () async {
    final exporter = StickerExporter(
      runner: FakeRunner(),
      store: store,
      isIOS: true,
    );
    final result = await exporter.export(videoProject());
    expect(result.creation.hasSound, isFalse);
    expect(File(result.creation.soundPath).existsSync(), isFalse);
  });

  test('imagen: WebP estático', () async {
    final exporter = StickerExporter(
      runner: FakeRunner(),
      store: store,
      isIOS: true,
    );
    final result = await exporter.export(imageProject());
    expect(result.creation.animatedWebp, isFalse);
    expect(result.creation.hasWebp, isTrue);
    expect(result.webpReduction, isNull);
  });
}
