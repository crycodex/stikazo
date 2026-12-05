import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stikazo/features/create/presentation/home_screen.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/presentation/editor_screen.dart';
import 'package:stikazo/features/export/data/sticker_exporter.dart';
import 'package:stikazo/features/export/presentation/creation_screen.dart';
import 'package:stikazo/features/export/presentation/export_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/editor',
        builder: (context, state) =>
            EditorScreen(media: state.extra! as SourceMedia),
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
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
