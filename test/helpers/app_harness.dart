import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

/// Monta [initial] en un GoRouter mínimo con las rutas de la app falseadas.
Future<void> pumpWithRouter(
  WidgetTester tester, {
  required Widget initial,
  List<Override> overrides = const [],
  Map<String, Object?>? pushed,
}) async {
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('home')),
      GoRoute(path: '/start', builder: (_, _) => initial),
      GoRoute(
        path: '/editor',
        builder: (_, state) {
          pushed?['editor'] = state.extra;
          return const Text('editor-route');
        },
      ),
      GoRoute(
        path: '/export',
        builder: (_, state) {
          pushed?['export'] = state.extra;
          return const Text('export-route');
        },
      ),
      GoRoute(
        path: '/creation/:id',
        builder: (_, state) {
          pushed?['creation'] = state.pathParameters['id'];
          return const Text('creation-route');
        },
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}
