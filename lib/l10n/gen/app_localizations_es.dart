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
  String get homeHeadline => 'Crea stickers con sonido para WhatsApp';

  @override
  String get homeFromGallery => 'Galería';

  @override
  String get homeFromGalleryHint => 'Imagen, GIF o video';

  @override
  String get homeFromCamera => 'Cámara';

  @override
  String get homeFromCameraHint => 'Graba un video';

  @override
  String get homeMyCreations => 'Mis creaciones';

  @override
  String get homeNoCreations => 'Todavía no tienes stickers. Crea el primero.';

  @override
  String get homeHowTo => 'Cómo usarlo en WhatsApp';

  @override
  String get loadingMedia => 'Preparando el archivo…';

  @override
  String get editorTitle => 'Editar sticker';

  @override
  String get editorFrameHint =>
      'Pellizca para hacer zoom y arrastra para encuadrar';

  @override
  String get editorDuration => 'Duración';

  @override
  String editorSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String editorStart(String time) {
    return 'Inicio: $time';
  }

  @override
  String get editorAudio => 'Audio';

  @override
  String get audioOriginal => 'Original';

  @override
  String get audioFile => 'Archivo';

  @override
  String get audioMic => 'Micrófono';

  @override
  String get audioNone => 'Sin audio';

  @override
  String get audioPickFile => 'Elegir audio';

  @override
  String get audioRecord => 'Grabar';

  @override
  String get audioStop => 'Detener';

  @override
  String audioRecording(int seconds, int max) {
    return 'Grabando… $seconds s / $max s';
  }

  @override
  String get audioReRecord => 'Volver a grabar';

  @override
  String audioFragmentStart(String time) {
    return 'El audio empieza en: $time';
  }

  @override
  String audioOffset(int ms) {
    return 'Sincronía: $ms ms';
  }

  @override
  String get audioOffsetHint => 'Positivo: el sonido llega más tarde';

  @override
  String get editorCreate => 'Crear sticker';

  @override
  String get exportTitle => 'Creando tu sticker';

  @override
  String get exportStageVideo => 'Video con sonido (MP4)';

  @override
  String get exportStageSticker => 'Sticker sin sonido (WebP)';

  @override
  String get exportStageTray => 'Últimos detalles';

  @override
  String get exportCancel => 'Cancelar';

  @override
  String get exportBack => 'Volver';

  @override
  String get creationTitle => 'Tu sticker';

  @override
  String get creationSaveToGallery => 'Guardar en galería';

  @override
  String get creationSaved => 'Guardado en la galería.';

  @override
  String get creationShare => 'Compartir';

  @override
  String get creationOpenWhatsApp => 'Abrir WhatsApp';

  @override
  String get creationDelete => 'Borrar';

  @override
  String get creationDeleteConfirm =>
      '¿Borrar este sticker? No se puede deshacer.';

  @override
  String get creationDeleteYes => 'Borrar';

  @override
  String get creationDeleteNo => 'Cancelar';

  @override
  String creationWebpReduced(String steps) {
    return 'Para que el sticker sin sonido pese menos de 500 KB bajamos: $steps.';
  }

  @override
  String get reductionFps => 'fotogramas por segundo';

  @override
  String get reductionQuality => 'calidad';

  @override
  String get reductionDuration => 'duración';

  @override
  String get packTitle => 'Pack de WhatsApp con sonido';

  @override
  String get packBody =>
      'Tus stickers suenan al tocarlos en WhatsApp 2.26.48 o superior. En versiones anteriores llegan sin sonido.';

  @override
  String packNeedMore(int min, int missing) {
    return 'WhatsApp pide al menos $min stickers por pack. Te faltan $missing.';
  }

  @override
  String get packSent => 'Listo. Revisa WhatsApp para confirmar el pack.';

  @override
  String get creationNoWebp =>
      'Este sticker no cupo en 500 KB, así que no entra en el pack sin sonido. El MP4 sí está listo.';

  @override
  String get guideTitle => 'Cómo usarlo en WhatsApp';

  @override
  String get guideIntro =>
      'La forma más simple: envía tus stickers como pack. Suenan al tocarlos.';

  @override
  String get guideIos1 =>
      'Crea al menos 3 stickers: se agrupan solos en un pack (los animados y los de imagen van en packs distintos).';

  @override
  String get guideIos2 =>
      'En «Packs», abre el pack y toca «Agregar a WhatsApp».';

  @override
  String get guideIos3 => 'En un chat, toca el sticker: suena.';

  @override
  String get guideAndroid1 =>
      'Crea al menos 3 stickers: se agrupan solos en un pack (los animados y los de imagen van en packs distintos).';

  @override
  String get guideAndroid2 =>
      'En «Packs», abre el pack y toca «Agregar a WhatsApp».';

  @override
  String get guideAndroid3 => 'En un chat, toca el sticker: suena.';

  @override
  String get guideNoFeature =>
      '¿Llegan sin sonido? Actualiza WhatsApp a la versión 2.26.48 o superior y vuelve a enviar el pack.';

  @override
  String get guideWhatsAppMissing =>
      'No encontramos WhatsApp en este teléfono.';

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
  String get errorEncoding =>
      'No pudimos crear el video en este teléfono. Prueba con otro archivo.';

  @override
  String get errorPack => 'WhatsApp no aceptó el pack. Inténtalo de nuevo.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get errorPackNotEnough =>
      'WhatsApp pide al menos 3 stickers válidos por pack.';

  @override
  String get errorPackAlreadyAdded =>
      'Este pack ya está en tu WhatsApp. Crea un sticker nuevo para enviar uno actualizado.';

  @override
  String get errorPackCancelled => 'No se agregó el pack.';

  @override
  String get errorPackInvalid =>
      'Uno de los stickers o su sonido no cumple los límites de WhatsApp. Bórralo y vuelve a intentar.';

  @override
  String get navStickers => 'Stickers';

  @override
  String get navPacks => 'Packs';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get createTitle => 'Crear sticker';

  @override
  String get createPhoto => 'Foto';

  @override
  String get createPhotoHint => 'Toma una foto';

  @override
  String get createText => 'Texto';

  @override
  String get createTextHint => 'Solo letras, con fondo de color';

  @override
  String get textBackgroundTitle => 'Elige un fondo';

  @override
  String get textBackgroundTransparent => 'Transparente';

  @override
  String get homeEmptyTitle => 'Tu colección está vacía';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterSound => 'Con sonido';

  @override
  String get filterAnimated => 'Animados';

  @override
  String get filterStatic => 'Estáticos';

  @override
  String get filterEmpty => 'No hay stickers con este filtro.';

  @override
  String selectionCount(int count) {
    return '$count seleccionados';
  }

  @override
  String get selectionDelete => 'Borrar';

  @override
  String get selectionAddToPack => 'Agregar a pack';

  @override
  String get selectionShare => 'Compartir';

  @override
  String get selectionClear => 'Cancelar selección';

  @override
  String deleteManyConfirm(int count) {
    return '¿Borrar $count stickers? No se puede deshacer.';
  }

  @override
  String get editorText => 'Texto';

  @override
  String get editorTextHint => 'Escribe algo (opcional)';

  @override
  String get editorTextColor => 'Color';

  @override
  String get editorTextPosition => 'Posición';

  @override
  String get positionTop => 'Arriba';

  @override
  String get positionCenter => 'Centro';

  @override
  String get positionBottom => 'Abajo';

  @override
  String get editorTextSize => 'Tamaño';

  @override
  String get packsEmpty =>
      'Aún no tienes packs. Crea uno y agrega tus stickers.';

  @override
  String get packsNew => 'Nuevo pack';

  @override
  String get packNameLabel => 'Nombre del pack';

  @override
  String get packTypeAnimated => 'Animado';

  @override
  String get packTypeStatic => 'Estático';

  @override
  String get packTypeHint =>
      'WhatsApp no mezcla stickers animados y estáticos en un mismo pack.';

  @override
  String get packCreate => 'Crear';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get packRename => 'Renombrar';

  @override
  String get packDelete => 'Borrar pack';

  @override
  String packDeleteConfirm(String name) {
    return '¿Borrar el pack «$name»? Los stickers se quedan en tu colección.';
  }

  @override
  String packStickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stickers',
      one: '1 sticker',
    );
    return '$_temp0';
  }

  @override
  String get packReady => 'Listo para WhatsApp';

  @override
  String packFull(int max) {
    return 'Pack lleno (máximo $max)';
  }

  @override
  String get packAddStickers => 'Agregar stickers';

  @override
  String get packAddToWhatsApp => 'Agregar a WhatsApp';

  @override
  String get packSetCover => 'Usar como portada';

  @override
  String get packRemoveSticker => 'Quitar del pack';

  @override
  String get packEmptyDetail =>
      'Este pack está vacío. Agrega stickers de tu colección.';

  @override
  String get packPickerTitle => 'Elige stickers';

  @override
  String get packPickerNone => 'No tienes stickers compatibles con este pack.';

  @override
  String packPickerAdd(int count) {
    return 'Agregar ($count)';
  }

  @override
  String get addToPackTitle => 'Agregar a pack';

  @override
  String addToPackDone(String name) {
    return 'Agregado a «$name».';
  }

  @override
  String get addToPackIncompatible =>
      'Ninguno de estos stickers entra en ese pack.';

  @override
  String get creationInPacks => 'En tus packs';

  @override
  String get creationNotInPacks => 'Todavía no está en ningún pack.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsIntro => 'Ver la introducción';

  @override
  String get settingsAbout =>
      'Stickers con sonido, hechos en tu teléfono. Tus stickers nunca salen del dispositivo.';

  @override
  String get onboarding1Title => 'Crea stickers en segundos';

  @override
  String get onboarding1Body => 'Usa un video, un GIF, una foto o solo texto.';

  @override
  String get onboarding2Title => 'Ponles sonido';

  @override
  String get onboarding2Body =>
      'Audio original, una canción o tu voz. Suenan al tocarlos en WhatsApp.';

  @override
  String get onboarding3Title => 'Arma tus packs';

  @override
  String get onboarding3Body =>
      'Agrupa tus stickers y agrégalos a WhatsApp con un toque.';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get moreAppsTitle => 'Más del desarrollador';

  @override
  String get moreAppsSubtitle => 'Otras apps de cry.code';

  @override
  String get moreAppsAllPlay => 'Ver todas en Google Play';

  @override
  String get moreAppsAllAppStore => 'Ver todas en el App Store';

  @override
  String get moreAppsError => 'No pudimos cargar la lista. Revisa tu conexión.';

  @override
  String get moreAppsRetry => 'Reintentar';

  @override
  String get settingsLicenses => 'Licencias de código abierto';

  @override
  String get creationNoMp4 =>
      'Tu teléfono no pudo crear el video, así que este sticker no se puede guardar ni compartir como video. Igual funciona en tu pack de WhatsApp.';
}
