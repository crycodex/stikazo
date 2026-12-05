import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/config/export_specs.dart';
import 'package:stikazo/core/errors/failure_message.dart';
import 'package:stikazo/core/platform/whatsapp_service.dart';
import 'package:stikazo/features/library/domain/creation.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Estado del pack WebP sin sonido y botones para enviarlo.
class PackCard extends ConsumerStatefulWidget {
  const new({required this.creations, super.key});

  final List<Creation> creations;

  @override
  ConsumerState<PackCard> createState() => _PackCardState();
}

class _PackCardState extends ConsumerState<PackCard> {
  bool _sending = false;

  Future<void> _send({required bool animated}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await ref
          .read(whatsAppServiceProvider)
          .sendPack(widget.creations, animated: animated);
      messenger.showSnackBar(SnackBar(content: Text(l10n.packSent)));
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _row({
    required String label,
    required int count,
    required String action,
    required bool animated,
  }) {
    final l10n = AppLocalizations.of(context);
    const min = StickerPackSpec.minStickers;
    final ready = count >= min;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                if (!ready && count > 0)
                  Text(
                    l10n.packNeedMore(min, min - count),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          FilledButton.tonal(
            onPressed: ready && !_sending
                ? () => _send(animated: animated)
                : null,
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final animated = WhatsAppService.packCandidates(
      widget.creations,
      animated: true,
    ).length;
    final static = WhatsAppService.packCandidates(
      widget.creations,
      animated: false,
    ).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.packTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.packBody, style: Theme.of(context).textTheme.bodySmall),
            _row(
              label: l10n.packAnimatedCount(animated),
              count: animated,
              action: l10n.packSendAnimated,
              animated: true,
            ),
            if (static > 0)
              _row(
                label: l10n.packStaticCount(static),
                count: static,
                action: l10n.packSendStatic,
                animated: false,
              ),
          ],
        ),
      ),
    );
  }
}
