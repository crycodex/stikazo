import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:stikazo/core/ffmpeg/ffmpeg_runner.dart';
import 'package:stikazo/core/ffmpeg/media_probe.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/library/data/creations_store.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/data/packs_store.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/features/settings/data/developer_apps_repository.dart';
import 'package:stikazo/features/settings/data/settings_store.dart';
import 'package:stikazo/features/settings/domain/app_settings.dart';
import 'package:stikazo/features/settings/domain/developer_app.dart';

final ffmpegRunnerProvider = Provider<FfmpegRunner>((ref) => FfmpegKitRunner());

final mediaProbeProvider = Provider<MediaProbe>((ref) => const MediaProbe());

final whatsAppServiceProvider = Provider<WhatsAppService>(
  (ref) => const WhatsAppService(),
);

/// Carpeta de documentos de la app (creaciones, packs y ajustes).
final documentsDirProvider = FutureProvider<Directory>(
  (ref) => getApplicationDocumentsDirectory(),
);

final creationsStoreProvider = FutureProvider<CreationsStore>((ref) async {
  final docs = await ref.watch(documentsDirProvider.future);
  return CreationsStore(Directory(p.join(docs.path, 'creations')));
});

final packsStoreProvider = FutureProvider<PacksStore>((ref) async {
  final docs = await ref.watch(documentsDirProvider.future);
  return PacksStore(File(p.join(docs.path, 'packs.json')));
});

final settingsStoreProvider = FutureProvider<SettingsStore>((ref) async {
  final docs = await ref.watch(documentsDirProvider.future);
  return SettingsStore(File(p.join(docs.path, 'settings.json')));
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

/// Packs con nombre, sin stickers borrados.
final packsProvider = AsyncNotifierProvider<PacksNotifier, List<StickerPack>>(
  PacksNotifier.new,
);

class PacksNotifier extends AsyncNotifier<List<StickerPack>> {
  @override
  Future<List<StickerPack>> build() async {
    final store = await ref.watch(packsStoreProvider.future);
    final creations = await ref.watch(creationsProvider.future);
    var packs = await store.load();
    if (packs == null) {
      packs = PacksStore.migrate(creations, now: DateTime.now());
      await store.save(packs);
    }
    final pruned = PacksStore.prune(packs, creations.map((c) => c.id));
    final loaded = packs;
    if (pruned.indexed.any((e) => !identical(e.$2, loaded[e.$1]))) {
      await store.save(pruned);
    }
    return pruned;
  }

  Future<void> _mutate(
    List<StickerPack> Function(List<StickerPack> packs) change,
  ) async {
    // Espera a build(): si packs.json aún no existe, ahí se migran los
    // stickers anteriores. Sin esto, el primer sticker creado tras actualizar
    // crearía packs.json sin ellos y la migración no correría nunca.
    final current = await future;
    final store = await ref.read(packsStoreProvider.future);
    final next = change(current);
    await store.save(next);
    state = AsyncData(next);
  }

  /// Crea un pack vacío y devuelve su id.
  Future<String> create(String name, {required bool animated}) async {
    final now = DateTime.now();
    final id = 'pack_${now.microsecondsSinceEpoch}';
    await _mutate(
      (packs) => [
        ...packs,
        StickerPack(
          id: id,
          name: name.trim(),
          animated: animated,
          createdAt: now,
        ),
      ],
    );
    return id;
  }

  Future<void> rename(String packId, String name) => _mutate(
    (packs) => [
      for (final p in packs)
        if (p.id == packId) p.copyWith(name: name.trim()) else p,
    ],
  );

  Future<void> delete(String packId) =>
      _mutate((packs) => packs.where((p) => p.id != packId).toList());

  Future<void> addStickers(String packId, Iterable<String> ids) =>
      _mutate((packs) => PacksStore.addStickers(packs, packId, ids));

  Future<void> removeSticker(String packId, String stickerId) => _mutate(
    (packs) => [
      for (final p in packs)
        if (p.id == packId)
          p.copyWith(
            stickerIds: p.stickerIds.where((s) => s != stickerId).toList(),
          )
        else
          p,
    ],
  );

  /// Mueve un sticker dentro del pack (el primero da la bandeja).
  Future<void> reorder(String packId, int oldIndex, int newIndex) => _mutate(
    (packs) => [
      for (final p in packs)
        if (p.id == packId)
          p.copyWith(
            stickerIds: [...p.stickerIds]
              ..insert(newIndex, p.stickerIds[oldIndex])
              ..removeAt(oldIndex < newIndex ? oldIndex : oldIndex + 1),
          )
        else
          p,
    ],
  );

  /// Coloca un sticker recién creado en un pack de su tipo.
  Future<void> placeNew(Creation creation) => _mutate(
    (packs) => PacksStore.placeNew(packs, creation, now: DateTime.now()),
  );
}

/// Preferencias de la app.
final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final store = await ref.watch(settingsStoreProvider.future);
    return await store.load();
  }

  Future<void> _update(AppSettings Function(AppSettings s) change) async {
    final next = change(state.value ?? const AppSettings());
    state = AsyncData(next);
    final store = await ref.read(settingsStoreProvider.future);
    await store.save(next);
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _update((s) => s.copyWith(themeMode: mode));

  Future<void> markOnboardingSeen() =>
      _update((s) => s.copyWith(onboardingSeen: true));
}

/// Borra stickers y los quita de sus packs.
Future<void> deleteCreations(
  WidgetRef ref,
  Iterable<Creation> creations,
) async {
  final store = await ref.read(creationsStoreProvider.future);
  for (final c in creations) {
    await store.delete(c);
  }
  ref.invalidate(creationsProvider);
}

final developerAppsRepositoryProvider = Provider<DeveloperAppsRepository>(
  (ref) => const DeveloperAppsRepository(),
);

/// `true` en iOS: decide la tienda de «Más del desarrollador».
final isIOSProvider = Provider<bool>((ref) => Platform.isIOS);

/// Otras apps del desarrollador en la tienda de esta plataforma.
final developerAppsProvider = FutureProvider<List<DeveloperApp>>((ref) {
  final locale = PlatformDispatcher.instance.locale;
  return ref
      .watch(developerAppsRepositoryProvider)
      .fetch(
        iOS: ref.watch(isIOSProvider),
        languageCode: locale.languageCode,
        countryCode: locale.countryCode ?? 'US',
      );
});
