import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_args.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';

import '../../helpers/projects.dart';

String? valueAfter(List<String> args, String flag, [int occurrence = 0]) {
  var seen = 0;
  for (var i = 0; i < args.length - 1; i++) {
    if (args[i] == flag) {
      if (seen == occurrence) return args[i + 1];
      seen++;
    }
  }
  return null;
}

void main() {
  group('helpers', () {
    test('seconds con 3 decimales', () {
      expect(FfmpegArgs.seconds(const Duration(milliseconds: 1500)), '1.500');
      expect(FfmpegArgs.seconds(Duration.zero), '0.000');
    });

    test('rgbHex ignora el alfa', () {
      expect(FfmpegArgs.rgbHex(0xFF25D366), '0x25D366');
      expect(FfmpegArgs.rgbHex(0xFF000000), '0x000000');
    });
  });

  group('mp4', () {
    test('video con audio original: recorte, 512, AAC y H.264', () {
      final project = videoProject(
        audio: const AudioSelection(type: AudioSourceType.original),
      );
      final args = FfmpegArgs.mp4(
        project,
        output: 'out.mp4',
        videoEncoder: 'h264_videotoolbox',
      );

      expect(valueAfter(args, '-ss'), '1.000');
      expect(valueAfter(args, '-t'), '5.000');
      expect(valueAfter(args, '-i'), project.source.path);
      // El audio original entra como segunda entrada con su propio -ss.
      expect(valueAfter(args, '-i', 1), project.source.path);
      final graph = valueAfter(args, '-filter_complex')!;
      expect(graph, contains('crop=360:360:140:0'));
      expect(graph, contains('scale=512:512'));
      expect(graph, contains('fps=30'));
      expect(graph, contains('[1:a]adelay=0:all=1'));
      expect(valueAfter(args, '-c:v'), 'h264_videotoolbox');
      expect(valueAfter(args, '-profile:v'), 'main');
      expect(valueAfter(args, '-c:a'), 'aac');
      expect(valueAfter(args, '-b:a'), '128k');
      expect(valueAfter(args, '-ar'), '44100');
      expect(args, contains('+faststart'));
      expect(args.last, 'out.mp4');
    });

    test('sin audio: -an y sin segunda entrada', () {
      final args = FfmpegArgs.mp4(
        videoProject(),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(args, contains('-an'));
      expect(args.where((a) => a == '-i'), hasLength(1));
      expect(args, isNot(contains('-profile:v')));
    });

    test('audio original pero el video no tiene pista: sin audio', () {
      final args = FfmpegArgs.mp4(
        videoProject(
          hasAudio: false,
          audio: const AudioSelection(type: AudioSourceType.original),
        ),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(args, contains('-an'));
    });

    test('archivo con desfase positivo desde 0: inserta silencio', () {
      final args = FfmpegArgs.mp4(
        imageProject(
          audio: const AudioSelection(
            type: AudioSourceType.file,
            path: 'a.m4a',
            offset: Duration(milliseconds: 250),
          ),
        ),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(valueAfter(args, '-i', 1), 'a.m4a');
      expect(valueAfter(args, '-ss'), '0.000');
      expect(valueAfter(args, '-filter_complex'), contains('adelay=250'));
    });

    test('imagen: entrada en bucle a 30 fps', () {
      final args = FfmpegArgs.mp4(
        imageProject(),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(valueAfter(args, '-loop'), '1');
      expect(valueAfter(args, '-framerate'), '30');
      expect(args, isNot(contains('-ss')));
    });

    test('GIF: se repite con stream_loop', () {
      final args = FfmpegArgs.mp4(
        gifProject(),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(valueAfter(args, '-stream_loop'), '-1');
      expect(valueAfter(args, '-t'), '5.000');
    });

    test('rellena el fondo con el color elegido', () {
      final args = FfmpegArgs.mp4(
        imageProject(),
        output: 'o.mp4',
        videoEncoder: 'h264_mediacodec',
      );
      expect(
        valueAfter(args, '-filter_complex'),
        contains('color=c=0xFFFFFF:s=512x512'),
      );
    });
  });

  group('webp', () {
    test('animado con parámetros de reducción', () {
      final args = FfmpegArgs.animatedWebp(
        gifProject(),
        output: 's.webp',
        params: const WebpParams(
          fps: 10,
          quality: 60,
          duration: Duration(seconds: 4),
        ),
      );
      expect(valueAfter(args, '-c:v'), 'libwebp_anim');
      expect(valueAfter(args, '-quality'), '60');
      expect(valueAfter(args, '-loop'), '0');
      expect(valueAfter(args, '-filter_complex'), contains('fps=10'));
      expect(valueAfter(args, '-filter_complex'), contains('scale=512:512'));
      expect(args, contains('-an'));
      expect(args.reversed.elementAt(1), '4.000');
    });

    test('estático: un frame con libwebp', () {
      final args = FfmpegArgs.staticWebp(
        imageProject(),
        output: 's.webp',
        quality: 70,
      );
      expect(valueAfter(args, '-c:v'), 'libwebp');
      expect(valueAfter(args, '-frames:v'), '1');
      expect(valueAfter(args, '-vf'), contains('crop=200:200:50:0'));
    });

    test('bandeja 96×96 en 8 bits desde el inicio de la ventana', () {
      final args = FfmpegArgs.trayPng(videoProject(), output: 't.png');
      expect(valueAfter(args, '-ss'), '1.000');
      expect(valueAfter(args, '-vf'), contains('scale=96:96'));
      expect(valueAfter(args, '-vf'), endsWith('format=rgb24'));
    });
  });

  group('sonido del sticker', () {
    test('sin audio no hay sonido', () {
      expect(FfmpegArgs.stickerSound(videoProject(), output: 's.opus'), isNull);
    });

    test('Opus mono 48 kHz 32 kbps, normalizado y sin metadatos', () {
      final args = FfmpegArgs.stickerSound(
        videoProject(
          audio: const AudioSelection(type: AudioSourceType.original),
        ),
        output: 's.opus',
      )!;
      expect(valueAfter(args, '-map'), '0:a:0');
      expect(valueAfter(args, '-c:a'), 'libopus');
      expect(valueAfter(args, '-ac'), '1');
      expect(valueAfter(args, '-ar'), '48000');
      expect(valueAfter(args, '-b:a'), '32k');
      expect(valueAfter(args, '-af'), contains('loudnorm'));
      expect(valueAfter(args, '-map_metadata'), '-1');
      expect(args, contains('-vn'));
      expect(valueAfter(args, '-ss'), '1.000');
      expect(args.last, 's.opus');
    });

    test('un clip de 10 s se recorta a 9,9 s (límite de WhatsApp)', () {
      final args = FfmpegArgs.stickerSound(
        videoProject(
          duration: const Duration(seconds: 20),
          length: const Duration(seconds: 10),
          audio: const AudioSelection(type: AudioSourceType.original),
        ),
        output: 's.opus',
      )!;
      expect(valueAfter(args, '-t'), '9.900');
    });

    test('desfase positivo desde 0: silencio al inicio', () {
      final args = FfmpegArgs.stickerSound(
        imageProject(
          audio: const AudioSelection(
            type: AudioSourceType.file,
            path: 'a.m4a',
            offset: Duration(milliseconds: 250),
          ),
        ),
        output: 's.opus',
      )!;
      expect(valueAfter(args, '-i'), 'a.m4a');
      expect(valueAfter(args, '-af'), startsWith('adelay=250:all=1'));
    });
  });

  group('privacidad', () {
    test('ninguna salida copia metadatos de la fuente (GPS, modelo)', () {
      final outputs = [
        FfmpegArgs.mp4(
          videoProject(),
          output: 'o.mp4',
          videoEncoder: 'h264_videotoolbox',
        ),
        FfmpegArgs.animatedWebp(
          gifProject(),
          output: 's.webp',
          params: const WebpParams(
            fps: 10,
            quality: 60,
            duration: Duration(seconds: 4),
          ),
        ),
        FfmpegArgs.staticWebp(imageProject(), output: 's.webp', quality: 70),
        FfmpegArgs.trayPng(videoProject(), output: 't.png'),
      ];
      for (final args in outputs) {
        expect(valueAfter(args, '-map_metadata'), '-1', reason: '$args');
        expect(valueAfter(args, '-map_chapters'), '-1', reason: '$args');
      }
    });
  });
}
