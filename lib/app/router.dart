import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/create/presentation/home_screen.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/presentation/editor_screen.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/export/presentation/creation_screen.dart';
import 'package:stikazo/features/export/presentation/export_screen.dart';
import 'package:stikazo/features/onboarding/presentation/onboarding_screen.dart';
import 'package:stikazo/features/packs/presentation/pack_detail_screen.dart';
import 'package:stikazo/features/packs/presentation/packs_screen.dart';
import 'package:stikazo/features/settings/presentation/settings_screen.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Vuelve a evaluar el redirect cuando cargan o cambian los ajustes.
  final refresh = ValueNotifier(0);
  ref
    ..listen(settingsProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final settings = ref.read(settingsProvider).value;
      if (settings == null || settings.onboardingSeen) return null;
      return state.matchedLocation == '/onboarding' ? null : '/onboarding';
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/packs', builder: (_, _) => const PacksScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/editor',
        builder: (context, state) => switch (state.extra) {
          final TextStickerSource text => EditorScreen(
            media: text.media,
            textFirst: true,
          ),
          final extra => EditorScreen(media: extra! as SourceMedia),
        },
      ),
      GoRoute(
        path: '/export',
        builder: (context, state) =>
            ExportScreen(project: state.extra! as StickerProject),
      ),
      GoRoute(
        path: '/creation/:id',
        builder: (context, state) => CreationScreen(
          id: state.pathParameters['id']!,
          result: state.extra is ExportResult
              ? state.extra! as ExportResult
              : null,
        ),
      ),
      GoRoute(
        path: '/pack/:id',
        builder: (context, state) =>
            PackDetailScreen(packId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Barra inferior con las tres pestañas, al estilo de WhatsApp.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            key: const Key('tab-stickers'),
            icon: const Icon(Icons.emoji_emotions_outlined),
            selectedIcon: const Icon(Icons.emoji_emotions),
            label: l10n.navStickers,
          ),
          NavigationDestination(
            key: const Key('tab-packs'),
            icon: const Icon(Icons.collections_bookmark_outlined),
            selectedIcon: const Icon(Icons.collections_bookmark),
            label: l10n.navPacks,
          ),
          NavigationDestination(
            key: const Key('tab-settings'),
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
