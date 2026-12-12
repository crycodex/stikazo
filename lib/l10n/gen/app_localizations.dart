import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Stikazo'**
  String get appTitle;

  /// No description provided for @homeHeadline.
  ///
  /// In es, this message translates to:
  /// **'Crea stickers con sonido para WhatsApp'**
  String get homeHeadline;

  /// No description provided for @homeFromGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get homeFromGallery;

  /// No description provided for @homeFromGalleryHint.
  ///
  /// In es, this message translates to:
  /// **'Imagen, GIF o video'**
  String get homeFromGalleryHint;

  /// No description provided for @homeFromCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get homeFromCamera;

  /// No description provided for @homeFromCameraHint.
  ///
  /// In es, this message translates to:
  /// **'Graba un video'**
  String get homeFromCameraHint;

  /// No description provided for @homeMyCreations.
  ///
  /// In es, this message translates to:
  /// **'Mis creaciones'**
  String get homeMyCreations;

  /// No description provided for @homeNoCreations.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes stickers. Crea el primero.'**
  String get homeNoCreations;

  /// No description provided for @homeHowTo.
  ///
  /// In es, this message translates to:
  /// **'Cómo usarlo en WhatsApp'**
  String get homeHowTo;

  /// No description provided for @loadingMedia.
  ///
  /// In es, this message translates to:
  /// **'Preparando el archivo…'**
  String get loadingMedia;

  /// No description provided for @editorTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar sticker'**
  String get editorTitle;

  /// No description provided for @editorFrameHint.
  ///
  /// In es, this message translates to:
  /// **'Pellizca para hacer zoom y arrastra para encuadrar'**
  String get editorFrameHint;

  /// No description provided for @editorDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get editorDuration;

  /// No description provided for @editorSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s'**
  String editorSeconds(int seconds);

  /// No description provided for @editorStart.
  ///
  /// In es, this message translates to:
  /// **'Inicio: {time}'**
  String editorStart(String time);

  /// No description provided for @editorAudio.
  ///
  /// In es, this message translates to:
  /// **'Audio'**
  String get editorAudio;

  /// No description provided for @audioOriginal.
  ///
  /// In es, this message translates to:
  /// **'Original'**
  String get audioOriginal;

  /// No description provided for @audioFile.
  ///
  /// In es, this message translates to:
  /// **'Archivo'**
  String get audioFile;

  /// No description provided for @audioMic.
  ///
  /// In es, this message translates to:
  /// **'Micrófono'**
  String get audioMic;

  /// No description provided for @audioNone.
  ///
  /// In es, this message translates to:
  /// **'Sin audio'**
  String get audioNone;

  /// No description provided for @audioPickFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir audio'**
  String get audioPickFile;

  /// No description provided for @audioRecord.
  ///
  /// In es, this message translates to:
  /// **'Grabar'**
  String get audioRecord;

  /// No description provided for @audioStop.
  ///
  /// In es, this message translates to:
  /// **'Detener'**
  String get audioStop;

  /// No description provided for @audioRecording.
  ///
  /// In es, this message translates to:
  /// **'Grabando… {seconds} s / {max} s'**
  String audioRecording(int seconds, int max);

  /// No description provided for @audioReRecord.
  ///
  /// In es, this message translates to:
  /// **'Volver a grabar'**
  String get audioReRecord;

  /// No description provided for @audioFragmentStart.
  ///
  /// In es, this message translates to:
  /// **'El audio empieza en: {time}'**
  String audioFragmentStart(String time);

  /// No description provided for @audioOffset.
  ///
  /// In es, this message translates to:
  /// **'Sincronía: {ms} ms'**
  String audioOffset(int ms);

  /// No description provided for @audioOffsetHint.
  ///
  /// In es, this message translates to:
  /// **'Positivo: el sonido llega más tarde'**
  String get audioOffsetHint;

  /// No description provided for @editorCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear sticker'**
  String get editorCreate;

  /// No description provided for @exportTitle.
  ///
  /// In es, this message translates to:
  /// **'Creando tu sticker'**
  String get exportTitle;

  /// No description provided for @exportStageVideo.
  ///
  /// In es, this message translates to:
  /// **'Video con sonido (MP4)'**
  String get exportStageVideo;

  /// No description provided for @exportStageSticker.
  ///
  /// In es, this message translates to:
  /// **'Sticker sin sonido (WebP)'**
  String get exportStageSticker;

  /// No description provided for @exportStageTray.
  ///
  /// In es, this message translates to:
  /// **'Últimos detalles'**
  String get exportStageTray;

  /// No description provided for @exportCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get exportCancel;

  /// No description provided for @exportBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get exportBack;

  /// No description provided for @creationTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu sticker'**
  String get creationTitle;

  /// No description provided for @creationSaveToGallery.
  ///
  /// In es, this message translates to:
  /// **'Guardar en galería'**
  String get creationSaveToGallery;

  /// No description provided for @creationSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado en la galería.'**
  String get creationSaved;

  /// No description provided for @creationShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get creationShare;

  /// No description provided for @creationOpenWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'Abrir WhatsApp'**
  String get creationOpenWhatsApp;

  /// No description provided for @creationDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get creationDelete;

  /// No description provided for @creationDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este sticker? No se puede deshacer.'**
  String get creationDeleteConfirm;

  /// No description provided for @creationDeleteYes.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get creationDeleteYes;

  /// No description provided for @creationDeleteNo.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get creationDeleteNo;

  /// No description provided for @creationWebpReduced.
  ///
  /// In es, this message translates to:
  /// **'Para que el sticker sin sonido pese menos de 500 KB bajamos: {steps}.'**
  String creationWebpReduced(String steps);

  /// No description provided for @reductionFps.
  ///
  /// In es, this message translates to:
  /// **'fotogramas por segundo'**
  String get reductionFps;

  /// No description provided for @reductionQuality.
  ///
  /// In es, this message translates to:
  /// **'calidad'**
  String get reductionQuality;

  /// No description provided for @reductionDuration.
  ///
  /// In es, this message translates to:
  /// **'duración'**
  String get reductionDuration;

  /// No description provided for @creationSoftwareEncoder.
  ///
  /// In es, this message translates to:
  /// **'Tu teléfono no aceptó el codificador rápido; usamos uno más lento.'**
  String get creationSoftwareEncoder;

  /// No description provided for @packTitle.
  ///
  /// In es, this message translates to:
  /// **'Pack de WhatsApp con sonido'**
  String get packTitle;

  /// No description provided for @packBody.
  ///
  /// In es, this message translates to:
  /// **'Tus stickers suenan al tocarlos en WhatsApp 2.26.48 o superior. En versiones anteriores llegan sin sonido.'**
  String get packBody;

  /// No description provided for @packAnimatedCount.
  ///
  /// In es, this message translates to:
  /// **'Animados: {count}'**
  String packAnimatedCount(int count);

  /// No description provided for @packStaticCount.
  ///
  /// In es, this message translates to:
  /// **'Estáticos: {count}'**
  String packStaticCount(int count);

  /// No description provided for @packNeedMore.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp pide al menos {min} stickers por pack. Te faltan {missing}.'**
  String packNeedMore(int min, int missing);

  /// No description provided for @packSendAnimated.
  ///
  /// In es, this message translates to:
  /// **'Enviar pack animado'**
  String get packSendAnimated;

  /// No description provided for @packSendStatic.
  ///
  /// In es, this message translates to:
  /// **'Enviar pack estático'**
  String get packSendStatic;

  /// No description provided for @packSent.
  ///
  /// In es, this message translates to:
  /// **'Listo. Revisa WhatsApp para confirmar el pack.'**
  String get packSent;

  /// No description provided for @creationNoWebp.
  ///
  /// In es, this message translates to:
  /// **'Este sticker no cupo en 500 KB, así que no entra en el pack sin sonido. El MP4 sí está listo.'**
  String get creationNoWebp;

  /// No description provided for @guideTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo usarlo en WhatsApp'**
  String get guideTitle;

  /// No description provided for @guideIntro.
  ///
  /// In es, this message translates to:
  /// **'La forma más simple: envía tus stickers como pack. Suenan al tocarlos.'**
  String get guideIntro;

  /// No description provided for @guideIos1.
  ///
  /// In es, this message translates to:
  /// **'Crea al menos 3 stickers (los animados van en un pack y los de imagen en otro).'**
  String get guideIos1;

  /// No description provided for @guideIos2.
  ///
  /// In es, this message translates to:
  /// **'Toca «Enviar pack animado» y confirma en WhatsApp.'**
  String get guideIos2;

  /// No description provided for @guideIos3.
  ///
  /// In es, this message translates to:
  /// **'En un chat, toca el sticker: suena.'**
  String get guideIos3;

  /// No description provided for @guideAndroid1.
  ///
  /// In es, this message translates to:
  /// **'Crea al menos 3 stickers (los animados van en un pack y los de imagen en otro).'**
  String get guideAndroid1;

  /// No description provided for @guideAndroid2.
  ///
  /// In es, this message translates to:
  /// **'Toca «Enviar pack animado» y confirma en WhatsApp.'**
  String get guideAndroid2;

  /// No description provided for @guideAndroid3.
  ///
  /// In es, this message translates to:
  /// **'En un chat, toca el sticker: suena.'**
  String get guideAndroid3;

  /// No description provided for @guideNoFeature.
  ///
  /// In es, this message translates to:
  /// **'¿Llegan sin sonido? Actualiza WhatsApp a la versión 2.26.48 o superior y vuelve a enviar el pack.'**
  String get guideNoFeature;

  /// No description provided for @guideWhatsAppMissing.
  ///
  /// In es, this message translates to:
  /// **'No encontramos WhatsApp en este teléfono.'**
  String get guideWhatsAppMissing;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos permiso para continuar. Puedes darlo en Ajustes.'**
  String get errorPermissionDenied;

  /// No description provided for @errorFileTooLong.
  ///
  /// In es, this message translates to:
  /// **'El archivo es demasiado largo. Elige uno más corto.'**
  String get errorFileTooLong;

  /// No description provided for @errorUnsupportedCodec.
  ///
  /// In es, this message translates to:
  /// **'No podemos leer este archivo. Prueba con otro formato.'**
  String get errorUnsupportedCodec;

  /// No description provided for @errorWhatsAppMissing.
  ///
  /// In es, this message translates to:
  /// **'No encontramos WhatsApp en este teléfono.'**
  String get errorWhatsAppMissing;

  /// No description provided for @errorEncoding.
  ///
  /// In es, this message translates to:
  /// **'No pudimos crear el video en este teléfono. Prueba con otro archivo.'**
  String get errorEncoding;

  /// No description provided for @errorPack.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp no aceptó el pack. Inténtalo de nuevo.'**
  String get errorPack;

  /// No description provided for @errorUnknown.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtalo de nuevo.'**
  String get errorUnknown;

  /// No description provided for @errorPackNotEnough.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp pide al menos 3 stickers válidos por pack.'**
  String get errorPackNotEnough;

  /// No description provided for @errorPackAlreadyAdded.
  ///
  /// In es, this message translates to:
  /// **'Este pack ya está en tu WhatsApp. Crea un sticker nuevo para enviar uno actualizado.'**
  String get errorPackAlreadyAdded;

  /// No description provided for @errorPackCancelled.
  ///
  /// In es, this message translates to:
  /// **'No se agregó el pack.'**
  String get errorPackCancelled;

  /// No description provided for @errorPackInvalid.
  ///
  /// In es, this message translates to:
  /// **'Uno de los stickers o su sonido no cumple los límites de WhatsApp. Bórralo y vuelve a intentar.'**
  String get errorPackInvalid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
