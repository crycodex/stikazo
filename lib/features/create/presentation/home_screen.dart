import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/features/library/presentation/pack_card.dart';
import 'package:stikazo/features/onboarding/presentation/whatsapp_guide.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Pantalla inicial: crear desde galería/cámara, mis creaciones y el pack.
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

  Future<void> _pick({required bool camera}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final file = camera
          ? await _picker.pickVideo(
              source: ImageSource.camera,
              maxDuration: InputSpec.maxMicRecording,
            )
          : await _picker.pickMedia();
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

  void _showGuide() {
    final installed = ref.read(whatsAppInstalledProvider).value;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: WhatsAppGuide(whatsAppInstalled: installed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final creations = ref.watch(creationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.homeHowTo,
            icon: const Icon(Icons.help_outline),
            onPressed: _showGuide,
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.homeHeadline, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SourceButton(
                      key: const Key('pickGallery'),
                      icon: Icons.photo_library_outlined,
                      label: l10n.homeFromGallery,
                      hint: l10n.homeFromGalleryHint,
                      onTap: () => _pick(camera: false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SourceButton(
                      key: const Key('pickCamera'),
                      icon: Icons.videocam_outlined,
                      label: l10n.homeFromCamera,
                      hint: l10n.homeFromCameraHint,
                      onTap: () => _pick(camera: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l10n.homeMyCreations, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              switch (creations) {
                AsyncData(:final value) when value.isEmpty => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.homeNoCreations,
                    textAlign: TextAlign.center,
                  ),
                ),
                AsyncData(:final value) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CreationsGrid(creations: value),
                    const SizedBox(height: 16),
                    PackCard(creations: value),
                  ],
                ),
                AsyncError(:final error) => Text(failureMessage(l10n, error)),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ],
          ),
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
    );
  }
}

class _SourceButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 36, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(label, style: theme.textTheme.titleMedium),
              Text(
                hint,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreationsGrid extends StatelessWidget {
  const new({required this.creations});

  final List<Creation> creations;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final c in creations)
          InkWell(
            key: Key('creation-${c.id}'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.push('/creation/${c.id}'),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(c.trayPath), fit: BoxFit.cover),
                  ),
                ),
                if (c.hasAudio)
                  const Positioned(
                    right: 4,
                    bottom: 4,
                    child: Icon(Icons.volume_up, size: 16),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
