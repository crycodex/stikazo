import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Diálogo para crear un pack. Devuelve su id o `null` si se cancela.
///
/// Si [animated] viene fijo, no se pregunta el tipo.
Future<String?> showNewPackDialog(
  BuildContext context,
  WidgetRef ref, {
  bool? animated,
}) async {
  final result = await showDialog<(String, bool)>(
    context: context,
    builder: (context) => _NewPackDialog(fixedAnimated: animated),
  );
  if (result == null) return null;
  return await ref
      .read(packsProvider.notifier)
      .create(result.$1, animated: result.$2);
}

class _NewPackDialog extends StatefulWidget {
  const new({this.fixedAnimated});

  final bool? fixedAnimated;

  @override
  State<_NewPackDialog> createState() => _NewPackDialogState();
}

class _NewPackDialogState extends State<_NewPackDialog> {
  final _name = TextEditingController();
  late bool _animated = widget.fixedAnimated ?? true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, (name, _animated));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.packsNew),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('packName'),
            controller: _name,
            autofocus: true,
            maxLength: StickerPack.maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.packNameLabel),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.fixedAnimated == null) ...[
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(l10n.packTypeAnimated)),
                ButtonSegment(value: false, label: Text(l10n.packTypeStatic)),
              ],
              selected: {_animated},
              onSelectionChanged: (v) => setState(() => _animated = v.first),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.packTypeHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('packCreate'),
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          child: Text(l10n.packCreate),
        ),
      ],
    );
  }
}

/// Pide un nombre nuevo para [pack].
Future<void> showRenamePackDialog(
  BuildContext context,
  WidgetRef ref,
  StickerPack pack,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: pack.name);
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.packRename),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: StickerPack.maxNameLength,
        decoration: InputDecoration(labelText: l10n.packNameLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  controller.dispose();
  if (name == null || name.trim().isEmpty) return;
  await ref.read(packsProvider.notifier).rename(pack.id, name);
}

/// Hoja para agregar [stickers] a un pack existente o nuevo.
///
/// Solo se agregan los stickers compatibles con el tipo del pack.
Future<void> showAddToPackSheet(
  BuildContext context,
  WidgetRef ref,
  List<Creation> stickers,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final usable = stickers.where((c) => c.hasWebp).toList();
  final hasAnimated = usable.any((c) => c.animatedWebp);
  final hasStatic = usable.any((c) => !c.animatedWebp);

  Future<void> addTo(StickerPack pack) async {
    final ids = [
      for (final c in usable)
        if (c.animatedWebp == pack.animated) c.id,
    ];
    if (ids.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.addToPackIncompatible)),
      );
      return;
    }
    await ref.read(packsProvider.notifier).addStickers(pack.id, ids);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.addToPackDone(pack.name))),
    );
  }

  final picked = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final packs = ref.watch(packsProvider).value ?? const [];
        final compatible = packs
            .where((p) => p.animated ? hasAnimated : hasStatic)
            .toList();
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(
                    l10n.addToPackTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.add)),
                  title: Text(l10n.packsNew),
                  onTap: () => Navigator.pop(context, 'new'),
                ),
                for (final p in compatible)
                  ListTile(
                    leading: Icon(
                      p.animated ? Icons.animation : Icons.image_outlined,
                    ),
                    title: Text(p.name),
                    subtitle: Text(l10n.packStickerCount(p.stickerIds.length)),
                    onTap: () => Navigator.pop(context, p),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
  if (!context.mounted) return;
  if (picked is StickerPack) {
    await addTo(picked);
  } else if (picked == 'new') {
    final id = await showNewPackDialog(
      context,
      ref,
      animated: hasAnimated && hasStatic ? null : hasAnimated,
    );
    if (id == null) return;
    final pack = ref
        .read(packsProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull;
    if (pack != null) await addTo(pack);
  }
}
