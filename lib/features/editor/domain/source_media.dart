/// Tipo de medio de entrada.
enum MediaKind { image, gif, video }

/// Medio de entrada ya analizado (dimensiones con la rotación aplicada).
class SourceMedia {
  const new({
    required this.path,
    required this.kind,
    required this.width,
    required this.height,
    this.duration,
    this.hasAudio = false,
  });

  final String path;
  final MediaKind kind;
  final int width;
  final int height;

  /// `null` para imágenes estáticas.
  final Duration? duration;
  final bool hasAudio;

  bool get isAnimated => kind != MediaKind.image;

  static const _imageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'heif',
    'bmp',
  };

  /// Deduce el tipo por la extensión del archivo.
  static MediaKind kindFromPath(String path) {
    final dot = path.lastIndexOf('.');
    final ext = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
    if (ext == 'gif') return MediaKind.gif;
    if (_imageExtensions.contains(ext)) return MediaKind.image;
    return MediaKind.video;
  }
}
