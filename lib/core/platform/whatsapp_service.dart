import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:whatsapp_stickers_injector/exceptions.dart';
import 'package:whatsapp_stickers_injector/whatsapp_stickers.dart';

/// Detección de WhatsApp y envío del pack WebP (plan B, sin sonido).
class WhatsAppService {
  const new();

  static final Uri _scheme = Uri.parse('whatsapp://send');

  Future<bool> isInstalled() => canLaunchUrl(_scheme);

  /// Abre WhatsApp. Lanza [WhatsAppMissingFailure] si no está.
  Future<void> open() async {
    if (!await isInstalled()) throw const WhatsAppMissingFailure();
    await launchUrl(_scheme, mode: LaunchMode.externalApplication);
  }

  /// `true` si los archivos de [c] cumplen los límites de WhatsApp.
  static bool isPackCompliant(Creation c) {
    if (!c.hasWebp) return false;
    final webp = File(c.webpPath);
    final tray = File(c.trayPath);
    if (!webp.existsSync() || !tray.existsSync()) return false;
    final maxWebp = c.animatedWebp
        ? AnimatedWebpSpec.maxBytes
        : StaticWebpSpec.maxBytes;
    if (c.hasSound) {
      final sound = File(c.soundPath);
      if (!sound.existsSync() ||
          sound.lengthSync() > StickerSoundSpec.maxBytes) {
        return false;
      }
    }
    return webp.lengthSync() <= maxWebp &&
        tray.lengthSync() <= StickerPackSpec.trayMaxBytes;
  }

  /// Stickers que entran en el pack [animated] (máx. 30, los más nuevos).
  static List<Creation> packCandidates(
    List<Creation> creations, {
    required bool animated,
  }) => creations
      .where((c) => c.animatedWebp == animated && isPackCompliant(c))
      .take(StickerPackSpec.maxStickers)
      .toList();

  /// Identificador que cambia cuando cambia el contenido del pack.
  ///
  /// WhatsApp en iOS rechaza volver a agregar un identificador que ya tiene
  /// ("already added"); así, un pack con stickers nuevos es un pack nuevo y
  /// reenviar el mismo contenido da un aviso claro.
  static String packIdentifier(
    List<Creation> stickers, {
    required bool animated,
  }) {
    final ids = stickers.map((c) => c.id).toList()..sort();
    var hash = 0x811C9DC5; // FNV-1a de 32 bits: estable entre ejecuciones.
    for (final unit in ids.join(',').codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    // "v2": packs con sonido; no chocan con packs mudos ya agregados.
    final prefix = animated ? 'stikazo_anim_v2' : 'stikazo_static_v2';
    return '${prefix}_${hash.toRadixString(16).padLeft(8, '0')}';
  }

  /// Envía el pack (animado o estático) a WhatsApp.
  Future<void> sendPack(
    List<Creation> creations, {
    required bool animated,
  }) async {
    final stickers = packCandidates(creations, animated: animated);
    if (stickers.length < StickerPackSpec.minStickers) {
      throw StickerPackFailure(
        StickerPackProblem.notEnoughStickers,
        '${stickers.length}',
      );
    }
    if (!await isInstalled()) throw const WhatsAppMissingFailure();

    final pack = WhatsappStickers(
      identifier: packIdentifier(stickers, animated: animated),
      name: animated ? 'Stikazo' : 'Stikazo (estáticos)',
      publisher: 'Stikazo',
      trayImageFileName: WhatsappStickerImage.fromFile(stickers.first.trayPath),
      animatedStickerPack: animated,
    );
    for (final sticker in stickers) {
      pack.addSticker(
        WhatsappStickerImage.fromFile(sticker.webpPath),
        sticker.hasSound ? const ['🔊'] : const ['😀'],
        sound: sticker.hasSound
            ? WhatsappStickerImage.fromFile(sticker.soundPath)
            : null,
      );
    }
    try {
      await pack.sendToWhatsApp();
    } on WhatsappStickersException catch (e) {
      debugPrint(
        'Stikazo: WhatsApp rechazó el pack: ${e.runtimeType} '
        '${e.cause}',
      );
      throw StickerPackFailure(problemFor(e), '${e.runtimeType}: ${e.cause}');
    }
  }

  /// Traduce la excepción del plugin a un motivo.
  static StickerPackProblem problemFor(WhatsappStickersException e) =>
      switch (e) {
        WhatsappStickersAlreadyAddedException() =>
          StickerPackProblem.alreadyAdded,
        WhatsappStickersCancelledException() => StickerPackProblem.cancelled,
        WhatsappStickersNumOutsideAllowableRangeException() =>
          StickerPackProblem.notEnoughStickers,
        WhatsappStickersImageTooBigException() ||
        WhatsappStickersIncorrectImageSizeException() ||
        WhatsappStickersInvalidAnimationException() ||
        WhatsappStickersUnsupportedImageFormatException() ||
        WhatsappStickersStaticStickerInAnimatedPackException() ||
        WhatsappStickersAnimatedImagesNotSupportedException() ||
        WhatsappStickersFileNotFoundException() =>
          StickerPackProblem.invalidSticker,
        _ => StickerPackProblem.other,
      };
}
