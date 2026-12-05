import 'dart:io';

import 'package:stikazo/core/ffmpeg/ffmpeg_runner.dart';

/// Runner falso: escribe el archivo de salida con el tamaño indicado.
class FakeRunner implements FfmpegRunner {
  new({this.webpBytes = 1000, this.failEncoders = const {}});

  final int webpBytes;
  final Set<String> failEncoders;
  bool cancelNext = false;
  final calls = <List<String>>[];

  @override
  Future<FfmpegRunResult> run(
    List<String> args, {
    Duration? expectedDuration,
    void Function(double fraction)? onProgress,
  }) async {
    calls.add(args);
    if (cancelNext) {
      return const FfmpegRunResult(success: false, cancelled: true);
    }
    final encoderIndex = args.indexOf('-c:v');
    final encoder = encoderIndex < 0 ? null : args[encoderIndex + 1];
    if (failEncoders.contains(encoder)) {
      return const FfmpegRunResult(success: false, logs: 'boom');
    }
    onProgress?.call(1);
    final out = File(args.last);
    final bytes = out.path.endsWith('.webp') ? webpBytes : 10;
    await out.writeAsBytes(List.filled(bytes, 0));
    return const FfmpegRunResult(success: true);
  }

  @override
  Future<void> cancel() async => cancelNext = true;
}
