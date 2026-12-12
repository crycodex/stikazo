import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/errors/app_failure.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Ejecuta la exportación con progreso y opción de cancelar.
class ExportScreen extends ConsumerStatefulWidget {
  const new({required this.project, super.key});

  final StickerProject project;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportStage _stage = ExportStage.video;
  double _fraction = 0;
  Object? _error;
  StickerExporter? _exporter;

  /// Peso de cada etapa en la barra total.
  static const Map<ExportStage, (double, double)> _weights = {
    ExportStage.video: (0.0, 0.6),
    ExportStage.sticker: (0.6, 0.35),
    ExportStage.tray: (0.95, 0.02),
    ExportStage.sound: (0.97, 0.03),
  };

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    try {
      final exporter = await ref.read(stickerExporterProvider.future);
      _exporter = exporter;
      final result = await exporter.export(
        widget.project,
        onProgress: (stage, fraction) {
          if (!mounted) return;
          setState(() {
            _stage = stage;
            _fraction = fraction;
          });
        },
      );
      // Al pack de su tipo, para que 3 stickers ya formen un pack listo.
      try {
        await ref.read(packsProvider.notifier).placeNew(result.creation);
      } on Object catch (e) {
        debugPrint('Stikazo: no se pudo agregar al pack: $e');
      }
      ref.invalidate(creationsProvider);
      if (!mounted) return;
      context.pushReplacement('/creation/${result.creation.id}', extra: result);
    } on CancelledFailure {
      if (mounted) _leave();
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (offset, weight) = _weights[_stage]!;
    final total = (offset + weight * _fraction).clamp(0.0, 1.0);
    final stageLabel = switch (_stage) {
      ExportStage.video => l10n.exportStageVideo,
      ExportStage.sticker => l10n.exportStageSticker,
      ExportStage.tray || ExportStage.sound => l10n.exportStageTray,
    };
    final error = _error;

    return PopScope(
      canPop: error != null,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.exportTitle),
          automaticallyImplyLeading: error != null,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: error != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        failureMessage(l10n, error),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _leave,
                        child: Text(l10n.exportBack),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(stageLabel, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(value: total),
                      const SizedBox(height: 8),
                      Text('${(total * 100).round()} %'),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        key: const Key('cancelExport'),
                        onPressed: () => unawaited(_exporter?.cancel()),
                        child: Text(l10n.exportCancel),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
