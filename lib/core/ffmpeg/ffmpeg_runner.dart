import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/return_code.dart';
import 'package:meta/meta.dart';

/// Resultado de una ejecución de FFmpeg.
@immutable
class FfmpegRunResult {
  const new({required this.success, this.cancelled = false, this.logs});

  final bool success;
  final bool cancelled;

  /// Log completo, solo cuando falla (para diagnóstico).
  final String? logs;
}

/// Ejecuta FFmpeg fuera del hilo de UI con progreso y cancelación.
abstract interface class FfmpegRunner {
  Future<FfmpegRunResult> run(
    List<String> args, {
    Duration? expectedDuration,
    void Function(double fraction)? onProgress,
  });

  /// Cancela la ejecución en curso, si hay.
  Future<void> cancel();
}

/// Implementación con FFmpegKit (`executeWithArgumentsAsync`).
class FfmpegKitRunner implements FfmpegRunner {
  int? _activeSession;

  @override
  Future<FfmpegRunResult> run(
    List<String> args, {
    Duration? expectedDuration,
    void Function(double fraction)? onProgress,
  }) async {
    final completer = Completer<FfmpegRunResult>();
    final expectedMs = expectedDuration?.inMilliseconds ?? 0;
    final session = await FFmpegKit.executeWithArgumentsAsync(
      args,
      (session) async {
        final code = await session.getReturnCode();
        if (ReturnCode.isSuccess(code)) {
          completer.complete(const FfmpegRunResult(success: true));
        } else if (ReturnCode.isCancel(code)) {
          completer.complete(
            const FfmpegRunResult(success: false, cancelled: true),
          );
        } else {
          completer.complete(
            FfmpegRunResult(
              success: false,
              logs: await session.getAllLogsAsString(),
            ),
          );
        }
      },
      null,
      (stats) {
        if (expectedMs > 0 && onProgress != null) {
          onProgress((stats.getTime() / expectedMs).clamp(0.0, 1.0));
        }
      },
    );
    _activeSession = session.getSessionId();
    try {
      return await completer.future;
    } finally {
      _activeSession = null;
    }
  }

  @override
  Future<void> cancel() async {
    final id = _activeSession;
    if (id != null) await FFmpegKit.cancel(id);
  }
}
