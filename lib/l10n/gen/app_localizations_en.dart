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
  String get homeHeadline => 'Create WhatsApp stickers with sound';

  @override
  String get homeFromGallery => 'Gallery';

  @override
  String get homeFromGalleryHint => 'Image, GIF or video';

  @override
  String get homeFromCamera => 'Camera';

  @override
  String get homeFromCameraHint => 'Record a video';

  @override
  String get homeMyCreations => 'My creations';

  @override
  String get homeNoCreations => 'No stickers yet. Create your first one.';

  @override
  String get homeHowTo => 'How to use it in WhatsApp';

  @override
  String get loadingMedia => 'Preparing the file…';

  @override
  String get editorTitle => 'Edit sticker';

  @override
  String get editorFrameHint => 'Pinch to zoom and drag to frame';

  @override
  String get editorDuration => 'Duration';

  @override
  String editorSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String editorStart(String time) {
    return 'Start: $time';
  }

  @override
  String get editorAudio => 'Audio';

  @override
  String get audioOriginal => 'Original';

  @override
  String get audioFile => 'File';

  @override
  String get audioMic => 'Microphone';

  @override
  String get audioNone => 'No audio';

  @override
  String get audioPickFile => 'Choose audio';

  @override
  String get audioRecord => 'Record';

  @override
  String get audioStop => 'Stop';

  @override
  String audioRecording(int seconds, int max) {
    return 'Recording… $seconds s / $max s';
  }

  @override
  String get audioReRecord => 'Record again';

  @override
  String audioFragmentStart(String time) {
    return 'Audio starts at: $time';
  }

  @override
  String audioOffset(int ms) {
    return 'Sync: $ms ms';
  }

  @override
  String get audioOffsetHint => 'Positive: sound plays later';

  @override
  String get editorCreate => 'Create sticker';

  @override
  String get exportTitle => 'Creating your sticker';

  @override
  String get exportStageVideo => 'Video with sound (MP4)';

  @override
  String get exportStageSticker => 'Silent sticker (WebP)';

  @override
  String get exportStageTray => 'Final touches';

  @override
  String get exportCancel => 'Cancel';

  @override
  String get exportBack => 'Back';

  @override
  String get creationTitle => 'Your sticker';

  @override
  String get creationSaveToGallery => 'Save to gallery';

  @override
  String get creationSaved => 'Saved to the gallery.';

  @override
  String get creationShare => 'Share';

  @override
  String get creationOpenWhatsApp => 'Open WhatsApp';

  @override
  String get creationDelete => 'Delete';

  @override
  String get creationDeleteConfirm =>
      'Delete this sticker? This can\'t be undone.';

  @override
  String get creationDeleteYes => 'Delete';

  @override
  String get creationDeleteNo => 'Cancel';

  @override
  String creationWebpReduced(String steps) {
    return 'To keep the silent sticker under 500 KB we lowered: $steps.';
  }

  @override
  String get reductionFps => 'frame rate';

  @override
  String get reductionQuality => 'quality';

  @override
  String get reductionDuration => 'duration';

  @override
  String get creationSoftwareEncoder =>
      'Your phone rejected the fast encoder; we used a slower one.';

  @override
  String get packTitle => 'WhatsApp pack (no sound)';

  @override
  String get packBody =>
      'Works today on any WhatsApp. Stickers in this pack have no sound.';

  @override
  String packAnimatedCount(int count) {
    return 'Animated: $count';
  }

  @override
  String packStaticCount(int count) {
    return 'Static: $count';
  }

  @override
  String packNeedMore(int min, int missing) {
    return 'WhatsApp needs at least $min stickers per pack. $missing to go.';
  }

  @override
  String get packSendAnimated => 'Send animated pack';

  @override
  String get packSendStatic => 'Send static pack';

  @override
  String get packSent => 'Done. Check WhatsApp to confirm the pack.';

  @override
  String get creationNoWebp =>
      'This sticker didn\'t fit in 500 KB, so it can\'t join the silent pack. The MP4 is ready.';

  @override
  String get guideTitle => 'How to use it in WhatsApp';

  @override
  String get guideIntro =>
      'WhatsApp doesn\'t let other apps add stickers with sound. Stikazo prepares the clip and you turn it into a sticker inside WhatsApp in three steps:';

  @override
  String get guideIos1 => 'Tap \"Save to gallery\".';

  @override
  String get guideIos2 => 'In WhatsApp, open a chat → stickers → Create.';

  @override
  String get guideIos3 =>
      'Pick the Stikazo clip and send it. It plays when tapped!';

  @override
  String get guideAndroid1 => 'Tap \"Save to gallery\".';

  @override
  String get guideAndroid2 =>
      'In WhatsApp, open a chat → emoji → stickers → Create.';

  @override
  String get guideAndroid3 => 'Pick the Stikazo clip and send it.';

  @override
  String get guideNoFeature =>
      'Don\'t see the option to create stickers from video? WhatsApp is rolling it out gradually. Meanwhile, save the clip or use the silent pack.';

  @override
  String get guideWhatsAppMissing =>
      'We couldn\'t find WhatsApp on this phone.';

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
  String get errorEncoding =>
      'We couldn\'t create the video on this phone. Try another file.';

  @override
  String get errorPack => 'WhatsApp didn\'t accept the pack. Please try again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';
}
