import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Traduce cualquier error a un mensaje en lenguaje humano.
String failureMessage(AppLocalizations l10n, Object error) => switch (error) {
  PermissionDeniedFailure() => l10n.errorPermissionDenied,
  FileTooLongFailure() => l10n.errorFileTooLong,
  UnsupportedCodecFailure() => l10n.errorUnsupportedCodec,
  WhatsAppMissingFailure() => l10n.errorWhatsAppMissing,
  EncodingFailure() => l10n.errorEncoding,
  StickerPackFailure(:final problem) => switch (problem) {
    StickerPackProblem.notEnoughStickers => l10n.errorPackNotEnough,
    StickerPackProblem.alreadyAdded => l10n.errorPackAlreadyAdded,
    StickerPackProblem.cancelled => l10n.errorPackCancelled,
    StickerPackProblem.invalidSticker => l10n.errorPackInvalid,
    StickerPackProblem.other => l10n.errorPack,
  },
  _ => l10n.errorUnknown,
};

/// `mm:ss.d`
String formatTime(Duration d) {
  final minutes = d.inMinutes.toString().padLeft(2, '0');
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  final tenths = (d.inMilliseconds % 1000) ~/ 100;
  return '$minutes:$seconds.$tenths';
}
