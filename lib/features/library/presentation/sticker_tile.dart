import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:stikazo/features/library/domain/creation.dart';

/// Miniatura de un sticker con indicador de sonido y de selección.
class StickerTile extends StatelessWidget {
  const new({
    required this.creation,
    super.key,
    this.selected,
    this.onTap,
    this.onLongPress,
  });

  final Creation creation;

  /// `null` fuera del modo selección.
  final bool? selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = selected ?? false;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedPadding(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.all(isSelected ? 10 : 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(creation.trayPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            if (creation.hasAudio)
              Positioned(
                right: 6,
                bottom: 6,
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: scheme.primary,
                  child: Icon(
                    Icons.volume_up,
                    size: 13,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            if (selected != null)
              Positioned(
                left: 6,
                top: 6,
                child: Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? scheme.primary : scheme.outline,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
