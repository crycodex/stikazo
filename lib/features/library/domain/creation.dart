import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

/// Un sticker creado y guardado localmente.
@immutable
class Creation {
  const new({
    required this.id,
    required this.directory,
    required this.createdAt,
    required this.duration,
    required this.hasAudio,
    required this.animatedWebp,
    required this.hasWebp,
    this.hasSound = false,
  });

  factory fromJson(String directory, Map<String, Object?> json) => Creation(
    id: json['id']! as String,
    directory: directory,
    createdAt: DateTime.parse(json['createdAt']! as String),
    duration: Duration(milliseconds: json['durationMs']! as int),
    hasAudio: json['hasAudio']! as bool,
    animatedWebp: json['animatedWebp']! as bool,
    hasWebp: json['hasWebp']! as bool,
    hasSound: json['hasSound'] as bool? ?? false,
  );

  static const mp4Name = 'sticker.mp4';
  static const webpName = 'sticker.webp';
  static const trayName = 'tray.png';
  static const soundName = 'sticker.opus';
  static const metaName = 'meta.json';

  final String id;
  final String directory;
  final DateTime createdAt;
  final Duration duration;
  final bool hasAudio;

  /// Si el WebP es animado (pack animado) o estático (pack estático).
  final bool animatedWebp;

  /// `false` si el WebP no cupo en el límite de WhatsApp.
  final bool hasWebp;

  /// `true` si hay `sticker.opus` para el pack con sonido.
  final bool hasSound;

  String get mp4Path => p.join(directory, mp4Name);
  String get webpPath => p.join(directory, webpName);
  String get trayPath => p.join(directory, trayName);
  String get soundPath => p.join(directory, soundName);

  Map<String, Object?> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'durationMs': duration.inMilliseconds,
    'hasAudio': hasAudio,
    'animatedWebp': animatedWebp,
    'hasWebp': hasWebp,
    'hasSound': hasSound,
  };
}
