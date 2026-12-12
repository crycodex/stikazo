import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/settings/domain/developer_app.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// «Más del desarrollador»: otras apps en la tienda de la plataforma.
class MoreAppsSection extends ConsumerWidget {
  const new({super.key});

  static Future<void> _open(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final iOS = ref.watch(isIOSProvider);
    final apps = ref.watch(developerAppsProvider);
    final storePage = iOS
        ? DeveloperLinks.appStorePage
        : DeveloperLinks.playPage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.moreAppsTitle, style: theme.textTheme.titleMedium),
        Text(
          l10n.moreAppsSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 128,
          child: switch (apps) {
            AsyncData(:final value) when value.isNotEmpty => ListView.separated(
              key: const Key('moreAppsList'),
              scrollDirection: Axis.horizontal,
              itemCount: value.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _AppCard(
                app: value[i],
                onTap: () => _open(Uri.parse(value[i].storeUrl)),
              ),
            ),
            AsyncError() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.moreAppsError,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(developerAppsProvider),
                    child: Text(l10n.moreAppsRetry),
                  ),
                ],
              ),
            ),
            AsyncData() => const SizedBox.shrink(),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('moreAppsStore'),
          onPressed: () => unawaited(_open(storePage)),
          icon: Icon(iOS ? Icons.apple : Icons.shop_outlined),
          label: Text(iOS ? l10n.moreAppsAllAppStore : l10n.moreAppsAllPlay),
        ),
      ],
    );
  }
}

class _AppCard extends StatelessWidget {
  const new({required this.app, required this.onTap});

  final DeveloperApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = app.iconUrl;
    final placeholder = ColoredBox(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Icon(Icons.apps, color: theme.colorScheme.onSurfaceVariant),
    );
    return SizedBox(
      width: 88,
      child: InkWell(
        key: Key('moreApp-${app.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              ClipRRect(
                // Esquinas tipo icono de app.
                borderRadius: BorderRadius.circular(16),
                child: SizedBox.square(
                  dimension: 68,
                  child: icon == null
                      ? placeholder
                      : Image.network(
                          icon,
                          fit: BoxFit.cover,
                          semanticLabel: app.name,
                          errorBuilder: (_, _, _) => placeholder,
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                app.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
