import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/features/audio/domain/audio_selection.dart';
import 'package:stikazo/features/editor/domain/source_media.dart';
import 'package:stikazo/features/editor/domain/sticker_project.dart';
import 'package:stikazo/features/editor/presentation/editor_screen.dart';

import '../../../helpers/app_harness.dart';

const _image = SourceMedia(
  path: 'test/fixtures/image.png',
  kind: MediaKind.image,
  width: 300,
  height: 200,
);

void main() {
  testWidgets('imagen: sin "Original", sin inicio, crea el proyecto', (
    tester,
  ) async {
    final pushed = <String, Object?>{};
    await pumpWithRouter(
      tester,
      initial: const EditorScreen(media: _image),
      pushed: pushed,
    );
    await tester.pump();

    expect(find.text('Editar sticker'), findsOneWidget);
    expect(find.text('Original'), findsNothing);
    expect(find.text('Sin audio'), findsOneWidget);
    expect(find.byKey(const Key('startSlider')), findsNothing);

    await tester.tap(find.text('10 s'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('createSticker')));
    await tester.pumpAndSettle();

    final project = pushed['export']! as StickerProject;
    expect(project.trim.length, const Duration(seconds: 10));
    expect(project.crop.size, 200);
    expect(project.audio.type, AudioSourceType.none);
  });

  testWidgets('elegir "Archivo" sin archivo deshabilita "Crear"', (
    tester,
  ) async {
    await pumpWithRouter(tester, initial: const EditorScreen(media: _image));
    await tester.pump();

    await tester.tap(find.text('Archivo'));
    await tester.pump();
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('createSticker')),
    );
    expect(button.onPressed, isNull);
    expect(find.text('Elegir audio'), findsOneWidget);
  });
}
