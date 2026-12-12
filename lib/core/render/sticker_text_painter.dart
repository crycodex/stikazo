import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:stikazo/features/editor/domain/text_overlay.dart';

/// Dibuja un [TextOverlay] sobre un lienzo cuadrado de cualquier tamaño.
///
/// Se usa tanto en la vista previa del editor como para generar el PNG que
/// FFmpeg superpone, así lo que ves es lo que sale.
class StickerTextPainter extends CustomPainter {
  const new(this.overlay, {this.backgroundArgb});

  final TextOverlay overlay;

  /// Fondo opcional (stickers solo de texto).
  final int? backgroundArgb;

  /// Tamaño de letra base relativo al lado del sticker.
  static const _baseFontFraction = 0.13;

  /// Margen relativo al lado.
  static const _marginFraction = 0.06;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final bg = backgroundArgb;
    if (bg != null) canvas.drawColor(Color(bg), BlendMode.src);
    if (overlay.isEmpty) return;

    final margin = side * _marginFraction;
    final maxWidth = size.width - margin * 2;
    var fontSize = side * _baseFontFraction * overlay.scale;

    TextPainter layout(Paint? foreground, Color? color) => TextPainter(
      text: TextSpan(
        text: overlay.text.trim(),
        style: TextStyle(
          fontSize: fontSize,
          height: 1.05,
          fontWeight: FontWeight.w900,
          color: color,
          foreground: foreground,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 4,
    )..layout(maxWidth: maxWidth);

    // Reduce la letra hasta que el texto quepa en el alto disponible.
    var fill = layout(null, Color(overlay.colorArgb));
    while ((fill.height > size.height - margin * 2 || fill.didExceedMaxLines) &&
        fontSize > side * 0.04) {
      fontSize *= 0.9;
      fill = layout(null, Color(overlay.colorArgb));
    }
    final stroke = layout(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = fontSize * 0.16
        ..strokeJoin = StrokeJoin.round
        ..color = Color(overlay.outlineArgb),
      null,
    );

    final dx = (size.width - fill.width) / 2;
    final dy = switch (overlay.placement) {
      TextPlacement.top => margin,
      TextPlacement.center => (size.height - fill.height) / 2,
      TextPlacement.bottom => size.height - margin - fill.height,
    };
    stroke.paint(canvas, Offset(dx, dy));
    fill.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(StickerTextPainter old) =>
      old.overlay != overlay || old.backgroundArgb != backgroundArgb;

  /// Genera un PNG cuadrado de [size] px con el texto (fondo transparente
  /// salvo que se indique [backgroundArgb]) y lo guarda en [path].
  static Future<File> renderPng(
    TextOverlay overlay, {
    required String path,
    int size = 512,
    int? backgroundArgb,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final dim = Size.square(size.toDouble());
    StickerTextPainter(
      overlay,
      backgroundArgb: backgroundArgb,
    ).paint(canvas, dim);
    final image = await recorder.endRecording().toImage(size, size);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return await File(path).writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  }
}
