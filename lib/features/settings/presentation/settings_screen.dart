import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/app/widgets/stikazo_logo.dart';
import 'package:stikazo/features/onboarding/presentation/whatsapp_guide.dart';
import 'package:stikazo/features/settings/presentation/more_apps_section.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Pestaña «Ajustes»: tema, guía de WhatsApp e introducción.
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mode =
        ref.watch(settingsProvider).value?.themeMode ?? ThemeMode.system;
    final installed = ref.watch(whatsAppInstalledProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.settingsTheme, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            key: const Key('themePicker'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
            ],
            selected: {mode},
            onSelectionChanged: (v) =>
                ref.read(settingsProvider.notifier).setThemeMode(v.first),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: WhatsAppGuide(whatsAppInstalled: installed),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.auto_stories_outlined),
            title: Text(l10n.settingsIntro),
            onTap: () => context.push('/onboarding'),
          ),
          ListTile(
            key: const Key('licenses'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.settingsLicenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Stikazo',
              applicationIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: StikazoMark(size: 56),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: MoreAppsSection(),
            ),
          ),
          const SizedBox(height: 32),
          const Center(child: StikazoMark(size: 56)),
          const SizedBox(height: 8),
          Text(
            l10n.settingsAbout,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
