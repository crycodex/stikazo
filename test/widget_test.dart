import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/app/app.dart';
import 'package:stikazo/app/providers.dart';

void main() {
  testWidgets('la app arranca en español con el inicio vacío', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          creationsProvider.overrideWith((ref) async => const []),
          whatsAppInstalledProvider.overrideWith((ref) async => false),
        ],
        child: const StikazoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stikazo'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);
    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Mis creaciones'), findsOneWidget);
    expect(
      find.text('Todavía no tienes stickers. Crea el primero.'),
      findsOneWidget,
    );
  });
}
