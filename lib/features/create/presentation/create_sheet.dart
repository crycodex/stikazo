import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/theme.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// De dónde sale un sticker nuevo.
enum CreateSource { gallery, photo, video, text }

/// Hoja «Crear sticker» con las cuatro fuentes.
Future<CreateSource?> showCreateSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final options = [
    (
      CreateSource.gallery,
      Icons.photo_library_outlined,
      l10n.homeFromGallery,
      l10n.homeFromGalleryHint,
    ),
    (
      CreateSource.video,
      Icons.videocam_outlined,
      l10n.homeFromCamera,
      l10n.homeFromCameraHint,
    ),
    (
      CreateSource.photo,
      Icons.photo_camera_outlined,
      l10n.createPhoto,
      l10n.createPhotoHint,
    ),
    (
      CreateSource.text,
      Icons.text_fields,
      l10n.createText,
      l10n.createTextHint,
    ),
  ];
  return showModalBottomSheet<CreateSource>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text(
                  l10n.createTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final (source, icon, label, hint) in options)
                    Card(
                      key: Key('create-${source.name}'),
                      clipBehavior: Clip.antiAlias,
                      color: theme.colorScheme.surfaceContainer,
                      child: InkWell(
                        onTap: () => Navigator.pop(context, source),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(
                                  icon,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(label, style: theme.textTheme.titleSmall),
                              Text(
                                hint,
                                style: theme.textTheme.bodySmall,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Elige el fondo de un sticker de texto (ARGB; alfa 0 = transparente).
Future<int?> showTextBackgroundSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.textBackgroundTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in AppColors.stickerBackgrounds)
                  ColorDot(
                    key: Key('bg-${color.toARGB32()}'),
                    color: color,
                    size: 52,
                    tooltip: color.a == 0
                        ? l10n.textBackgroundTransparent
                        : null,
                    onTap: () => Navigator.pop(context, color.toARGB32()),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Círculo de color seleccionable (transparente = cuadriculado).
class ColorDot extends StatelessWidget {
  const new({
    required this.color,
    required this.onTap,
    super.key,
    this.size = 36,
    this.selected = false,
    this.tooltip,
  });

  final Color color;
  final VoidCallback onTap;
  final double size;
  final bool selected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dot = InkResponse(
      onTap: onTap,
      radius: size / 2 + 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.a == 0 ? null : color,
          gradient: color.a == 0
              ? const SweepGradient(
                  colors: [
                    Color(0xFFDDDDDD),
                    Colors.white,
                    Color(0xFFDDDDDD),
                    Colors.white,
                    Color(0xFFDDDDDD),
                  ],
                )
              : null,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: color.a == 0
            ? Icon(Icons.block, size: size * 0.5, color: Colors.black38)
            : null,
      ),
    );
    final t = tooltip;
    return t == null ? dot : Tooltip(message: t, child: dot);
  }
}
