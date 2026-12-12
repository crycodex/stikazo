import 'dart:io';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_args.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_runner.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/library/data/creations_store.dart';
import 'package:stikazo/features/library/domain/creation.dart';

/// Etapas de la exportación (para la barra de progreso).
enum ExportStage { video, sticker, tray, sound }

/// Resultado de exportar.
@immutable
class ExportResult {
  const new({
    required this.creation,
    required this.usedSoftwareEncoder,
    this.webpReduction,
  });

  final Creation creation;
  final bool usedSoftwareEncoder;

  /// Solo para WebP animado.
  final WebpReduction? webpReduction;
}

typedef ExportProgress = void Function(ExportStage stage, double fraction);

/// Exporta un proyecto a MP4 (principal), WebP (plan B) y PNG de bandeja.
class StickerExporter {
  const new({
    required this._runner,
    required this._store,
    required this.isIOS,
    this.reducer = const WebpReducer(),
  });

  final FfmpegRunner _runner;
  final CreationsStore _store;
  final bool isIOS;
  final WebpReducer reducer;

  String get hardwareEncoder =>
      isIOS ? Mp4Spec.iosEncoder : Mp4Spec.androidEncoder;

  Future<ExportResult> export(
    StickerProject project, {
    ExportProgress? onProgress,
    DateTime? now,
  }) async {
    final createdAt = now ?? DateTime.now();
    final id = createdAt.microsecondsSinceEpoch.toString();
    final dir = await _store.createDirectory(id);
    try {
      return await _export(project, dir.path, id, createdAt, onProgress);
    } on Object {
      await _store.delete(
        Creation(
          id: id,
          directory: dir.path,
          createdAt: createdAt,
          duration: Duration.zero,
          hasAudio: false,
          animatedWebp: false,
          hasWebp: false,
        ),
      );
      rethrow;
    }
  }

  Future<ExportResult> _export(
    StickerProject project,
    String dir,
    String id,
    DateTime createdAt,
    ExportProgress? onProgress,
  ) async {
    final length = project.trim.length;

    // 1. MP4 (hardware, con fallback por software).
    final mp4 = p.join(dir, Creation.mp4Name);
    var usedSoftware = false;
    var result = await _runner.run(
      FfmpegArgs.mp4(project, output: mp4, videoEncoder: hardwareEncoder),
      expectedDuration: length,
      onProgress: (f) => onProgress?.call(ExportStage.video, f),
    );
    _throwIfCancelled(result);
    if (!result.success) {
      usedSoftware = true;
      result = await _runner.run(
        FfmpegArgs.mp4(
          project,
          output: mp4,
          videoEncoder: Mp4Spec.softwareFallbackEncoder,
        ),
        expectedDuration: length,
        onProgress: (f) => onProgress?.call(ExportStage.video, f),
      );
      _throwIfCancelled(result);
      if (!result.success) throw EncodingFailure(result.logs);
    }

    // 2. WebP (animado o estático).
    final webp = p.join(dir, Creation.webpName);
    final animated = project.source.isAnimated;
    WebpReduction? reduction;
    var hasWebp = false;
    if (animated) {
      reduction = await reducer.run(
        initial: reducer.initialFor(length),
        encode: (params) async {
          final r = await _runner.run(
            FfmpegArgs.animatedWebp(project, output: webp, params: params),
            expectedDuration: params.duration,
            onProgress: (f) => onProgress?.call(ExportStage.sticker, f),
          );
          _throwIfCancelled(r);
          if (!r.success) throw EncodingFailure(r.logs);
          return await File(webp).length();
        },
      );
      hasWebp = reduction.fits;
    } else {
      for (final quality in StaticWebpSpec.qualityLadder) {
        final r = await _runner.run(
          FfmpegArgs.staticWebp(project, output: webp, quality: quality),
        );
        _throwIfCancelled(r);
        if (!r.success) throw EncodingFailure(r.logs);
        if (await File(webp).length() <= StaticWebpSpec.maxBytes) {
          hasWebp = true;
          break;
        }
      }
    }
    if (!hasWebp && File(webp).existsSync()) await File(webp).delete();
    onProgress?.call(ExportStage.sticker, 1);

    // 3. Ícono de bandeja.
    final tray = p.join(dir, Creation.trayName);
    final trayResult = await _runner.run(
      FfmpegArgs.trayPng(project, output: tray),
    );
    _throwIfCancelled(trayResult);
    if (!trayResult.success) throw EncodingFailure(trayResult.logs);
    onProgress?.call(ExportStage.tray, 1);

    // 4. Sonido del sticker para el pack (Opus), si hay audio.
    var hasSound = false;
    final sound = p.join(dir, Creation.soundName);
    final soundArgs = FfmpegArgs.stickerSound(project, output: sound);
    if (soundArgs != null) {
      final r = await _runner.run(
        soundArgs,
        expectedDuration: project.trim.length,
        onProgress: (f) => onProgress?.call(ExportStage.sound, f),
      );
      _throwIfCancelled(r);
      if (!r.success) throw EncodingFailure(r.logs);
      final file = File(sound);
      hasSound =
          file.existsSync() && file.lengthSync() <= StickerSoundSpec.maxBytes;
    }

    final creation = Creation(
      id: id,
      directory: dir,
      createdAt: createdAt,
      duration: length,
      hasAudio: project.resolvedAudio != null,
      animatedWebp: animated,
      hasWebp: hasWebp,
      hasSound: hasSound,
    );
    await _store.save(creation);
    return ExportResult(
      creation: creation,
      usedSoftwareEncoder: usedSoftware,
      webpReduction: reduction,
    );
  }

  Future<void> cancel() => _runner.cancel();

  static void _throwIfCancelled(FfmpegRunResult result) {
    if (result.cancelled) throw const CancelledFailure();
  }
}
