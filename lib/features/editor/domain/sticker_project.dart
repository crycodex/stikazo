import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/crop_region.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/trim_window.dart';

/// Proyecto de sticker: lo necesario para exportarlo.
class StickerProject {
  const new({
    required this.source,
    required this.crop,
    required this.trim,
    this.audio = AudioSelection.none,
    this.backgroundArgb = Mp4Spec.defaultBackgroundArgb,
    this.overlayPath,
  });

  final SourceMedia source;
  final CropRegion crop;
  final TrimWindow trim;
  final AudioSelection audio;
  final int backgroundArgb;

  /// PNG transparente del mismo tamaño que el sticker (texto) que se
  /// superpone encima, o `null` si no hay.
  final String? overlayPath;

  /// Ruta y punto de inicio reales del audio a mezclar, o `null` si no hay.
  ({String path, Duration start})? get resolvedAudio {
    switch (audio.type) {
      case AudioSourceType.none:
        return null;
      case AudioSourceType.original:
        if (!source.hasAudio) return null;
        return (path: source.path, start: trim.start);
      case AudioSourceType.file:
      case AudioSourceType.mic:
        final path = audio.path;
        if (path == null) return null;
        return (path: path, start: audio.start);
    }
  }
}
