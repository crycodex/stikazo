import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/crop_region.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/domain/trim_window.dart';

const fixtures = 'test/fixtures';

StickerProject videoProject({
  String path = '$fixtures/landscape.mp4',
  int width = 640,
  int height = 360,
  Duration duration = const Duration(seconds: 6),
  bool hasAudio = true,
  Duration start = const Duration(seconds: 1),
  Duration length = const Duration(seconds: 5),
  AudioSelection audio = AudioSelection.none,
}) {
  final source = SourceMedia(
    path: path,
    kind: MediaKind.video,
    width: width,
    height: height,
    duration: duration,
    hasAudio: hasAudio,
  );
  return StickerProject(
    source: source,
    crop: CropRegion.centered(width, height),
    trim: TrimWindow.fit(
      sourceDuration: duration,
      desired: length,
      start: start,
    ),
    audio: audio,
  );
}

StickerProject imageProject({AudioSelection audio = AudioSelection.none}) {
  const source = SourceMedia(
    path: '$fixtures/image.png',
    kind: MediaKind.image,
    width: 300,
    height: 200,
  );
  return StickerProject(
    source: source,
    crop: CropRegion.centered(300, 200),
    trim: TrimWindow.fit(
      sourceDuration: null,
      desired: const Duration(seconds: 5),
    ),
    audio: audio,
  );
}

StickerProject gifProject() {
  const source = SourceMedia(
    path: '$fixtures/gif.gif',
    kind: MediaKind.gif,
    width: 240,
    height: 180,
    duration: Duration(seconds: 2),
  );
  return StickerProject(
    source: source,
    crop: CropRegion.centered(240, 180),
    trim: TrimWindow.fit(
      sourceDuration: source.duration,
      desired: const Duration(seconds: 5),
      loops: true,
    ),
  );
}

extension ProjectTestCopy on StickerProject {
  StickerProject copyWithTrim(Duration length) => StickerProject(
    source: source,
    crop: crop,
    trim: TrimWindow.fit(
      sourceDuration: source.duration,
      desired: length,
      start: trim.start,
      loops: source.kind == MediaKind.gif,
    ),
    audio: audio,
    backgroundArgb: backgroundArgb,
    overlayPath: overlayPath,
  );

  StickerProject withOverlay(String path) => StickerProject(
    source: source,
    crop: crop,
    trim: trim,
    audio: audio,
    backgroundArgb: backgroundArgb,
    overlayPath: path,
  );
}
