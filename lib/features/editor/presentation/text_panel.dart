import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/theme.dart';
import 'package:stikazo/features/create/presentation/create_sheet.dart';
import 'package:stikazo/features/editor/domain/text_overlay.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Controles del texto que va encima del sticker.
class TextPanel extends StatefulWidget {
  const new({
    required this.overlay,
    required this.onChanged,
    super.key,
    this.autofocus = false,
  });

  final TextOverlay overlay;
  final ValueChanged<TextOverlay> onChanged;
  final bool autofocus;

  @override
  State<TextPanel> createState() => _TextPanelState();
}

class _TextPanelState extends State<TextPanel> {
  late final _controller = TextEditingController(text: widget.overlay.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final o = widget.overlay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.editorText, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          key: const Key('stickerText'),
          controller: _controller,
          autofocus: widget.autofocus,
          maxLength: TextOverlay.maxLength,
          maxLines: 2,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.editorTextHint),
          onChanged: (v) => widget.onChanged(o.copyWith(text: v)),
        ),
        if (!o.isEmpty) ...[
          const SizedBox(height: 4),
          Text(l10n.editorTextColor, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in AppColors.textColors)
                ColorDot(
                  color: color,
                  selected: color.toARGB32() == o.colorArgb,
                  onTap: () => widget.onChanged(
                    o.copyWith(
                      colorArgb: color.toARGB32(),
                      // Contorno contrastado para que se lea sobre cualquier
                      // fondo.
                      outlineArgb: color.computeLuminance() > 0.4
                          ? 0xFF000000
                          : 0xFFFFFFFF,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.editorTextPosition, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<TextPlacement>(
            key: const Key('textPlacement'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: TextPlacement.top,
                label: Text(l10n.positionTop),
              ),
              ButtonSegment(
                value: TextPlacement.center,
                label: Text(l10n.positionCenter),
              ),
              ButtonSegment(
                value: TextPlacement.bottom,
                label: Text(l10n.positionBottom),
              ),
            ],
            selected: {o.placement},
            onSelectionChanged: (v) =>
                widget.onChanged(o.copyWith(placement: v.first)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(l10n.editorTextSize, style: theme.textTheme.labelLarge),
              Expanded(
                child: Slider(
                  min: 0.6,
                  max: 1.6,
                  value: o.scale,
                  onChanged: (v) => widget.onChanged(o.copyWith(scale: v)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
