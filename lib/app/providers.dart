import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_runner.dart';
import 'package:stikazo/core/ffmpeg/media_probe.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/library/data/creations_store.dart';
import 'package:stikazo/features/library/domain/creation.dart';

final ffmpegRunnerProvider = Provider<FfmpegRunner>((ref) => FfmpegKitRunner());

final mediaProbeProvider = Provider<MediaProbe>((ref) => const MediaProbe());

final whatsAppServiceProvider = Provider<WhatsAppService>(
  (ref) => const WhatsAppService(),
);

final creationsStoreProvider = FutureProvider<CreationsStore>((ref) async {
  final docs = await getApplicationDocumentsDirectory();
  return CreationsStore(Directory(p.join(docs.path, 'creations')));
});

final stickerExporterProvider = FutureProvider<StickerExporter>((ref) async {
  return StickerExporter(
    runner: ref.watch(ffmpegRunnerProvider),
    store: await ref.watch(creationsStoreProvider.future),
    isIOS: Platform.isIOS,
  );
});

/// Creaciones guardadas, la más reciente primero.
final creationsProvider = FutureProvider<List<Creation>>((ref) async {
  final store = await ref.watch(creationsStoreProvider.future);
  return await store.list();
});

final whatsAppInstalledProvider = FutureProvider<bool>(
  (ref) => ref.watch(whatsAppServiceProvider).isInstalled(),
);
