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
  String get packTitle => 'WhatsApp pack with sound';

  @override
  String get packBody =>
      'Your stickers play their sound when tapped on WhatsApp 2.26.48 or later. Older versions add them without sound.';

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
      'The simplest way: send your stickers as a pack. They play when tapped.';

  @override
  String get guideIos1 =>
      'Create at least 3 stickers (animated ones go in one pack, image ones in another).';

  @override
  String get guideIos2 => 'Tap \"Send animated pack\" and confirm in WhatsApp.';

  @override
  String get guideIos3 => 'In a chat, tap the sticker: it plays.';

  @override
  String get guideAndroid1 =>
      'Create at least 3 stickers (animated ones go in one pack, image ones in another).';

  @override
  String get guideAndroid2 =>
      'Tap \"Send animated pack\" and confirm in WhatsApp.';

  @override
  String get guideAndroid3 => 'In a chat, tap the sticker: it plays.';

  @override
  String get guideNoFeature =>
      'No sound? Update WhatsApp to 2.26.48 or later and send the pack again.';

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

  @override
  String get errorPackNotEnough =>
      'WhatsApp needs at least 3 valid stickers per pack.';

  @override
  String get errorPackAlreadyAdded =>
      'This pack is already in your WhatsApp. Create a new sticker to send an updated one.';

  @override
  String get errorPackCancelled => 'The pack wasn\'t added.';

  @override
  String get errorPackInvalid =>
      'One of the stickers or its sound doesn\'t meet WhatsApp\'s limits. Delete it and try again.';
}
