import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/features/editor/domain/crop_region.dart';

void main() {
  group('CropRegion.centered', () {
    test('horizontal: cuadrado del alto, centrado en X', () {
      expect(
        CropRegion.centered(1920, 1080),
        const CropRegion(x: 420, y: 0, size: 1080),
      );
    });

    test('vertical: cuadrado del ancho, centrado en Y', () {
      expect(
        CropRegion.centered(1080, 1920),
        const CropRegion(x: 0, y: 420, size: 1080),
      );
    });

    test('dimensiones impares se redondean a pares', () {
      final crop = CropRegion.centered(301, 201);
      expect(crop.size.isEven, isTrue);
      expect(crop.x.isEven, isTrue);
      expect(crop.y.isEven, isTrue);
      expect(crop.size, 200);
    });

    test('genera el filtro de FFmpeg', () {
      expect(
        const CropRegion(x: 10, y: 20, size: 100).toFilter(),
        'crop=100:100:10:20',
      );
    });
  });

  group('CropRegion.fromViewport', () {
    test('sin zoom ni movimiento = esquina superior izquierda', () {
      expect(
        CropRegion.fromViewport(
          sourceWidth: 1920,
          sourceHeight: 1080,
          viewport: 300,
          scale: 1,
          dx: 0,
          dy: 0,
        ),
        const CropRegion(x: 0, y: 0, size: 1080),
      );
    });

    test('arrastre horizontal se traduce a píxeles de la fuente', () {
      // 300 px de visor = 1080 px de fuente → 1 px visor = 3,6 px fuente.
      final crop = CropRegion.fromViewport(
        sourceWidth: 1920,
        sourceHeight: 1080,
        viewport: 300,
        scale: 1,
        dx: -100,
        dy: 0,
      );
      expect(crop.x, 360);
      expect(crop.size, 1080);
    });

    test('zoom 2x reduce el lado a la mitad', () {
      final crop = CropRegion.fromViewport(
        sourceWidth: 1920,
        sourceHeight: 1080,
        viewport: 300,
        scale: 2,
        dx: -300,
        dy: -150,
      );
      expect(crop.size, 540);
      expect(crop.x, 540);
      expect(crop.y, 270);
    });

    test('se limita a los bordes de la fuente', () {
      final crop = CropRegion.fromViewport(
        sourceWidth: 1920,
        sourceHeight: 1080,
        viewport: 300,
        scale: 1,
        dx: -10000,
        dy: 500,
      );
      expect(crop.x, 1920 - 1080);
      expect(crop.y, 0);
    });
  });
}
