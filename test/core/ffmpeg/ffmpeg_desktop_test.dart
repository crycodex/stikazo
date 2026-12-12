@Tags(['ffmpeg'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_args.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/crop_region.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/domain/trim_window.dart';

import '../../helpers/projects.dart';

/// Ejecuta los comandos reales con el `ffmpeg` del sistema (macOS con
/// VideoToolbox). Valida que los grafos de filtros son correctos y que la
/// salida cumple la especificación. Se salta si no hay ffmpeg.
void main() {
  final hasFfmpeg =
      Platform.isMacOS &&
      Process.runSync('which', ['ffmpeg']).exitCode == 0 &&
      Process.runSync('which', ['ffprobe']).exitCode == 0;

  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('stikazo_ff'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<Map<String, dynamic>> render(StickerProject project) async {
    final out = '${tmp.path}/out.mp4';
    final args = FfmpegArgs.mp4(
      project,
      output: out,
      videoEncoder: 'h264_videotoolbox',
    );
    final run = await Process.run('ffmpeg', ['-loglevel', 'error', ...args]);
    expect(run.exitCode, 0, reason: '${run.stderr}');
    final probe = await Process.run('ffprobe', [
      '-v', 'error', //
      '-print_format', 'json',
      '-show_format', '-show_streams',
      out,
    ]);
    return jsonDecode(probe.stdout as String) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> streams(Map<String, dynamic> info) =>
      (info['streams'] as List).cast<Map<String, dynamic>>();

  double duration(Map<String, dynamic> info) =>
      double.parse((info['format'] as Map)['duration'] as String);

  test('video + audio original → 512×512 H.264 + AAC de 5 s', () async {
    final info = await render(
      videoProject(audio: const AudioSelection(type: AudioSourceType.original)),
    );
    final video = streams(info).firstWhere((s) => s['codec_type'] == 'video');
    final audio = streams(info).firstWhere((s) => s['codec_type'] == 'audio');
    expect(video['codec_name'], 'h264');
    expect(video['width'], 512);
    expect(video['height'], 512);
    expect(video['pix_fmt'], 'yuv420p');
    expect(audio['codec_name'], 'aac');
    expect(audio['sample_rate'], '44100');
    expect(audio['channels'], 2);
    expect(duration(info), closeTo(5, 0.15));
  }, skip: !hasFfmpeg);

  test('imagen + archivo con desfase → 5 s con audio', () async {
    final info = await render(
      imageProject(
        audio: const AudioSelection(
          type: AudioSourceType.file,
          path: '$fixtures/tone.m4a',
          start: Duration(seconds: 1),
          offset: Duration(milliseconds: -300),
        ),
      ),
    );
    expect(streams(info).map((s) => s['codec_type']), contains('audio'));
    expect(duration(info), closeTo(5, 0.15));
  }, skip: !hasFfmpeg);

  test('GIF de 2 s se repite hasta 5 s, sin audio', () async {
    final info = await render(gifProject());
    expect(streams(info).map((s) => s['codec_type']), ['video']);
    expect(duration(info), closeTo(5, 0.15));
  }, skip: !hasFfmpeg);

  Future<Map<String, dynamic>> probe(String path) async {
    final r = await Process.run('ffprobe', [
      '-v', 'error', //
      '-print_format', 'json',
      '-show_format', '-show_streams',
      path,
    ]);
    return jsonDecode(r.stdout as String) as Map<String, dynamic>;
  }

  /// PNG 512×512 transparente con un recuadro opaco (hace de texto).
  Future<String> overlayPng() async {
    final path = '${tmp.path}/overlay.png';
    const box = 'drawbox=x=56:y=400:w=400:h=80:color=red@1:t=fill';
    final r = await Process.run('ffmpeg', [
      '-loglevel', 'error', '-y', //
      '-f', 'lavfi',
      '-i', 'color=c=black@0.0:s=512x512,format=rgba,$box',
      '-frames:v', '1',
      path,
    ]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
    return path;
  }

  /// Valida el grafo de filtros aunque el ffmpeg local no tenga libwebp:
  /// cambia el códec por `rawvideo` y descarta la salida.
  Future<void> graphOk(List<String> args) async {
    final patched = [
      for (final a in args.sublist(0, args.length - 1))
        if (a == 'libwebp' || a == 'libwebp_anim') 'rawvideo' else a,
      '-f', 'null', '-', //
    ];
    final r = await Process.run('ffmpeg', ['-loglevel', 'error', ...patched]);
    expect(r.exitCode, 0, reason: '${r.stderr}');
  }

  test(
    'texto superpuesto: MP4 con audio, WebP animado, estático y bandeja',
    () async {
      final png = await overlayPng();
      final info = await render(
        videoProject(
          audio: const AudioSelection(type: AudioSourceType.original),
        ).withOverlay(png),
      );
      expect(
        streams(info).map((s) => s['codec_type']),
        containsAll(['video', 'audio']),
      );
      expect(duration(info), closeTo(5, 0.15));

      await graphOk(
        FfmpegArgs.animatedWebp(
          gifProject().withOverlay(png),
          output: '${tmp.path}/a.webp',
          params: const WebpParams(
            fps: 10,
            quality: 60,
            duration: Duration(seconds: 2),
          ),
        ),
      );

      await graphOk(
        FfmpegArgs.staticWebp(
          imageProject().withOverlay(png),
          output: '${tmp.path}/s.webp',
          quality: 80,
        ),
      );

      final trayArgs = FfmpegArgs.trayPng(
        imageProject().withOverlay(png),
        output: '${tmp.path}/t.png',
      );
      final run = await Process.run('ffmpeg', [
        '-loglevel',
        'error',
        ...trayArgs,
      ]);
      expect(run.exitCode, 0, reason: '${run.stderr}');
      final tray = streams(await probe('${tmp.path}/t.png')).single;
      expect(tray['width'], 96);
    },
    skip: !hasFfmpeg,
  );

  test('el MP4 no conserva la ubicación GPS de la fuente', () async {
    final src = '${tmp.path}/gps.mov';
    final make = await Process.run('ffmpeg', [
      '-loglevel', 'error', '-y', //
      '-f', 'lavfi', '-i', 'testsrc2=size=320x240:rate=30:duration=2',
      '-f', 'lavfi', '-i', 'sine=duration=2',
      '-metadata', 'location=-00.2075-078.4942+2794.079/',
      '-metadata', 'make=Apple',
      '-c:v', 'h264_videotoolbox', '-c:a', 'aac', '-shortest',
      '-movflags', 'use_metadata_tags',
      src,
    ]);
    expect(make.exitCode, 0, reason: '${make.stderr}');
    final srcTags =
        ((await probe(src))['format'] as Map)['tags'] as Map? ?? const {};
    expect(srcTags.keys.join(','), contains('location'));

    final info = await render(
      videoProject(
        path: src,
        width: 320,
        height: 240,
        duration: const Duration(seconds: 2),
        start: Duration.zero,
        length: const Duration(seconds: 2),
        audio: const AudioSelection(type: AudioSourceType.original),
      ),
    );
    final tags = (info['format'] as Map)['tags'] as Map? ?? const {};
    expect(tags.keys.join(','), isNot(contains('location')));
    expect(tags.keys.join(','), isNot(contains('make')));
  }, skip: !hasFfmpeg);

  test('bandeja desde una imagen de 16 bits: PNG rgb24 y ≤ 50 KB', () async {
    final src = '${tmp.path}/deep.png';
    final make = await Process.run('ffmpeg', [
      '-loglevel', 'error', '-y', //
      '-f', 'lavfi', '-i', 'testsrc2=size=1200x1200:rate=1',
      '-vf', 'noise=alls=60:allf=t',
      '-frames:v', '1', '-pix_fmt', 'rgb48be',
      src,
    ]);
    expect(make.exitCode, 0, reason: '${make.stderr}');
    final project = StickerProject(
      source: SourceMedia(
        path: src,
        kind: MediaKind.image,
        width: 1200,
        height: 1200,
      ),
      crop: CropRegion.centered(1200, 1200),
      trim: TrimWindow.fit(
        sourceDuration: null,
        desired: const Duration(seconds: 5),
      ),
    );
    final out = '${tmp.path}/tray.png';
    final run = await Process.run('ffmpeg', [
      '-loglevel',
      'error',
      ...FfmpegArgs.trayPng(project, output: out),
    ]);
    expect(run.exitCode, 0, reason: '${run.stderr}');
    final stream = ((await probe(out))['streams'] as List).first as Map;
    expect(stream['pix_fmt'], 'rgb24');
    expect(stream['width'], 96);
    expect(File(out).lengthSync(), lessThanOrEqualTo(50 * 1024));
  }, skip: !hasFfmpeg);

  Future<Map<String, dynamic>> renderSound(StickerProject project) async {
    final out = '${tmp.path}/sticker.opus';
    final run = await Process.run('ffmpeg', [
      '-loglevel',
      'error',
      ...FfmpegArgs.stickerSound(project, output: out)!,
    ]);
    expect(run.exitCode, 0, reason: '${run.stderr}');
    expect(File(out).lengthSync(), lessThanOrEqualTo(1000000));
    return await probe(out);
  }

  test('sonido del pack desde el audio original: Opus mono ≤ 10 s', () async {
    final info = await renderSound(
      videoProject(audio: const AudioSelection(type: AudioSourceType.original)),
    );
    final stream = (info['streams'] as List).single as Map;
    expect(stream['codec_name'], 'opus');
    expect(stream['channels'], 1);
    expect(stream['sample_rate'], '48000');
    expect((info['format'] as Map)['format_name'], 'ogg');
    expect(duration(info), lessThanOrEqualTo(10));
    expect(duration(info), closeTo(5, 0.15));
  }, skip: !hasFfmpeg);

  test('sonido del pack: archivo de 8 s con desfase de 300 ms', () async {
    final info = await renderSound(
      imageProject(
        audio: const AudioSelection(
          type: AudioSourceType.file,
          path: '$fixtures/tone.m4a',
          offset: Duration(milliseconds: 300),
        ),
      ).copyWithTrim(const Duration(seconds: 10)),
    );
    // 300 ms de silencio + 8 s de tono: más corto que el clip, sin relleno.
    expect(duration(info), closeTo(8.3, 0.15));
  }, skip: !hasFfmpeg);

  test('sonido del pack: un audio de 12 s se corta a 9,9 s', () async {
    final long = '${tmp.path}/long.m4a';
    final make = await Process.run('ffmpeg', [
      '-loglevel', 'error', '-y', //
      '-f', 'lavfi', '-i', 'sine=frequency=500:duration=12',
      '-c:a', 'aac', long,
    ]);
    expect(make.exitCode, 0, reason: '${make.stderr}');
    final info = await renderSound(
      imageProject(
        audio: AudioSelection(type: AudioSourceType.file, path: long),
      ).copyWithTrim(const Duration(seconds: 10)),
    );
    expect(duration(info), lessThanOrEqualTo(10));
    expect(duration(info), closeTo(9.9, 0.1));
  }, skip: !hasFfmpeg);

  test('video vertical de 12 s → ventana de 10 s', () async {
    final info = await render(
      videoProject(
        path: '$fixtures/portrait_long_silent.mp4',
        width: 360,
        height: 640,
        duration: const Duration(seconds: 12),
        hasAudio: false,
        length: const Duration(seconds: 10),
      ),
    );
    expect(duration(info), closeTo(10, 0.15));
  }, skip: !hasFfmpeg);
}
