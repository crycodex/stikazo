import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';

/// Construye los argumentos de FFmpeg. Funciones puras: se prueban sin
/// dispositivo.
///
/// Se devuelven listas de argumentos (no un string) para que las rutas con
/// espacios no necesiten comillas.
abstract final class FfmpegArgs {
  static const _staticScale =
      'scale=${StaticWebpSpec.size}:${StaticWebpSpec.size}:flags=lanczos';

  /// Segundos con 3 decimales, como los espera FFmpeg.
  static String seconds(Duration d) =>
      (d.inMicroseconds / Duration.microsecondsPerSecond).toStringAsFixed(3);

  /// Sin metadatos de la fuente (GPS, modelo del teléfono, fechas).
  static const List<String> stripMetadata = [
    '-map_metadata', '-1', //
    '-map_chapters', '-1',
  ];

  /// Color `0xRRGGBB` a partir de ARGB.
  static String rgbHex(int argb) =>
      '0x${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// Entrada visual (índice 0) recortada a la ventana.
  static List<String> visualInput(StickerProject p, {required int fps}) {
    final length = seconds(p.trim.length);
    switch (p.source.kind) {
      case MediaKind.image:
        return [
          '-loop', '1', //
          '-framerate', '$fps',
          '-t', length,
          '-i', p.source.path,
        ];
      case MediaKind.gif:
        return [
          '-stream_loop', '-1', //
          '-ss', seconds(p.trim.start),
          '-t', length,
          '-i', p.source.path,
        ];
      case MediaKind.video:
        return [
          '-ss', seconds(p.trim.start), //
          '-t', length,
          '-i', p.source.path,
        ];
    }
  }

  /// Entrada del PNG superpuesto (índice 1), si hay.
  static List<String> overlayInput(StickerProject p) {
    final path = p.overlayPath;
    return path == null ? const [] : ['-i', path];
  }

  /// Superpone la entrada 1 (texto) sobre [input] y deja el resultado en
  /// [output]. Si no hay superposición, solo renombra la etiqueta.
  static String overlayStep(
    StickerProject p, {
    required String input,
    required String output,
    int? size,
  }) {
    if (p.overlayPath == null) return '[$input]null[$output]';
    final scaled = size == null ? '[1:v]' : '[ov]';
    final prep = size == null
        ? ''
        : '[1:v]scale=$size:$size:flags=lanczos[ov];';
    return '$prep[$input]${scaled}overlay=0:0:format=auto[$output]';
  }

  /// Cadena de filtros común: recorte 1:1, escala y fps.
  static String visualChain(
    StickerProject p, {
    required int size,
    required int fps,
  }) =>
      '[0:v]${p.crop.toFilter()},'
      'scale=$size:$size:flags=lanczos,setsar=1,fps=$fps';

  /// Opciones del codificador H.264.
  static List<String> videoEncoderOptions(String encoder) {
    const bitrate = '${Mp4Spec.videoBitrateKbps}k';
    switch (encoder) {
      case 'h264_videotoolbox':
        return [
          '-c:v', encoder, //
          '-b:v', bitrate,
          '-profile:v', Mp4Spec.h264Profiles.first,
          // Permite el codificador por software de Apple (simulador).
          '-allow_sw', '1',
        ];
      default:
        return ['-c:v', encoder, '-b:v', bitrate];
    }
  }

  /// MP4 cuadrado H.264 + AAC para el editor de sound stickers.
  static List<String> mp4(
    StickerProject p, {
    required String output,
    required String videoEncoder,
  }) {
    const size = Mp4Spec.size;
    const fps = Mp4Spec.maxFps;
    final length = seconds(p.trim.length);
    final audio = p.resolvedAudio;

    final args = <String>[
      '-hide_banner', '-y', //
      ...visualInput(p, fps: fps),
      ...overlayInput(p),
    ];
    final audioIndex = p.overlayPath == null ? 1 : 2;
    final background =
        'color=c=${rgbHex(p.backgroundArgb)}:s=${size}x$size:r=$fps:'
        'd=$length[bg]';
    final filters = <String>[
      '${visualChain(p, size: size, fps: fps)},format=rgba[base]',
      overlayStep(p, input: 'base', output: 'fg'),
      background,
      '[bg][fg]overlay=shortest=1:format=auto,format=yuv420p[v]',
    ];

    if (audio != null) {
      final timing = AudioTiming.compute(
        audioStart: audio.start,
        offset: p.audio.offset,
      );
      args.addAll([
        '-ss', seconds(timing.seek), //
        '-t', length,
        '-i', audio.path,
      ]);
      final delayMs = timing.delay.inMilliseconds;
      filters.add(
        '[$audioIndex:a]adelay=$delayMs:all=1,apad,atrim=0:$length,'
        'aresample=${Mp4Spec.audioSampleRate},'
        'aformat=sample_fmts=fltp:channel_layouts=stereo[a]',
      );
    }

    args.addAll(['-filter_complex', filters.join(';'), '-map', '[v]']);
    if (audio != null) {
      args.addAll([
        '-map', '[a]', //
        '-c:a', 'aac',
        '-b:a', '${Mp4Spec.audioBitrateKbps}k',
        '-ar', '${Mp4Spec.audioSampleRate}',
        '-ac', '2',
      ]);
    } else {
      args.add('-an');
    }
    args.addAll([
      ...stripMetadata,
      ...videoEncoderOptions(videoEncoder),
      '-r', '$fps', //
      '-movflags', '+faststart',
      '-t', length,
      output,
    ]);
    return args;
  }

