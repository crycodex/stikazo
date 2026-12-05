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

final class UnknownFailure extends AppFailure {
  const new(this.cause);
  final Object cause;
}
