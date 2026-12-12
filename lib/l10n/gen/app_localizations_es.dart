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
  String get creationSoftwareEncoder =>
      'Tu teléfono no aceptó el codificador rápido; usamos uno más lento.';

  @override
  String get packTitle => 'Pack de WhatsApp con sonido';

  @override
  String get packBody =>
      'Tus stickers suenan al tocarlos en WhatsApp 2.26.48 o superior. En versiones anteriores llegan sin sonido.';

  @override
  String packAnimatedCount(int count) {
    return 'Animados: $count';
  }

  @override
  String packStaticCount(int count) {
    return 'Estáticos: $count';
  }

  @override
  String packNeedMore(int min, int missing) {
    return 'WhatsApp pide al menos $min stickers por pack. Te faltan $missing.';
  }

  @override
  String get packSendAnimated => 'Enviar pack animado';

  @override
  String get packSendStatic => 'Enviar pack estático';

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
      'Crea al menos 3 stickers (los animados van en un pack y los de imagen en otro).';

  @override
  String get guideIos2 => 'Toca «Enviar pack animado» y confirma en WhatsApp.';

  @override
  String get guideIos3 => 'En un chat, toca el sticker: suena.';

  @override
  String get guideAndroid1 =>
      'Crea al menos 3 stickers (los animados van en un pack y los de imagen en otro).';

  @override
  String get guideAndroid2 =>
      'Toca «Enviar pack animado» y confirma en WhatsApp.';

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
}
