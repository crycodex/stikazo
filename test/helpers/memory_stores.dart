import 'dart:io';

import 'package:stikazo/features/packs/data/packs_store.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/features/settings/data/settings_store.dart';
import 'package:stikazo/features/settings/domain/app_settings.dart';

/// [PacksStore] en memoria: sin IO real en pruebas de widgets.
class MemoryPacksStore extends PacksStore {
  new([this.packs]) : super(File('memory://packs.json'));

  List<StickerPack>? packs;

  @override
  Future<List<StickerPack>?> load() async => packs;

  @override
  Future<void> save(List<StickerPack> packs) async => this.packs = packs;
}

/// [SettingsStore] en memoria.
class MemorySettingsStore extends SettingsStore {
  new([this.settings = const AppSettings()])
    : super(File('memory://settings.json'));

  AppSettings settings;

  @override
  Future<AppSettings> load() async => settings;

  @override
  Future<void> save(AppSettings settings) async => this.settings = settings;
}
