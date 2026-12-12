import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stikazo/app/providers.dart';
import 'package:stikazo/app/router.dart';
import 'package:stikazo/app/theme.dart';
import 'package:stikazo/l10n/gen/app_localizations.dart';

class StikazoApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode:
          ref.watch(settingsProvider).value?.themeMode ?? ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
