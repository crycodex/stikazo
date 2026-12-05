import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stikazo/app/app.dart';

void main() {
  testWidgets('la app arranca en español', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StikazoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Stikazo'), findsOneWidget);
    expect(
      find.text('Crea stickers con sonido para WhatsApp.'),
      findsOneWidget,
    );
  });
}
