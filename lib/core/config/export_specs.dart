/// Especificaciones de exportación: el ÚNICO lugar para ajustarlas.
///
/// Los límites del editor de sound stickers de WhatsApp no están
/// documentados públicamente; estos valores son el punto de partida y se
/// validan con dispositivos reales en Fase 1.
library;

/// Orden en que se reduce un WebP animado que supera su límite de tamaño.
enum WebpReductionStep { fps, quality, duration }

/// Clip MP4 de entrada para el editor de sound stickers de WhatsApp.
abstract final class Mp4Spec {
  static const int size = 512;
  static const int maxFps = 30;

  /// Perfiles H.264 aceptados, en orden de preferencia.
  static const List<String> h264Profiles = ['main', 'baseline'];
  static const String androidEncoder = 'h264_mediacodec';
  static const String iosEncoder = 'h264_videotoolbox';

  /// Fallback de software si el codificador por hardware falla.
  /// Ver riesgos de patentes en docs/ADR-001-ffmpeg.md.
  static const String softwareFallbackEncoder = 'libopenh264';

  static const int videoBitrateKbps = 1500;
  static const int audioBitrateKbps = 128;
  static const int audioSampleRate = 44100;
  static const List<Duration> durations = [
    Duration(seconds: 5),
    Duration(seconds: 10),
  ];

  /// Color de relleno para fuentes con transparencia (ARGB).
  static const int defaultBackgroundArgb = 0xFFFFFFFF;
}

/// Sticker WebP animado (plan B, sin sonido) vía la API de terceros.
abstract final class AnimatedWebpSpec {
  static const int size = 512;
  static const int maxBytes = 500 * 1024;
  static const Duration maxDuration = Duration(seconds: 10);

  /// WhatsApp exige al menos 8 ms por frame (máx. 125 fps).
  static const Duration minFrameDuration = Duration(milliseconds: 8);

  /// Escalones de fps al reducir (el primero es el inicial).
  static const List<int> fpsLadder = [15, 12, 10, 8];
  static const int initialQuality = 75;
  static const int minQuality = 30;
  static const int qualityStep = 10;
  static const Duration durationStep = Duration(seconds: 1);
  static const Duration minDuration = Duration(seconds: 2);

  static const List<WebpReductionStep> reductionOrder = [
    WebpReductionStep.fps,
    WebpReductionStep.quality,
    WebpReductionStep.duration,
  ];
}

/// Sticker WebP estático.
abstract final class StaticWebpSpec {
  static const int size = 512;
  static const int maxBytes = 100 * 1024;
  static const List<int> qualityLadder = [80, 70, 60, 50, 40, 30];
}

/// Pack de stickers de WhatsApp.
abstract final class StickerPackSpec {
  static const int trayIconSize = 96;

  /// Límite del plugin/WhatsApp para el PNG de bandeja.
  static const int trayMaxBytes = 50 * 1024;
  static const int minStickers = 3;
  static const int maxStickers = 30;
}

/// Sonido de cada sticker del pack (API oficial, WhatsApp/stickers
/// 2026-12-10): Ogg Opus, mono, ≤ 10 s y ≤ 1 MB.
abstract final class StickerSoundSpec {
  static const String extension = 'opus';
  static const int sampleRate = 48000;
  static const int bitrateKbps = 32;
  static const int maxBytes = 1000000;

  /// Un poco menos de 10 s: margen para el pre-skip de Opus.
  static const Duration maxDuration = Duration(milliseconds: 9900);

  /// Normalización de volumen recomendada por WhatsApp.
  static const String loudnorm = 'loudnorm=I=-16:TP=-1.5:LRA=11';
}

/// Límites de entrada.
abstract final class InputSpec {
  static const Duration maxMicRecording = Duration(seconds: 30);
  static const Duration maxSyncOffset = Duration(seconds: 1);
  static const List<String> audioExtensions = [
    'mp3',
    'm4a',
    'wav',
    'aac',
    'ogg',
  ];
}
