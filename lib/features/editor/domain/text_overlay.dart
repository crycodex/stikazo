import 'package:meta/meta.dart';

/// Posición vertical del texto sobre el sticker.
enum TextPlacement { top, center, bottom }

/// Texto que se dibuja encima del sticker.
@immutable
class TextOverlay {
  const new({
    required this.text,
    this.colorArgb = 0xFFFFFFFF,
    this.outlineArgb = 0xFF000000,
    this.placement = TextPlacement.bottom,
    this.scale = 1,
  });

  static const none = TextOverlay(text: '');

  /// Largo máximo para que siga legible en 512 px.
  static const maxLength = 60;

  final String text;
  final int colorArgb;
  final int outlineArgb;
  final TextPlacement placement;

  /// Multiplicador del tamaño de letra (0.6 a 1.6).
  final double scale;

  bool get isEmpty => text.trim().isEmpty;

  TextOverlay copyWith({
    String? text,
    int? colorArgb,
    int? outlineArgb,
    TextPlacement? placement,
    double? scale,
  }) => TextOverlay(
    text: text ?? this.text,
    colorArgb: colorArgb ?? this.colorArgb,
    outlineArgb: outlineArgb ?? this.outlineArgb,
    placement: placement ?? this.placement,
    scale: scale ?? this.scale,
  );
}
