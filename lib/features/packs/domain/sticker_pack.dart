import 'package:meta/meta.dart';

/// Pack de stickers con nombre que se envía a WhatsApp.
///
/// WhatsApp no mezcla stickers animados y estáticos en un mismo pack, así que
/// cada pack es de un solo tipo ([animated]).
@immutable
class StickerPack {
  const new({
    required this.id,
    required this.name,
    required this.animated,
    required this.createdAt,
    this.stickerIds = const [],
  });

  factory fromJson(Map<String, Object?> json) => StickerPack(
    id: json['id']! as String,
    name: json['name']! as String,
    animated: json['animated']! as bool,
    createdAt: DateTime.parse(json['createdAt']! as String),
    stickerIds: [
      for (final id in json['stickerIds'] as List<Object?>? ?? const [])
        if (id is String) id,
    ],
  );

  /// Largo máximo del nombre que acepta WhatsApp.
  static const maxNameLength = 128;

  final String id;
  final String name;
  final bool animated;
  final DateTime createdAt;

  /// Orden de los stickers en el pack (el primero da la bandeja).
  final List<String> stickerIds;

  StickerPack copyWith({String? name, List<String>? stickerIds}) => StickerPack(
    id: id,
    name: name ?? this.name,
    animated: animated,
    createdAt: createdAt,
    stickerIds: stickerIds ?? this.stickerIds,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'animated': animated,
    'createdAt': createdAt.toIso8601String(),
    'stickerIds': stickerIds,
  };
}
