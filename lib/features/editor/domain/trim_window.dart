import 'package:meta/meta.dart';

/// Ventana temporal del clip de salida.
@immutable
class TrimWindow {
  const new({required this.start, required this.length});

  /// Ajusta la ventana a la fuente.
  ///
  /// - Imagen ([sourceDuration] nulo): empieza en 0 y dura [desired].
  /// - GIF ([loops]): se repite, así que dura [desired]; el inicio queda
  ///   dentro del GIF.
  /// - Video: si es más corto que [desired], la ventana es el video entero.
  factory fit({
    required Duration? sourceDuration,
    required Duration desired,
    Duration start = Duration.zero,
    bool loops = false,
  }) {
    if (sourceDuration == null || sourceDuration <= Duration.zero) {
      return TrimWindow(start: Duration.zero, length: desired);
    }
    if (loops) {
      final maxStart = sourceDuration - const Duration(milliseconds: 1);
      return TrimWindow(start: _clamp(start, maxStart), length: desired);
    }
    final length = desired <= sourceDuration ? desired : sourceDuration;
    return TrimWindow(
      start: _clamp(start, sourceDuration - length),
      length: length,
    );
  }

  final Duration start;
  final Duration length;

  Duration get end => start + length;

  static Duration _clamp(Duration value, Duration max) {
    if (value < Duration.zero) return Duration.zero;
    if (value > max) return max < Duration.zero ? Duration.zero : max;
    return value;
  }

  @override
  bool operator ==(Object other) =>
      other is TrimWindow && other.start == start && other.length == length;

  @override
  int get hashCode => Object.hash(start, length);

  @override
  String toString() => 'TrimWindow(start: $start, length: $length)';
}
