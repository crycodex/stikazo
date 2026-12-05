import 'package:ffmpeg_kit_flutter_new_full/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/stream_information.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';

/// Lee dimensiones, duración y pistas de un archivo con FFprobe.
class MediaProbe {
  const new();

  Future<SourceMedia> probe(String path) async {
    final session = await FFprobeKit.getMediaInformation(path);
    final info = session.getMediaInformation();
    if (info == null) throw UnsupportedCodecFailure(path);

    final streams = info.getStreams();
    final video = streams.where((s) => s.getType() == 'video').firstOrNull;
    if (video == null) throw UnsupportedCodecFailure(path);
    final hasAudio = streams.any((s) => s.getType() == 'audio');

    var width = video.getWidth() ?? 0;
    var height = video.getHeight() ?? 0;
    if (width <= 0 || height <= 0) throw UnsupportedCodecFailure(path);
    if (_rotation(video).abs() % 180 == 90) {
      (width, height) = (height, width);
    }

    final kind = SourceMedia.kindFromPath(path);
    final seconds = double.tryParse(info.getDuration() ?? '');
    final duration = kind == MediaKind.image || seconds == null
        ? null
        : Duration(microseconds: (seconds * 1e6).round());

    return SourceMedia(
      path: path,
      kind: kind,
      width: width,
      height: height,
      duration: duration,
      hasAudio: kind == MediaKind.video && hasAudio,
    );
  }

  /// Duración de un archivo de audio.
  Future<Duration> audioDuration(String path) async {
    final session = await FFprobeKit.getMediaInformation(path);
    final info = session.getMediaInformation();
    final seconds = double.tryParse(info?.getDuration() ?? '');
    final hasAudio =
        info?.getStreams().any((s) => s.getType() == 'audio') ?? false;
    if (seconds == null || !hasAudio) throw UnsupportedCodecFailure(path);
    return Duration(microseconds: (seconds * 1e6).round());
  }

  static int _rotation(StreamInformation stream) {
    final props = stream.getAllProperties();
    final sideData = props?['side_data_list'];
    if (sideData is List) {
      for (final entry in sideData) {
        if (entry is Map && entry['rotation'] != null) {
          return int.tryParse('${entry['rotation']}') ?? 0;
        }
      }
    }
    final tag = stream.getTags()?['rotate'];
    return tag == null ? 0 : int.tryParse('$tag') ?? 0;
  }
}
