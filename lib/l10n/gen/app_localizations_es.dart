// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Stikazo';

  @override
  String get homePlaceholder => 'Crea stickers con sonido para WhatsApp.';

  @override
  String get errorPermissionDenied =>
      'Necesitamos permiso para continuar. Puedes darlo en Ajustes.';

  @override
  String get errorFileTooLong =>
      'El archivo es demasiado largo. Elige uno más corto.';

  @override
  String get errorUnsupportedCodec =>
      'No podemos leer este archivo. Prueba con otro formato.';

  @override
  String get errorWhatsAppMissing =>
      'No encontramos WhatsApp en este teléfono.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';
}
