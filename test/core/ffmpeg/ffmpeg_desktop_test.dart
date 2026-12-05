@Tags(['ffmpeg'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_args.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';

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
