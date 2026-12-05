import 'package:meta/meta.dart';
import 'package:stikazo/core/config/export_specs.dart';

/// Parámetros de codificación de un WebP animado.
@immutable
class WebpParams {
  const new({required this.fps, required this.quality, required this.duration});

  final int fps;
  final int quality;
  final Duration duration;

  WebpParams copyWith({int? fps, int? quality, Duration? duration}) =>
      WebpParams(
        fps: fps ?? this.fps,
        quality: quality ?? this.quality,
        duration: duration ?? this.duration,
      );

  @override
  bool operator ==(Object other) =>
      other is WebpParams &&
      other.fps == fps &&
      other.quality == quality &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(fps, quality, duration);

  @override
  String toString() =>
      'WebpParams(fps: $fps, quality: $quality, duration: $duration)';
}

/// Resultado de la reducción.
@immutable
class WebpReduction {
  const new({
    required this.params,
    required this.bytes,
    required this.applied,
    required this.maxBytes,
  });

  final WebpParams params;
  final int bytes;

  /// Pasos aplicados, en orden (para informar al usuario).
  final List<WebpReductionStep> applied;
  final int maxBytes;

  bool get fits => bytes <= maxBytes;
}

/// Codifica y mide un WebP; devuelve su tamaño en bytes.
typedef WebpEncoder = Future<int> Function(WebpParams params);

/// Reduce un WebP animado hasta que quepa en el límite, bajando
/// fps → calidad → duración (orden configurable en [AnimatedWebpSpec]).
class WebpReducer {
  const new({
    this.maxBytes = AnimatedWebpSpec.maxBytes,
    this.order = AnimatedWebpSpec.reductionOrder,
    this.fpsLadder = AnimatedWebpSpec.fpsLadder,
    this.minQuality = AnimatedWebpSpec.minQuality,
    this.qualityStep = AnimatedWebpSpec.qualityStep,
    this.minDuration = AnimatedWebpSpec.minDuration,
    this.durationStep = AnimatedWebpSpec.durationStep,
  });

  final int maxBytes;
  final List<WebpReductionStep> order;
  final List<int> fpsLadder;
  final int minQuality;
  final int qualityStep;
  final Duration minDuration;
  final Duration durationStep;

  /// Parámetros iniciales para un clip de [length].
  WebpParams initialFor(Duration length) => WebpParams(
    fps: fpsLadder.first,
    quality: AnimatedWebpSpec.initialQuality,
    duration: length > AnimatedWebpSpec.maxDuration
        ? AnimatedWebpSpec.maxDuration
        : length,
  );

  /// Siguiente parámetro más chico para [step], o `null` si ya no se puede.
  WebpParams? reduce(WebpParams p, WebpReductionStep step) {
    switch (step) {
      case WebpReductionStep.fps:
        final lower = fpsLadder.where((f) => f < p.fps);
        if (lower.isEmpty) return null;
        return p.copyWith(fps: lower.reduce((a, b) => a > b ? a : b));
      case WebpReductionStep.quality:
        if (p.quality <= minQuality) return null;
        final q = p.quality - qualityStep;
        return p.copyWith(quality: q < minQuality ? minQuality : q);
      case WebpReductionStep.duration:
        if (p.duration <= minDuration) return null;
        final d = p.duration - durationStep;
        return p.copyWith(duration: d < minDuration ? minDuration : d);
    }
  }

  /// Codifica con [encode] hasta caber en [maxBytes] o agotar los pasos.
  Future<WebpReduction> run({
    required WebpParams initial,
    required WebpEncoder encode,
  }) async {
    var params = initial;
    var bytes = await encode(params);
    final applied = <WebpReductionStep>[];
    for (final step in order) {
      while (bytes > maxBytes) {
        final next = reduce(params, step);
        if (next == null) break;
        params = next;
        applied.add(step);
        bytes = await encode(params);
      }
    }
    return WebpReduction(
      params: params,
      bytes: bytes,
      applied: List.unmodifiable(applied),
      maxBytes: maxBytes,
    );
  }
}
