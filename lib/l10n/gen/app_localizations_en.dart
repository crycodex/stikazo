// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Stikazo';

  @override
  String get homePlaceholder => 'Create WhatsApp stickers with sound.';

  @override
  String get errorPermissionDenied =>
      'We need permission to continue. You can grant it in Settings.';

  @override
  String get errorFileTooLong => 'This file is too long. Choose a shorter one.';

  @override
  String get errorUnsupportedCodec =>
      'We can\'t read this file. Try another format.';

  @override
  String get errorWhatsAppMissing =>
      'We couldn\'t find WhatsApp on this phone.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';
}
