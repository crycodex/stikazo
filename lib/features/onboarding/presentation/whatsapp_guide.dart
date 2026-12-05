import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Guía de 3 pasos para crear el sound sticker dentro de WhatsApp.
class WhatsAppGuide extends StatelessWidget {
  const new({super.key, this.whatsAppInstalled});

  /// `null` mientras se comprueba.
  final bool? whatsAppInstalled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final steps = Platform.isIOS
        ? [l10n.guideIos1, l10n.guideIos2, l10n.guideIos3]
        : [l10n.guideAndroid1, l10n.guideAndroid2, l10n.guideAndroid3];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.guideTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.guideIntro),
        const SizedBox(height: 8),
        for (final (i, step) in steps.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
            title: Text(step),
          ),
        const SizedBox(height: 4),
        Text(l10n.guideNoFeature, style: theme.textTheme.bodySmall),
        if (whatsAppInstalled == false) ...[
          const SizedBox(height: 8),
          Text(
            l10n.guideWhatsAppMissing,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
