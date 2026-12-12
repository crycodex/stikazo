import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/features/settings/domain/developer_app.dart';
import 'package:stikazo/features/settings/presentation/more_apps_section.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

Future<void> pump(
  WidgetTester tester, {
  required bool iOS,
  required Future<List<DeveloperApp>> Function() apps,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      isIOSProvider.overrideWithValue(iOS),
      developerAppsProvider.overrideWith((ref) => apps()),
    ],
    child: const MaterialApp(
      locale: Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: MoreAppsSection()),
    ),
  ),
);

void main() {
  testWidgets('Android: lista las apps y el botón a Google Play', (
    tester,
  ) async {
    await pump(
      tester,
      iOS: false,
      apps: () async => const [
        DeveloperApp(
          id: 'com.crycode.scopeit',
          name: 'Scope it',
          storeUrl: 'https://play.google.com/store/apps/details?id=x',
        ),
        DeveloperApp(id: 'b', name: 'SwapMe', storeUrl: 'https://x'),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Más del desarrollador'), findsOneWidget);
    expect(find.text('Scope it'), findsOneWidget);
    expect(find.text('SwapMe'), findsOneWidget);
    expect(find.text('Ver todas en Google Play'), findsOneWidget);
  });

  testWidgets('iOS sin conexión: aviso, reintentar y botón al App Store', (
    tester,
  ) async {
    await pump(
      tester,
      iOS: true,
      apps: () async => throw const SocketExceptionStub(),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No pudimos cargar la lista. Revisa tu conexión.'),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Ver todas en el App Store'), findsOneWidget);
  });
}

class SocketExceptionStub implements Exception {
  const new();
}
