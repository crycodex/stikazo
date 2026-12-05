import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Recorte cuadrado en píxeles de la fuente (ya rotada).
///
/// Lado y origen siempre pares para no romper el submuestreo de croma 4:2:0.
@immutable
class CropRegion {
  const new({required this.x, required this.y, required this.size});

  /// Cuadrado centrado lo más grande posible.
  factory centered(int sourceWidth, int sourceHeight) {
    final size = _even(math.min(sourceWidth, sourceHeight));
    return CropRegion(
      x: _even((sourceWidth - size) ~/ 2),
      y: _even((sourceHeight - size) ~/ 2),
      size: size,
    );
  }

  /// Calcula el recorte a partir de un visor cuadrado de lado [viewport]
  /// donde la fuente se dibuja en modo *cover* y luego se le aplica un zoom
  /// [scale] y una traslación ([dx], [dy]) en píxeles del visor (como la
  /// matriz de un `InteractiveViewer`).
  factory fromViewport({
    required int sourceWidth,
    required int sourceHeight,
    required double viewport,
    required double scale,
    required double dx,
    required double dy,
  }) {
    final shortest = math.min(sourceWidth, sourceHeight);
    final pxPerSource = viewport / shortest * scale;
    final size = _even((viewport / pxPerSource).round().clamp(2, shortest));
    final x = _even((-dx / pxPerSource).round().clamp(0, sourceWidth - size));
    final y = _even((-dy / pxPerSource).round().clamp(0, sourceHeight - size));
    return CropRegion(x: x, y: y, size: size);
  }

  final int x;
  final int y;
  final int size;

  /// Filtro `crop` de FFmpeg.
  String toFilter() => 'crop=$size:$size:$x:$y';

  static int _even(int value) => value.isEven ? value : value - 1;

  @override
  bool operator ==(Object other) =>
      other is CropRegion && other.x == x && other.y == y && other.size == size;

  @override
  int get hashCode => Object.hash(x, y, size);

  @override
  String toString() => 'CropRegion(x: $x, y: $y, size: $size)';
}
