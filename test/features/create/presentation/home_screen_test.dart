import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/core/ffmpeg/media_probe.dart';
import 'package:stikazo/features/create/presentation/home_screen.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';

import '../../../helpers/app_harness.dart';

class _MockPicker extends Mock implements ImagePicker;

class _FakeProbe implements MediaProbe {
  @override
  Future<SourceMedia> probe(String path) async =>
      SourceMedia(path: path, kind: MediaKind.image, width: 300, height: 200);

  @override
  Future<Duration> audioDuration(String path) async => Duration.zero;
}

void main() {
  testWidgets(
    'al abrir el editor se quita "Preparando el archivo…" (bug iPhone)',
    (tester) async {
      final picker = _MockPicker();
      when(picker.pickMedia)
          .thenAnswer((_) async => XFile('test/fixtures/image.png'));
      final pushed = <String, Object?>{};

      await pumpWithRouter(
        tester,
        initial: HomeScreen(picker: picker),
        pushed: pushed,
        overrides: [
          creationsProvider.overrideWith((ref) async => const []),
          whatsAppInstalledProvider.overrideWith((ref) async => true),
          mediaProbeProvider.overrideWithValue(_FakeProbe()),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('createFab')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Galería'));
      await tester.pumpAndSettle();

      expect(find.text('editor-route'), findsOneWidget);
      expect(pushed['editor'], isA<SourceMedia>());
      // La pantalla de inicio sigue debajo: su capa de carga no debe quedar.
      expect(
        find.text('Preparando el archivo…', skipOffstage: false),
        findsNothing,
      );
    },
  );
}
