import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:stikazo/features/library/domain/creation.dart';

/// Guarda cada creación en su propia carpeta dentro de documentos.
///
/// Fase 1: sin base de datos; en Fase 4 se indexa con Drift (ADR-003).
class CreationsStore {
  const new(this.root);

  final Directory root;

  /// Carpeta nueva y vacía para una creación.
  Future<Directory> createDirectory(String id) =>
      Directory(p.join(root.path, id)).create(recursive: true);

  Future<void> save(Creation creation) =>
      File(p.join(creation.directory, Creation.metaName))
          .writeAsString(jsonEncode(creation.toJson()));

  /// Creaciones válidas, la más reciente primero.
  Future<List<Creation>> list() async {
    if (!root.existsSync()) return const [];
    final result = <Creation>[];
    await for (final entity in root.list()) {
      if (entity is! Directory) continue;
      final meta = File(p.join(entity.path, Creation.metaName));
      if (!meta.existsSync()) continue;
      try {
        final json = jsonDecode(await meta.readAsString());
        if (json is Map<String, Object?>) {
          result.add(Creation.fromJson(entity.path, json));
        }
      } on FormatException {
        continue;
      }
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  Future<void> delete(Creation creation) async {
    final dir = Directory(creation.directory);
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}
