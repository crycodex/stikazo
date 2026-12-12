/// Errores de dominio que la UI traduce a mensajes en lenguaje humano.
sealed class AppFailure implements Exception {
  const new();
}

final class PermissionDeniedFailure extends AppFailure {
  const new(this.permission);
  final String permission;
}

final class FileTooLongFailure extends AppFailure {
  const new(this.duration, this.max);
  final Duration duration;
  final Duration max;
}

final class UnsupportedCodecFailure extends AppFailure {
  const new(this.detail);
  final String detail;
}

final class WhatsAppMissingFailure extends AppFailure {
  const new();
}

/// FFmpeg falló al codificar (por ejemplo, codificador no soportado).
final class EncodingFailure extends AppFailure {
  const new(this.logs);
  final String? logs;
}

/// El usuario canceló la operación.
final class CancelledFailure extends AppFailure {
  const new();
}

/// Motivo por el que no se pudo enviar el pack.
enum StickerPackProblem {
  /// Menos de 3 stickers válidos.
  notEnoughStickers,

  /// WhatsApp ya tiene un pack idéntico.
  alreadyAdded,

  /// El usuario cerró el aviso de WhatsApp.
  cancelled,

  /// Un archivo no cumple tamaño, dimensiones o animación.
  invalidSticker,

  /// Cualquier otro error del plugin o de WhatsApp.
  other,
}

/// WhatsApp no aceptó el pack.
final class StickerPackFailure extends AppFailure {
  const new(this.problem, [this.detail]);
  final StickerPackProblem problem;

  /// Mensaje técnico del plugin (para logs, no para el usuario).
  final String? detail;
}

final class UnknownFailure extends AppFailure {
  const new(this.cause);
  final Object cause;
}
