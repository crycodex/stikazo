import 'package:meta/meta.dart';
import 'package:stikazo/core/config/export_specs.dart';

/// De dónde sale el audio del sticker.
enum AudioSourceType { original, file, mic, none }

/// Audio elegido por el usuario.
@immutable
class AudioSelection {
  const new({
    required this.type,
    this.path,
    this.start = Duration.zero,
    this.offset = Duration.zero,
  });

  static const AudioSelection none = AudioSelection(type: AudioSourceType.none);

  final AudioSourceType type;

  /// Archivo de audio (para [AudioSourceType.file] y [AudioSourceType.mic]).
  final String? path;

  /// Inicio del fragmento dentro del audio.
  final Duration start;

  /// Desfase respecto al video: positivo = el audio suena más tarde.
  final Duration offset;

  bool get hasAudio => type != AudioSourceType.none;

  AudioSelection copyWith({
    AudioSourceType? type,
    String? path,
    Duration? start,
    Duration? offset,
  }) => AudioSelection(
    type: type ?? this.type,
    path: path ?? this.path,
    start: start ?? this.start,
    offset: offset ?? this.offset,
  );
}

/// Cómo leer el audio para que quede sincronizado con el video.
@immutable
class AudioTiming {
  const new({required this.seek, required this.delay});

  /// El sample que suena en el instante `t` de la salida es el del audio en
  /// `audioStart + t - offset`. Si eso queda antes de 0, se lee desde 0 y se
  /// mete silencio al inicio.
  factory compute({required Duration audioStart, required Duration offset}) {
    const max = InputSpec.maxSyncOffset;
    final clamped = offset > max
        ? max
        : offset < -max
        ? -max
        : offset;
    final seek = audioStart - clamped;
    if (seek >= Duration.zero) {
      return AudioTiming(seek: seek, delay: Duration.zero);
    }
    return AudioTiming(seek: Duration.zero, delay: -seek);
  }

  /// Dónde empezar a leer el archivo de audio.
  final Duration seek;

  /// Silencio a insertar al inicio de la salida.
  final Duration delay;

  @override
  bool operator ==(Object other) =>
      other is AudioTiming && other.seek == seek && other.delay == delay;

  @override
  int get hashCode => Object.hash(seek, delay);

  @override
  String toString() => 'AudioTiming(seek: $seek, delay: $delay)';
}
