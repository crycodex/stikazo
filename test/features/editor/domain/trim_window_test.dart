import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/features/editor/domain/trim_window.dart';

void main() {
  const s = Duration(seconds: 1);

  test('imagen: empieza en 0 y dura lo pedido', () {
    expect(
      TrimWindow.fit(sourceDuration: null, desired: s * 10, start: s * 3),
      TrimWindow(start: Duration.zero, length: s * 10),
    );
  });

  test('video largo: respeta el inicio', () {
    expect(
      TrimWindow.fit(sourceDuration: s * 30, desired: s * 5, start: s * 4),
      TrimWindow(start: s * 4, length: s * 5),
    );
  });

  test('video largo: el inicio no deja la ventana fuera del video', () {
    expect(
      TrimWindow.fit(sourceDuration: s * 12, desired: s * 10, start: s * 8),
      TrimWindow(start: s * 2, length: s * 10),
    );
  });

  test('video más corto que lo pedido: usa el video entero', () {
    expect(
      TrimWindow.fit(sourceDuration: s * 3, desired: s * 5, start: s * 2),
      TrimWindow(start: Duration.zero, length: s * 3),
    );
  });

  test('inicio negativo se lleva a 0', () {
    expect(
      TrimWindow.fit(sourceDuration: s * 30, desired: s * 5, start: -s),
      TrimWindow(start: Duration.zero, length: s * 5),
    );
  });

  test('GIF que se repite: dura lo pedido aunque sea más corto', () {
    final w = TrimWindow.fit(
      sourceDuration: s * 2,
      desired: s * 5,
      start: s * 5,
      loops: true,
    );
    expect(w.length, s * 5);
    expect(w.start < s * 2, isTrue);
  });
}
