import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:whatsapp_stickers_injector/exceptions.dart';
import 'package:whatsapp_stickers_injector/whatsapp_stickers.dart';

/// Detección de WhatsApp y envío de packs (WebP + sonido por sticker).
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

  /// Stickers de [pack] que WhatsApp aceptaría, en el orden del pack.
  static List<Creation> packStickers(
    StickerPack pack,
    List<Creation> creations,
  ) {
    final byId = {for (final c in creations) c.id: c};
    return [
      for (final id in pack.stickerIds)
        if (byId[id] case final c?
            when c.animatedWebp == pack.animated && isPackCompliant(c))
          c,
    ].take(StickerPackSpec.maxStickers).toList();
  }

  /// Identificador que cambia cuando cambia el contenido del pack.
  ///
  /// WhatsApp en iOS rechaza volver a agregar un identificador que ya tiene
  /// ("already added"); así, un pack con stickers nuevos es un pack nuevo y
  /// reenviar el mismo contenido da un aviso claro. Incluye el id del pack
  /// para que dos packs con los mismos stickers no choquen.
  static String packIdentifier(
    StickerPack pack,
    List<Creation> stickers,
  ) {
    final ids = stickers.map((c) => c.id).toList()..sort();
    var hash = 0x811C9DC5; // FNV-1a de 32 bits: estable entre ejecuciones.
    for (final unit in '${pack.id}|${pack.name}|${ids.join(',')}'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    // "v3": packs con nombre; no chocan con los packs automáticos anteriores.
    final kind = pack.animated ? 'anim' : 'static';
    return 'stikazo_v3_${kind}_${hash.toRadixString(16).padLeft(8, '0')}';
  }

  /// Envía [pack] a WhatsApp.
  Future<void> sendPack(StickerPack pack, List<Creation> creations) async {
    final stickers = packStickers(pack, creations);
    if (stickers.length < StickerPackSpec.minStickers) {
      throw StickerPackFailure(
        StickerPackProblem.notEnoughStickers,
        '${stickers.length}',
      );
    }
    if (!await isInstalled()) throw const WhatsAppMissingFailure();

    final name = pack.name.trim().isEmpty ? 'Stikazo' : pack.name.trim();
    final wa = WhatsappStickers(
      identifier: packIdentifier(pack, stickers),
      name: name.length > StickerPack.maxNameLength
          ? name.substring(0, StickerPack.maxNameLength)
          : name,
      publisher: 'Stikazo',
      trayImageFileName: WhatsappStickerImage.fromFile(stickers.first.trayPath),
      animatedStickerPack: pack.animated,
    );
    for (final sticker in stickers) {
      wa.addSticker(
        WhatsappStickerImage.fromFile(sticker.webpPath),
        sticker.hasSound ? const ['🔊'] : const ['😀'],
        sound: sticker.hasSound
            ? WhatsappStickerImage.fromFile(sticker.soundPath)
            : null,
      );
    }
    try {
      await wa.sendToWhatsApp();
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
