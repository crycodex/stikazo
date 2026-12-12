import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/app/widgets/stikazo_logo.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/packs/domain/sticker_pack.dart';
import 'package:stikazo/features/packs/presentation/pack_dialogs.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Pestaña «Packs»: lista de packs con su estado.
class PacksScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final packs = ref.watch(packsProvider);
    final creations = ref.watch(creationsProvider).value ?? const [];

    Future<void> create() async {
      final id = await showNewPackDialog(context, ref);
      if (id != null && context.mounted) unawaited(context.push('/pack/$id'));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPacks)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newPack'),
        onPressed: create,
        icon: const Icon(Icons.add),
        label: Text(l10n.packsNew),
      ),
      body: switch (packs) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: SingleChildScrollView(
            child: EmptyState(
              title: l10n.navPacks,
              body: l10n.packsEmpty,
            ),
          ),
        ),
        AsyncData(:final value) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) =>
              PackListTile(pack: value[i], creations: creations),
        ),
        AsyncError(:final error) => Center(
          child: Text(failureMessage(l10n, error)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Fila de un pack: portada, nombre, cantidad y estado.
class PackListTile extends StatelessWidget {
  const new({required this.pack, required this.creations, super.key});

  final StickerPack pack;
  final List<Creation> creations;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ready = WhatsAppService.packStickers(pack, creations);
    final byId = {for (final c in creations) c.id: c};
    final cover = pack.stickerIds.map((id) => byId[id]).nonNulls.firstOrNull;
    const min = StickerPackSpec.minStickers;
    final status = ready.length >= min
        ? l10n.packReady
        : l10n.packNeedMore(min, min - ready.length);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: Key('pack-${pack.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 52,
            child: cover == null
                ? ColoredBox(
                    color: theme.colorScheme.surfaceContainerHigh,
                    child: Icon(
                      pack.animated ? Icons.animation : Icons.image_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                : Image.file(File(cover.trayPath), fit: BoxFit.cover),
          ),
        ),
        title: Text(
          pack.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(
          '${l10n.packStickerCount(pack.stickerIds.length)} · '
          '${pack.animated ? l10n.packTypeAnimated : l10n.packTypeStatic}\n'
          '$status',
        ),
        isThreeLine: true,
        trailing: ready.length >= min
            ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
            : const Icon(Icons.chevron_right),
        onTap: () => context.push('/pack/${pack.id}'),
      ),
    );
  }
}
