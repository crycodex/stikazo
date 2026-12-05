import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';

void main() {
  const ms = Duration(milliseconds: 1);

  test('sin desfase: lee desde el inicio elegido', () {
    expect(
      AudioTiming.compute(audioStart: ms * 2000, offset: Duration.zero),
      AudioTiming(seek: ms * 2000, delay: Duration.zero),
    );
  });

  test('desfase positivo con margen: lee antes, sin silencio', () {
    expect(
      AudioTiming.compute(audioStart: ms * 2000, offset: ms * 500),
      AudioTiming(seek: ms * 1500, delay: Duration.zero),
    );
  });

  test('desfase positivo desde 0: inserta silencio', () {
    expect(
      AudioTiming.compute(audioStart: Duration.zero, offset: ms * 300),
      AudioTiming(seek: Duration.zero, delay: ms * 300),
    );
  });

  test('desfase negativo: lee más adelante', () {
    expect(
      AudioTiming.compute(audioStart: ms * 1000, offset: ms * -400),
      AudioTiming(seek: ms * 1400, delay: Duration.zero),
    );
  });

  test('el desfase se limita a ±1 s', () {
    expect(
      AudioTiming.compute(audioStart: Duration.zero, offset: ms * 5000),
      AudioTiming(seek: Duration.zero, delay: ms * 1000),
    );
    expect(
      AudioTiming.compute(audioStart: Duration.zero, offset: ms * -5000),
      AudioTiming(seek: ms * 1000, delay: Duration.zero),
    );
  });
}