  /// Sticker WebP animado (sin audio, con transparencia).
  static List<String> animatedWebp(
    StickerProject p, {
    required String output,
    required WebpParams params,
  }) {
    const size = AnimatedWebpSpec.size;
    return [
      '-hide_banner', '-y', //
      ...visualInput(p, fps: params.fps),
      ...overlayInput(p),
      '-filter_complex',
      [
        '${visualChain(p, size: size, fps: params.fps)},format=rgba[base]',
        overlayStep(p, input: 'base', output: 'ov1'),
        '[ov1]format=yuva420p[v]',
      ].join(';'),
      '-map', '[v]',
      '-an',
      ...stripMetadata,
      '-c:v', 'libwebp_anim',
      '-lossless', '0',
      '-quality', '${params.quality}',
      '-compression_level', '4',
      '-loop', '0',
      '-t', seconds(params.duration),
      output,
    ];
  }

  /// Sticker WebP estático (para fuentes de imagen).
  static List<String> staticWebp(
    StickerProject p, {
    required String output,
    required int quality,
  }) => [
    '-hide_banner', '-y', //
    '-i', p.source.path,
    if (p.overlayPath == null) ...[
      '-vf',
      '${p.crop.toFilter()},$_staticScale,format=yuva420p',
    ] else ...[
      ...overlayInput(p),
      '-filter_complex',
      [
        '[0:v]${p.crop.toFilter()},$_staticScale,format=rgba[base]',
        overlayStep(p, input: 'base', output: 'ov1'),
        '[ov1]format=yuva420p[v]',
      ].join(';'),
      '-map', '[v]',
    ],
    '-frames:v', '1',
    ...stripMetadata,
    '-c:v', 'libwebp',
    '-quality', '$quality',
    output,
  ];

  /// Sonido del sticker para el pack: Opus mono 48 kHz normalizado.
  ///
  /// Devuelve `null` si el proyecto no tiene audio.
  static List<String>? stickerSound(
    StickerProject p, {
    required String output,
  }) {
    final audio = p.resolvedAudio;
    if (audio == null) return null;
    final length = p.trim.length > StickerSoundSpec.maxDuration
        ? StickerSoundSpec.maxDuration
        : p.trim.length;
    final timing = AudioTiming.compute(
      audioStart: audio.start,
      offset: p.audio.offset,
    );
    final dur = seconds(length);
    return [
      '-hide_banner', '-y', //
      '-ss', seconds(timing.seek),
      '-t', dur,
      '-i', audio.path,
      '-map', '0:a:0',
      '-vn',
      '-af',
      [
        'adelay=${timing.delay.inMilliseconds}:all=1',
        'atrim=0:$dur',
        StickerSoundSpec.loudnorm,
        'aresample=${StickerSoundSpec.sampleRate}',
      ].join(','),
      '-ac', '1',
      '-ar', '${StickerSoundSpec.sampleRate}',
      '-c:a', 'libopus',
      '-b:a', '${StickerSoundSpec.bitrateKbps}k',
      ...stripMetadata,
      '-t', dur,
      output,
    ];
  }

  /// Ícono de bandeja PNG 96×96 desde el primer frame de la ventana.
  static List<String> trayPng(StickerProject p, {required String output}) {
    const size = StickerPackSpec.trayIconSize;
    return [
      '-hide_banner', '-y', //
      if (p.source.kind != MediaKind.image) ...['-ss', seconds(p.trim.start)],
      '-i', p.source.path,
      // rgb24: PNG de 8 bits aunque la fuente sea HDR de 10 bits (si no,
      // sale en 16 bits y supera los 50 KB que exige WhatsApp).
      if (p.overlayPath == null) ...[
        '-vf',
        '${p.crop.toFilter()},scale=$size:$size:flags=lanczos,format=rgb24',
      ] else ...[
        ...overlayInput(p),
        '-filter_complex',
        [
          '[0:v]${p.crop.toFilter()},scale=$size:$size:flags=lanczos,'
              'format=rgba[base]',
          overlayStep(p, input: 'base', output: 'ov1', size: size),
          '[ov1]format=rgb24[v]',
        ].join(';'),
        '-map', '[v]',
      ],
      '-frames:v', '1',
      ...stripMetadata,
      '-compression_level', '9',
      // Un solo archivo, no una secuencia image2 (evita el aviso de FFmpeg).
      '-update', '1',
      output,
    ];
  }
}
