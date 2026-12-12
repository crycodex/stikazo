import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/features/library/domain/creation.dart';

void main() {
  test('meta.json viejo (sin hasSound) se lee como sin sonido', () {
    final c = Creation.fromJson('/tmp/x', const {
      'id': '1',
      'createdAt': '2026-12-05T10:00:00.000',
      'durationMs': 5000,
      'hasAudio': true,
      'animatedWebp': true,
      'hasWebp': true,
    });
    expect(c.hasSound, isFalse);
    // Los stickers anteriores siempre tenían MP4.
    expect(c.hasMp4, isTrue);
    expect(c.soundPath, '/tmp/x/sticker.opus');
  });

  test('ida y vuelta con hasSound', () {
    final c = Creation(
      id: '2',
      directory: '/tmp/y',
      createdAt: DateTime(2026, 12, 12),
      duration: const Duration(seconds: 5),
      hasAudio: true,
      animatedWebp: true,
      hasWebp: true,
      hasSound: true,
      hasMp4: false,
    );
    final back = Creation.fromJson('/tmp/y', c.toJson());
    expect(back.hasSound, isTrue);
    expect(back.hasMp4, isFalse);
  });
}
