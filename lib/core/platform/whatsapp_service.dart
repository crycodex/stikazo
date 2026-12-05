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

  /// Stickers que entran en el pack [animated] (máx. 30, los más nuevos).
  static List<Creation> packCandidates(
    List<Creation> creations, {
    required bool animated,
  }) => creations
      .where((c) => c.hasWebp && c.animatedWebp == animated)
      .take(StickerPackSpec.maxStickers)
      .toList();

  /// Envía el pack (animado o estático) a WhatsApp.
  Future<void> sendPack(
    List<Creation> creations, {
    required bool animated,
  }) async {
    final stickers = packCandidates(creations, animated: animated);
    if (stickers.length < StickerPackSpec.minStickers) {
      throw StickerPackFailure('min:${stickers.length}');
    }
    if (!await isInstalled()) throw const WhatsAppMissingFailure();

    final pack = WhatsappStickers(
      identifier: animated ? 'stikazo_animated' : 'stikazo_static',
      name: animated ? 'Stikazo' : 'Stikazo (estáticos)',
      publisher: 'Stikazo',
      trayImageFileName: WhatsappStickerImage.fromFile(stickers.first.trayPath),
      animatedStickerPack: animated,
    );
    for (final sticker in stickers) {
      pack.addSticker(WhatsappStickerImage.fromFile(sticker.webpPath), const [
        '😀',
        '🔊',
      ]);
    }
    try {
      await pack.sendToWhatsApp();
    } on WhatsappStickersException catch (e) {
      throw StickerPackFailure(e.cause ?? 'unknown');
    }
  }
}
