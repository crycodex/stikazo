import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/library/presentation/sticker_tile.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/features/packs/presentation/pack_dialogs.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Detalle de un pack: stickers, edición y envío a WhatsApp.
class PackDetailScreen extends ConsumerStatefulWidget {
  const new({required this.packId, super.key});

  final String packId;

  @override
  ConsumerState<PackDetailScreen> createState() => _PackDetailScreenState();
}

class _PackDetailScreenState extends ConsumerState<PackDetailScreen> {
  bool _sending = false;

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send(StickerPack pack, List<Creation> creations) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      await ref.read(whatsAppServiceProvider).sendPack(pack, creations);
      _snack(l10n.packSent);
    } on Object catch (e) {
      _snack(failureMessage(l10n, e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(StickerPack pack) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.packDeleteConfirm(pack.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.creationDeleteYes),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(packsProvider.notifier).delete(pack.id);
    if (mounted) context.pop();
  }

  Future<void> _pickStickers(StickerPack pack, List<Creation> all) async {
    final options = all
        .where(
          (c) =>
              c.hasWebp &&
              c.animatedWebp == pack.animated &&
              !pack.stickerIds.contains(c.id),
        )
        .toList();
    final room = StickerPackSpec.maxStickers - pack.stickerIds.length;
    final ids = await showModalBottomSheet<List<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _StickerPicker(options: options, room: room),
    );
    if (ids == null || ids.isEmpty) return;
    await ref.read(packsProvider.notifier).addStickers(pack.id, ids);
  }

  Future<void> _stickerMenu(StickerPack pack, Creation c, int index) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_full),
              title: Text(l10n.creationTitle),
              onTap: () => Navigator.pop(context, 'open'),
            ),
            if (index > 0)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(l10n.packSetCover),
                onTap: () => Navigator.pop(context, 'cover'),
              ),
            ListTile(
              leading: const Icon(Icons.remove_circle_outline),
              title: Text(l10n.packRemoveSticker),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    final packs = ref.read(packsProvider.notifier);
    switch (action) {
      case 'open':
        if (mounted) unawaited(context.push('/creation/${c.id}'));
      case 'cover':
        await packs.reorder(pack.id, index, 0);
      case 'remove':
        await packs.removeSticker(pack.id, c.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pack = ref
        .watch(packsProvider)
        .value
        ?.where((p) => p.id == widget.packId)
        .firstOrNull;
    final creations = ref.watch(creationsProvider).value ?? const [];
    if (pack == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final byId = {for (final c in creations) c.id: c};
    final stickers = pack.stickerIds.map((id) => byId[id]).nonNulls.toList();
    final ready = WhatsAppService.packStickers(pack, creations);
    const min = StickerPackSpec.minStickers;
    final full = pack.stickerIds.length >= StickerPackSpec.maxStickers;
    final installed = ref.watch(whatsAppInstalledProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(pack.name, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => v == 'rename'
                ? showRenamePackDialog(context, ref, pack)
                : _delete(pack),
            itemBuilder: (context) => [
              PopupMenuItem(value: 'rename', child: Text(l10n.packRename)),
              PopupMenuItem(value: 'delete', child: Text(l10n.packDelete)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${l10n.packStickerCount(stickers.length)} · '
            '${pack.animated ? l10n.packTypeAnimated : l10n.packTypeStatic}',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            ready.length >= min
                ? l10n.packReady
                : l10n.packNeedMore(min, min - ready.length),
            style: theme.textTheme.bodySmall?.copyWith(
              color: ready.length >= min
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (stickers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(l10n.packEmptyDetail, textAlign: TextAlign.center),
            )
          else
            GridView.extent(
              maxCrossAxisExtent: 100,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (i, c) in stickers.indexed)
                  StickerTile(
                    key: Key('packSticker-${c.id}'),
                    creation: c,
                    onTap: () => _stickerMenu(pack, c, i),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('packAddStickers'),
            onPressed: full ? null : () => _pickStickers(pack, creations),
            icon: const Icon(Icons.add),
            label: Text(
              full
                  ? l10n.packFull(StickerPackSpec.maxStickers)
                  : l10n.packAddStickers,
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.packBody, style: theme.textTheme.bodySmall),
          if (installed == false) ...[
            const SizedBox(height: 8),
            Text(
              l10n.guideWhatsAppMissing,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton.icon(
            key: const Key('sendPack'),
            onPressed: ready.length >= min && !_sending
                ? () => _send(pack, creations)
                : null,
            icon: _sending
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_reaction_outlined),
            label: Text(l10n.packAddToWhatsApp),
          ),
        ),
      ),
    );
  }
}

class _StickerPicker extends StatefulWidget {
  const new({required this.options, required this.room});

  final List<Creation> options;
  final int room;

  @override
  State<_StickerPicker> createState() => _StickerPickerState();
}

class _StickerPickerState extends State<_StickerPicker> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.packPickerTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (widget.options.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l10n.packPickerNone, textAlign: TextAlign.center),
                )
              else
                Flexible(
                  child: GridView.extent(
                    maxCrossAxisExtent: 100,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    shrinkWrap: true,
                    children: [
                      for (final c in widget.options)
                        StickerTile(
                          key: Key('pick-${c.id}'),
                          creation: c,
                          selected: _selected.contains(c.id),
                          onTap: () => setState(() {
                            if (!_selected.remove(c.id) &&
                                _selected.length < widget.room) {
                              _selected.add(c.id);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('pickConfirm'),
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, _selected.toList()),
                child: Text(l10n.packPickerAdd(_selected.length)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
