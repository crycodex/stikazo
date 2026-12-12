import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/app/widgets/stikazo_logo.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/core/render/sticker_text_painter.dart';
import 'package:stikazo/features/create/presentation/create_sheet.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/text_overlay.dart';
import 'package:stikazo/features/editor/presentation/editor_screen.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/library/presentation/sticker_tile.dart';
import 'package:stikazo/features/onboarding/presentation/whatsapp_guide.dart';
import 'package:stikazo/features/packs/presentation/pack_dialogs.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Filtros de la colección.
enum StickerFilter { all, sound, animated, static }

/// Pestaña «Stickers»: la colección, con filtros, selección y crear.
class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key, this.picker});

  /// Inyectable para pruebas.
  final ImagePicker? picker;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ImagePicker _picker = widget.picker ?? ImagePicker();
  bool _loading = false;
  StickerFilter _filter = StickerFilter.all;

  /// `null` fuera del modo selección.
  Set<String>? _selected;

  Future<void> _create() async {
    final source = await showCreateSheet(context);
    if (source == null || !mounted) return;
    if (source == CreateSource.text) {
      await _createText();
    } else {
      await _pick(source);
    }
  }

  Future<void> _pick(CreateSource source) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final file = switch (source) {
        CreateSource.video => await _picker.pickVideo(
          source: ImageSource.camera,
          maxDuration: InputSpec.maxMicRecording,
        ),
        CreateSource.photo => await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 2048,
          maxHeight: 2048,
        ),
        _ => await _picker.pickMedia(),
      };
      if (file == null) return;
      setState(() => _loading = true);
      final media = await ref.read(mediaProbeProvider).probe(file.path);
      if (!mounted) return;
      setState(() => _loading = false);
      // Sin await: el editor puede cerrarse con go('/') y ese Future nunca
      // se completaría, dejando la capa de carga pegada.
      unawaited(router.push('/editor', extra: media));
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Sticker solo de texto: genera un fondo de 512×512 y abre el editor
  /// con el panel de texto listo.
  Future<void> _createText() async {
    final background = await showTextBackgroundSheet(context);
    if (background == null || !mounted) return;
    final router = GoRouter.of(context);
    final tmp = await getTemporaryDirectory();
    final path = p.join(
      tmp.path,
      'text_${DateTime.now().microsecondsSinceEpoch}.png',
    );
    await StickerTextPainter.renderPng(
      TextOverlay.none,
      path: path,
      backgroundArgb: background,
    );
    const size = Mp4Spec.size;
    unawaited(
      router.push(
        '/editor',
        extra: TextStickerSource(
          SourceMedia(
            path: path,
            kind: MediaKind.image,
            width: size,
            height: size,
          ),
          backgroundArgb: background,
        ),
      ),
    );
  }

  void _showGuide() {
    final installed = ref.read(whatsAppInstalledProvider).value;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: WhatsAppGuide(whatsAppInstalled: installed),
        ),
      ),
    );
  }

  List<Creation> _filtered(List<Creation> all) => switch (_filter) {
    StickerFilter.all => all,
    StickerFilter.sound => all.where((c) => c.hasAudio).toList(),
    StickerFilter.animated => all.where((c) => c.animatedWebp).toList(),
    StickerFilter.static => all.where((c) => !c.animatedWebp).toList(),
  };

  void _toggle(String id) => setState(() {
    final selected = _selected ??= {};
    if (!selected.remove(id)) selected.add(id);
    if (selected.isEmpty) _selected = null;
  });

  List<Creation> _selection(List<Creation> all) {
    final ids = _selected ?? const {};
    return all.where((c) => ids.contains(c.id)).toList();
  }

  Future<void> _deleteSelected(List<Creation> all) async {
    final l10n = AppLocalizations.of(context);
    final chosen = _selection(all);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteManyConfirm(chosen.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmDelete'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.creationDeleteYes),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await deleteCreations(ref, chosen);
    if (mounted) setState(() => _selected = null);
  }

  Future<void> _shareSelected(List<Creation> all) async {
    final files = [
      for (final c in _selection(all))
        if (c.hasMp4) XFile(c.mp4Path, mimeType: 'video/mp4'),
    ];
    if (files.isEmpty) return;
    await SharePlus.instance.share(ShareParams(files: files));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final creations = ref.watch(creationsProvider);
    final all = creations.value ?? const <Creation>[];
    final selected = _selected;

    return PopScope(
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _selected = null);
      },
      child: Scaffold(
        appBar: selected == null
            ? AppBar(
                title: const StikazoLockup(),
                actions: [
                  IconButton(
                    tooltip: l10n.homeHowTo,
                    icon: const Icon(Icons.help_outline),
                    onPressed: _showGuide,
                  ),
                ],
              )
            : AppBar(
                leading: IconButton(
                  tooltip: l10n.selectionClear,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selected = null),
                ),
                title: Text(l10n.selectionCount(selected.length)),
                actions: [
                  IconButton(
                    key: const Key('selectionShare'),
                    tooltip: l10n.selectionShare,
                    icon: const Icon(Icons.ios_share),
                    onPressed: () => _shareSelected(all),
                  ),
                  IconButton(
                    key: const Key('selectionAddToPack'),
                    tooltip: l10n.selectionAddToPack,
                    icon: const Icon(Icons.library_add_outlined),
                    onPressed: () async {
                      await showAddToPackSheet(context, ref, _selection(all));
                      if (mounted) setState(() => _selected = null);
                    },
                  ),
                  IconButton(
                    key: const Key('selectionDelete'),
                    tooltip: l10n.selectionDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteSelected(all),
                  ),
                ],
              ),
        floatingActionButton: selected == null
            ? FloatingActionButton.extended(
                key: const Key('createFab'),
                onPressed: _loading ? null : _create,
                icon: const Icon(Icons.add),
                label: Text(l10n.createTitle),
              )
            : null,
        body: Stack(
          children: [
            switch (creations) {
              AsyncData(:final value) when value.isEmpty => Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    title: l10n.homeEmptyTitle,
                    body: l10n.homeNoCreations,
                    action: FilledButton.icon(
                      key: const Key('emptyCreate'),
                      onPressed: _create,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.createTitle),
                    ),
                  ),
                ),
              ),
              AsyncData(:final value) => _collection(value),
              AsyncError(:final error) => Center(
                child: Text(failureMessage(l10n, error)),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
            if (_loading)
              ColoredBox(
                color: theme.colorScheme.surface.withValues(alpha: 0.8),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(l10n.loadingMedia),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _collection(List<Creation> all) {
    final l10n = AppLocalizations.of(context);
    final shown = _filtered(all);
    final selected = _selected;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final f in StickerFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('filter-${f.name}'),
                      label: Text(switch (f) {
                        StickerFilter.all => l10n.filterAll,
                        StickerFilter.sound => l10n.filterSound,
                        StickerFilter.animated => l10n.filterAnimated,
                        StickerFilter.static => l10n.filterStatic,
                      }),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l10n.filterEmpty, textAlign: TextAlign.center),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            sliver: SliverGrid.extent(
              // 3 columnas en teléfono; más en iPad.
              maxCrossAxisExtent: 160,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final c in shown)
                  StickerTile(
                    key: Key('creation-${c.id}'),
                    creation: c,
                    selected: selected?.contains(c.id),
                    onTap: () => selected == null
                        ? context.push('/creation/${c.id}')
                        : _toggle(c.id),
                    onLongPress: () => _toggle(c.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
