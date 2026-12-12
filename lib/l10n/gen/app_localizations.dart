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

  /// No description provided for @packNeedMore.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp pide al menos {min} stickers por pack. Te faltan {missing}.'**
  String packNeedMore(int min, int missing);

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
  /// **'Crea al menos 3 stickers: se agrupan solos en un pack (los animados y los de imagen van en packs distintos).'**
  String get guideIos1;

  /// No description provided for @guideIos2.
  ///
  /// In es, this message translates to:
  /// **'En «Packs», abre el pack y toca «Agregar a WhatsApp».'**
  String get guideIos2;

  /// No description provided for @guideIos3.
  ///
  /// In es, this message translates to:
  /// **'En un chat, toca el sticker: suena.'**
  String get guideIos3;

  /// No description provided for @guideAndroid1.
  ///
  /// In es, this message translates to:
  /// **'Crea al menos 3 stickers: se agrupan solos en un pack (los animados y los de imagen van en packs distintos).'**
  String get guideAndroid1;

  /// No description provided for @guideAndroid2.
  ///
  /// In es, this message translates to:
  /// **'En «Packs», abre el pack y toca «Agregar a WhatsApp».'**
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

  /// No description provided for @navStickers.
  ///
  /// In es, this message translates to:
  /// **'Stickers'**
  String get navStickers;

  /// No description provided for @navPacks.
  ///
  /// In es, this message translates to:
  /// **'Packs'**
  String get navPacks;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @createTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear sticker'**
  String get createTitle;

  /// No description provided for @createPhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get createPhoto;

  /// No description provided for @createPhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Toma una foto'**
  String get createPhotoHint;

  /// No description provided for @createText.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get createText;

  /// No description provided for @createTextHint.
  ///
  /// In es, this message translates to:
  /// **'Solo letras, con fondo de color'**
  String get createTextHint;

  /// No description provided for @textBackgroundTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un fondo'**
  String get textBackgroundTitle;

  /// No description provided for @textBackgroundTransparent.
  ///
  /// In es, this message translates to:
  /// **'Transparente'**
  String get textBackgroundTransparent;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu colección está vacía'**
  String get homeEmptyTitle;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @filterSound.
  ///
  /// In es, this message translates to:
  /// **'Con sonido'**
  String get filterSound;

  /// No description provided for @filterAnimated.
  ///
  /// In es, this message translates to:
  /// **'Animados'**
  String get filterAnimated;

  /// No description provided for @filterStatic.
  ///
  /// In es, this message translates to:
  /// **'Estáticos'**
  String get filterStatic;

  /// No description provided for @filterEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay stickers con este filtro.'**
  String get filterEmpty;

  /// No description provided for @selectionCount.
  ///
  /// In es, this message translates to:
  /// **'{count} seleccionados'**
  String selectionCount(int count);

  /// No description provided for @selectionDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get selectionDelete;

  /// No description provided for @selectionAddToPack.
  ///
  /// In es, this message translates to:
  /// **'Agregar a pack'**
  String get selectionAddToPack;

  /// No description provided for @selectionShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get selectionShare;

  /// No description provided for @selectionClear.
  ///
  /// In es, this message translates to:
  /// **'Cancelar selección'**
  String get selectionClear;

  /// No description provided for @deleteManyConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar {count} stickers? No se puede deshacer.'**
  String deleteManyConfirm(int count);

  /// No description provided for @editorText.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get editorText;

  /// No description provided for @editorTextHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe algo (opcional)'**
  String get editorTextHint;

  /// No description provided for @editorTextColor.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get editorTextColor;

  /// No description provided for @editorTextPosition.
  ///
  /// In es, this message translates to:
  /// **'Posición'**
  String get editorTextPosition;

  /// No description provided for @positionTop.
  ///
  /// In es, this message translates to:
  /// **'Arriba'**
  String get positionTop;

  /// No description provided for @positionCenter.
  ///
  /// In es, this message translates to:
  /// **'Centro'**
  String get positionCenter;

  /// No description provided for @positionBottom.
  ///
  /// In es, this message translates to:
  /// **'Abajo'**
  String get positionBottom;

  /// No description provided for @editorTextSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get editorTextSize;

  /// No description provided for @packsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes packs. Crea uno y agrega tus stickers.'**
  String get packsEmpty;

  /// No description provided for @packsNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo pack'**
  String get packsNew;

  /// No description provided for @packNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del pack'**
  String get packNameLabel;

  /// No description provided for @packTypeAnimated.
  ///
  /// In es, this message translates to:
  /// **'Animado'**
  String get packTypeAnimated;

  /// No description provided for @packTypeStatic.
  ///
  /// In es, this message translates to:
  /// **'Estático'**
  String get packTypeStatic;

  /// No description provided for @packTypeHint.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp no mezcla stickers animados y estáticos en un mismo pack.'**
  String get packTypeHint;

  /// No description provided for @packCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get packCreate;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @packRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get packRename;

  /// No description provided for @packDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar pack'**
  String get packDelete;

  /// No description provided for @packDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el pack «{name}»? Los stickers se quedan en tu colección.'**
  String packDeleteConfirm(String name);

  /// No description provided for @packStickerCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sticker} other{{count} stickers}}'**
  String packStickerCount(int count);

  /// No description provided for @packReady.
  ///
  /// In es, this message translates to:
  /// **'Listo para WhatsApp'**
  String get packReady;

  /// No description provided for @packFull.
  ///
  /// In es, this message translates to:
  /// **'Pack lleno (máximo {max})'**
  String packFull(int max);

  /// No description provided for @packAddStickers.
  ///
  /// In es, this message translates to:
  /// **'Agregar stickers'**
  String get packAddStickers;

  /// No description provided for @packAddToWhatsApp.
  ///
  /// In es, this message translates to:
  /// **'Agregar a WhatsApp'**
  String get packAddToWhatsApp;

  /// No description provided for @packSetCover.
  ///
  /// In es, this message translates to:
  /// **'Usar como portada'**
  String get packSetCover;

  /// No description provided for @packRemoveSticker.
  ///
  /// In es, this message translates to:
  /// **'Quitar del pack'**
  String get packRemoveSticker;

  /// No description provided for @packEmptyDetail.
  ///
  /// In es, this message translates to:
  /// **'Este pack está vacío. Agrega stickers de tu colección.'**
  String get packEmptyDetail;

  /// No description provided for @packPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige stickers'**
  String get packPickerTitle;

  /// No description provided for @packPickerNone.
  ///
  /// In es, this message translates to:
  /// **'No tienes stickers compatibles con este pack.'**
  String get packPickerNone;

  /// No description provided for @packPickerAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar ({count})'**
  String packPickerAdd(int count);

  /// No description provided for @addToPackTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar a pack'**
  String get addToPackTitle;

  /// No description provided for @addToPackDone.
  ///
  /// In es, this message translates to:
  /// **'Agregado a «{name}».'**
  String addToPackDone(String name);

  /// No description provided for @addToPackIncompatible.
  ///
  /// In es, this message translates to:
  /// **'Ninguno de estos stickers entra en ese pack.'**
  String get addToPackIncompatible;

  /// No description provided for @creationInPacks.
  ///
  /// In es, this message translates to:
  /// **'En tus packs'**
  String get creationInPacks;

  /// No description provided for @creationNotInPacks.
  ///
  /// In es, this message translates to:
  /// **'Todavía no está en ningún pack.'**
  String get creationNotInPacks;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsIntro.
  ///
  /// In es, this message translates to:
  /// **'Ver la introducción'**
  String get settingsIntro;

  /// No description provided for @settingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Stickers con sonido, hechos en tu teléfono. Tus stickers nunca salen del dispositivo.'**
  String get settingsAbout;

  /// No description provided for @onboarding1Title.
  ///
  /// In es, this message translates to:
  /// **'Crea stickers en segundos'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In es, this message translates to:
  /// **'Usa un video, un GIF, una foto o solo texto.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In es, this message translates to:
  /// **'Ponles sonido'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In es, this message translates to:
  /// **'Audio original, una canción o tu voz. Suenan al tocarlos en WhatsApp.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In es, this message translates to:
  /// **'Arma tus packs'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In es, this message translates to:
  /// **'Agrupa tus stickers y agrégalos a WhatsApp con un toque.'**
  String get onboarding3Body;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboardingStart;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get onboardingSkip;

  /// No description provided for @moreAppsTitle.
  ///
  /// In es, this message translates to:
  /// **'Más del desarrollador'**
  String get moreAppsTitle;

  /// No description provided for @moreAppsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Otras apps de cry.code'**
  String get moreAppsSubtitle;

  /// No description provided for @moreAppsAllPlay.
  ///
  /// In es, this message translates to:
  /// **'Ver todas en Google Play'**
  String get moreAppsAllPlay;

  /// No description provided for @moreAppsAllAppStore.
  ///
  /// In es, this message translates to:
  /// **'Ver todas en el App Store'**
  String get moreAppsAllAppStore;

  /// No description provided for @moreAppsError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar la lista. Revisa tu conexión.'**
  String get moreAppsError;

  /// No description provided for @moreAppsRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get moreAppsRetry;

  /// No description provided for @settingsLicenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias de código abierto'**
  String get settingsLicenses;

  /// No description provided for @creationNoMp4.
  ///
  /// In es, this message translates to:
  /// **'Tu teléfono no pudo crear el video, así que este sticker no se puede guardar ni compartir como video. Igual funciona en tu pack de WhatsApp.'**
  String get creationNoMp4;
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
