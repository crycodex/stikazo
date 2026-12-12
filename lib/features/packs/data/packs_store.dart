import 'dart:convert';
import 'dart:io';

import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';

/// Guarda los packs en un archivo JSON (`packs.json`).
///
/// Sin base de datos todavía, igual que `CreationsStore` (ver ADR-003).
class PacksStore {
  const new(this.file);

  final File file;

  /// Nombre del pack automático de cada tipo.
  static const defaultAnimatedName = 'Mis stickers';
  static const defaultStaticName = 'Mis stickers (estáticos)';

  /// Packs guardados, o `null` si todavía no existe el archivo.
  Future<List<StickerPack>?> load() async {
    if (!file.existsSync()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! List<Object?>) return null;
      return [
        for (final item in json)
          if (item is Map<String, Object?>) StickerPack.fromJson(item),
      ];
    } on FormatException {
      return null;
    }
  }

  Future<void> save(List<StickerPack> packs) async {
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode([for (final p in packs) p.toJson()]));
  }

  /// Packs iniciales para quien ya tenía stickers antes de los packs con
  /// nombre: uno animado y otro estático, como el pack automático anterior.
  static List<StickerPack> migrate(
    List<Creation> creations, {
    required DateTime now,
  }) {
    // Del más antiguo al más nuevo, para que la bandeja no cambie sola.
    final ordered = creations.reversed.toList();
    final animated = [
      for (final c in ordered)
        if (c.animatedWebp && c.hasWebp) c.id,
    ];
    final statics = [
      for (final c in ordered)
        if (!c.animatedWebp && c.hasWebp) c.id,
    ];
    return [
      if (animated.isNotEmpty)
        StickerPack(
          id: 'pack_${now.microsecondsSinceEpoch}_a',
          name: defaultAnimatedName,
          animated: true,
          createdAt: now,
          stickerIds: animated.take(StickerPackSpec.maxStickers).toList(),
        ),
      if (statics.isNotEmpty)
        StickerPack(
          id: 'pack_${now.microsecondsSinceEpoch}_s',
          name: defaultStaticName,
          animated: false,
          createdAt: now,
          stickerIds: statics.take(StickerPackSpec.maxStickers).toList(),
        ),
    ];
  }

  /// Quita de los packs los stickers que ya no existen.
  static List<StickerPack> prune(
    List<StickerPack> packs,
    Iterable<String> existingIds,
  ) {
    final existing = existingIds.toSet();
    return [
      for (final p in packs)
        if (p.stickerIds.every(existing.contains))
          p
        else
          p.copyWith(
            stickerIds: p.stickerIds.where(existing.contains).toList(),
          ),
    ];
  }

  /// Agrega [ids] al pack [packId] respetando el máximo de WhatsApp.
  static List<StickerPack> addStickers(
    List<StickerPack> packs,
    String packId,
    Iterable<String> ids,
  ) => [
    for (final p in packs)
      if (p.id == packId)
        p.copyWith(
          stickerIds: {
            ...p.stickerIds,
            ...ids,
          }.take(StickerPackSpec.maxStickers).toList(),
        )
      else
        p,
  ];

  /// Pack donde va un sticker recién creado: el más nuevo de su tipo con
  /// espacio. Si no hay, crea el pack automático de ese tipo.
  static List<StickerPack> placeNew(
    List<StickerPack> packs,
    Creation creation, {
    required DateTime now,
  }) {
    if (!creation.hasWebp) return packs;
    final animated = creation.animatedWebp;
    final candidates =
        packs
            .where(
              (p) =>
                  p.animated == animated &&
                  p.stickerIds.length < StickerPackSpec.maxStickers,
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (candidates.isNotEmpty) {
      return addStickers(packs, candidates.first.id, [creation.id]);
    }
    final base = animated ? defaultAnimatedName : defaultStaticName;
    final taken = packs.map((p) => p.name).toSet();
    var name = base;
    for (var n = 2; taken.contains(name); n++) {
      name = '$base $n';
    }
    return [
      ...packs,
      StickerPack(
        id: 'pack_${now.microsecondsSinceEpoch}',
        name: name,
        animated: animated,
        createdAt: now,
        stickerIds: [creation.id],
      ),
    ];
  }
}
