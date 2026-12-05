import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/ffmpeg/webp_reducer.dart';

void main() {
  const reducer = WebpReducer(maxBytes: 100);
  final initial = reducer.initialFor(const Duration(seconds: 10));

  test('valores iniciales y tope de 10 s', () {
    expect(initial.fps, AnimatedWebpSpec.fpsLadder.first);
    expect(initial.quality, AnimatedWebpSpec.initialQuality);
    expect(
      reducer.initialFor(const Duration(seconds: 30)).duration,
      AnimatedWebpSpec.maxDuration,
    );
  });

  test('si cabe a la primera, no reduce nada', () async {
    var calls = 0;
    final r = await reducer.run(
      initial: initial,
      encode: (_) async {
        calls++;
        return 50;
      },
    );
    expect(calls, 1);
    expect(r.fits, isTrue);
    expect(r.applied, isEmpty);
    expect(r.params, initial);
  });

  test('baja primero los fps', () async {
    final r = await reducer.run(
      initial: initial,
      encode: (p) async => p.fps <= 10 ? 90 : 200,
    );
    expect(r.fits, isTrue);
    expect(r.applied, [WebpReductionStep.fps, WebpReductionStep.fps]);
    expect(r.params.fps, 10);
    expect(r.params.quality, initial.quality);
  });

  test('orden fps → calidad → duración', () async {
    final seen = <WebpReductionStep>[];
    final r = await reducer.run(
      initial: initial,
      encode: (p) async => p.duration <= const Duration(seconds: 8) ? 99 : 1000,
    );
    seen.addAll(r.applied);
    final firstQuality = seen.indexOf(WebpReductionStep.quality);
    final firstDuration = seen.indexOf(WebpReductionStep.duration);
    expect(seen.first, WebpReductionStep.fps);
    expect(firstQuality, greaterThan(seen.lastIndexOf(WebpReductionStep.fps)));
    expect(
      firstDuration,
      greaterThan(seen.lastIndexOf(WebpReductionStep.quality)),
    );
    expect(r.params.fps, AnimatedWebpSpec.fpsLadder.last);
    expect(r.params.quality, AnimatedWebpSpec.minQuality);
    expect(r.params.duration, const Duration(seconds: 8));
    expect(r.fits, isTrue);
  });

  test('si nunca cabe, agota los pasos y avisa', () async {
    final r = await reducer.run(initial: initial, encode: (_) async => 1000);
    expect(r.fits, isFalse);
    expect(r.params.fps, AnimatedWebpSpec.fpsLadder.last);
    expect(r.params.quality, AnimatedWebpSpec.minQuality);
    expect(r.params.duration, AnimatedWebpSpec.minDuration);
  });

  test('reduce devuelve null en el mínimo', () {
    const min = WebpParams(fps: 8, quality: 30, duration: Duration(seconds: 2));
    for (final step in WebpReductionStep.values) {
      expect(reducer.reduce(min, step), isNull);
    }
  });
}
