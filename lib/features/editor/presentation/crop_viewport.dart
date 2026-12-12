import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:stikazo/features/editor/domain/crop_region.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:video_player/video_player.dart';

/// Visor cuadrado con pellizco/arrastre. Devuelve el recorte con
/// [CropViewportState.currentCrop].
class CropViewport extends StatefulWidget {
  const new({required this.media, this.video, this.foreground, super.key});

  final SourceMedia media;

  /// Controlador ya inicializado para videos; `null` en imágenes/GIF.
  final VideoPlayerController? video;

  /// Capa encima del encuadre que no recibe gestos (vista previa del texto).
  final Widget? foreground;

  @override
  State<CropViewport> createState() => CropViewportState();
}

class CropViewportState extends State<CropViewport> {
  final _controller = TransformationController();
  double _viewport = 0;

  /// Recorte actual en píxeles de la fuente.
  CropRegion get currentCrop {
    if (_viewport <= 0) {
      return CropRegion.centered(widget.media.width, widget.media.height);
    }
    final matrix = _controller.value;
    final translation = matrix.getTranslation();
    return CropRegion.fromViewport(
      sourceWidth: widget.media.width,
      sourceHeight: widget.media.height,
      viewport: _viewport,
      scale: matrix.getMaxScaleOnAxis(),
      dx: translation.x,
      dy: translation.y,
    );
  }

  Size _childSize(double viewport) {
    final m = widget.media;
    final scale = viewport / math.min(m.width, m.height);
    return Size(m.width * scale, m.height * scale);
  }

  void _center(double viewport) {
    final child = _childSize(viewport);
    _controller.value = Matrix4.translationValues(
      -(child.width - viewport) / 2,
      -(child.height - viewport) / 2,
      0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = math.min(constraints.maxWidth, 420).toDouble();
        if (viewport != _viewport) {
          _viewport = viewport;
          _center(viewport);
        }
        final child = _childSize(viewport);
        final video = widget.video;
        final foreground = widget.foreground;
        return Center(
          child: SizedBox.square(
            dimension: viewport,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: Colors.black12,
                    child: InteractiveViewer(
                      transformationController: _controller,
                      constrained: false,
                      minScale: 1,
                      maxScale: 6,
                      child: SizedBox.fromSize(
                        size: child,
                        child: video != null
                            ? VideoPlayer(video)
                            : Image.file(
                                File(widget.media.path),
                                fit: BoxFit.fill,
                                gaplessPlayback: true,
                              ),
                      ),
                    ),
                  ),
                  if (foreground != null) IgnorePointer(child: foreground),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
