import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/onboarding/presentation/whatsapp_guide.dart';
import 'package:stikazo/features/packs/presentation/pack_dialogs.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';
import 'package:video_player/video_player.dart';

/// Sticker terminado: vista previa, guardar, compartir, WhatsApp y pack.
class CreationScreen extends ConsumerWidget {
  const new({required this.id, this.result, super.key});

  final String id;

  /// Presente justo después de exportar (para avisos de reducción).
  final ExportResult? result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final creations = ref.watch(creationsProvider);
    return switch (creations) {
      AsyncData(:final value) => _body(
        context,
        ref,
        value.where((c) => c.id == id).firstOrNull,
        value,
      ),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(failureMessage(l10n, error))),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    Creation? creation,
    List<Creation> all,
  ) {
    final l10n = AppLocalizations.of(context);
    if (creation == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.errorUnknown)),
      );
    }
    return _CreationView(creation: creation, all: all, result: result);
  }
}

class _CreationView extends ConsumerStatefulWidget {
  const new({required this.creation, required this.all, this.result});

  final Creation creation;
  final List<Creation> all;
  final ExportResult? result;

  @override
  ConsumerState<_CreationView> createState() => _CreationViewState();
}

class _CreationViewState extends ConsumerState<_CreationView> {
  /// `null` si el sticker no tiene MP4 (falló el codificador del teléfono).
  late final VideoPlayerController? _video = widget.creation.hasMp4
      ? VideoPlayerController.file(File(widget.creation.mp4Path))
      : null;

  Creation get _c => widget.creation;

  @override
  void initState() {
    super.initState();
    final video = _video;
    if (video == null) return;
    unawaited(
      video.initialize().then((_) async {
        await video.setLooping(true);
        await video.play();
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  void dispose() {
    unawaited(_video?.dispose());
    super.dispose();
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _guard(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on Object catch (e) {
      _snack(failureMessage(l10n, e));
    }
  }

  Future<void> _saveToGallery() => _guard(() async {
    final l10n = AppLocalizations.of(context);
    // Solo permiso de "agregar" (sin álbum): no pide leer toda la fototeca.
    if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
      throw const PermissionDeniedFailure('photos');
    }
    await Gal.putVideo(_c.mp4Path);
    _snack(l10n.creationSaved);
  });

  Future<void> _share() => _guard(() async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(_c.mp4Path, mimeType: 'video/mp4')]),
    );
  });

  Future<void> _openWhatsApp() =>
      _guard(() => ref.read(whatsAppServiceProvider).open());

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.creationDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.creationDeleteNo),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.creationDeleteYes),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _video?.pause();
    await deleteCreations(ref, [_c]);
    if (mounted) context.go('/');
  }

  Widget _preview() {
    final video = _video;
    if (video != null && video.value.isInitialized) return VideoPlayer(video);
    // Sin MP4, el WebP (animado si corresponde) hace de vista previa.
    final still = _c.hasWebp ? _c.webpPath : _c.trayPath;
    return Image.file(File(still), fit: BoxFit.cover);
  }

  String _reductionText(AppLocalizations l10n, List<WebpReductionStep> steps) {
    final names = steps.toSet().map(
      (s) => switch (s) {
        WebpReductionStep.fps => l10n.reductionFps,
        WebpReductionStep.quality => l10n.reductionQuality,
        WebpReductionStep.duration => l10n.reductionDuration,
      },
    );
    return l10n.creationWebpReduced(names.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final result = widget.result;
    final reduction = result?.webpReduction;
    final installed = ref.watch(whatsAppInstalledProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.creationTitle),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            tooltip: l10n.creationDelete,
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox.square(
              dimension: 240,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: _preview(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('saveToGallery'),
            onPressed: _c.hasMp4 ? _saveToGallery : null,
            icon: const Icon(Icons.download),
            label: Text(l10n.creationSaveToGallery),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _c.hasMp4 ? _share : null,
                  icon: const Icon(Icons.ios_share),
                  label: Text(l10n.creationShare),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('openWhatsApp'),
                  onPressed: installed == false ? null : _openWhatsApp,
                  icon: const Icon(Icons.chat_outlined),
                  label: Text(l10n.creationOpenWhatsApp),
                ),
              ),
            ],
          ),
          if (!_c.hasMp4) ...[
            const SizedBox(height: 8),
            Text(l10n.creationNoMp4, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          WhatsAppGuide(whatsAppInstalled: installed),
          const SizedBox(height: 24),
          if (!_c.hasWebp)
            Text(l10n.creationNoWebp, style: theme.textTheme.bodySmall)
          else ...[
            if (reduction != null && reduction.applied.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _reductionText(l10n, reduction.applied),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            _PacksSection(creation: _c),
          ],
        ],
      ),
    );
  }
}

/// Packs donde está el sticker y botón para agregarlo a otro.
class _PacksSection extends ConsumerWidget {
  const new({required this.creation});

  final Creation creation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final packs = (ref.watch(packsProvider).value ?? const [])
        .where((p) => p.stickerIds.contains(creation.id))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.creationInPacks, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (packs.isEmpty)
          Text(l10n.creationNotInPacks, style: theme.textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in packs)
                ActionChip(
                  avatar: const Icon(Icons.collections_bookmark_outlined),
                  label: Text(p.name),
                  onPressed: () => context.push('/pack/${p.id}'),
                ),
            ],
          ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          key: const Key('addToPack'),
          onPressed: () => showAddToPackSheet(context, ref, [creation]),
          icon: const Icon(Icons.library_add_outlined),
          label: Text(l10n.addToPackTitle),
        ),
      ],
    );
  }
}
