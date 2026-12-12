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
  String get packTitle => 'WhatsApp pack with sound';

  @override
  String get packBody =>
      'Your stickers play their sound when tapped on WhatsApp 2.26.48 or later. Older versions add them without sound.';

  @override
  String packNeedMore(int min, int missing) {
    return 'WhatsApp needs at least $min stickers per pack. $missing to go.';
  }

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
      'Make at least 3 stickers: they’re grouped into a pack automatically (animated and image stickers go in separate packs).';

  @override
  String get guideIos2 =>
      'In “Packs”, open the pack and tap “Add to WhatsApp”.';

  @override
  String get guideIos3 => 'In a chat, tap the sticker: it plays.';

  @override
  String get guideAndroid1 =>
      'Make at least 3 stickers: they’re grouped into a pack automatically (animated and image stickers go in separate packs).';

  @override
  String get guideAndroid2 =>
      'In “Packs”, open the pack and tap “Add to WhatsApp”.';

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

  @override
  String get navStickers => 'Stickers';

  @override
  String get navPacks => 'Packs';

  @override
  String get navSettings => 'Settings';

  @override
  String get createTitle => 'Create sticker';

  @override
  String get createPhoto => 'Photo';

  @override
  String get createPhotoHint => 'Take a photo';

  @override
  String get createText => 'Text';

  @override
  String get createTextHint => 'Just words on a colour';

  @override
  String get textBackgroundTitle => 'Pick a background';

  @override
  String get textBackgroundTransparent => 'Transparent';

  @override
  String get homeEmptyTitle => 'Your collection is empty';

  @override
  String get filterAll => 'All';

  @override
  String get filterSound => 'With sound';

  @override
  String get filterAnimated => 'Animated';

  @override
  String get filterStatic => 'Static';

  @override
  String get filterEmpty => 'No stickers match this filter.';

  @override
  String selectionCount(int count) {
    return '$count selected';
  }

  @override
  String get selectionDelete => 'Delete';

  @override
  String get selectionAddToPack => 'Add to pack';

  @override
  String get selectionShare => 'Share';

  @override
  String get selectionClear => 'Clear selection';

  @override
  String deleteManyConfirm(int count) {
    return 'Delete $count stickers? This can’t be undone.';
  }

  @override
  String get editorText => 'Text';

  @override
  String get editorTextHint => 'Type something (optional)';

  @override
  String get editorTextColor => 'Colour';

  @override
  String get editorTextPosition => 'Position';

  @override
  String get positionTop => 'Top';

  @override
  String get positionCenter => 'Centre';

  @override
  String get positionBottom => 'Bottom';

  @override
  String get editorTextSize => 'Size';

  @override
  String get packsEmpty => 'No packs yet. Create one and add your stickers.';

  @override
  String get packsNew => 'New pack';

  @override
  String get packNameLabel => 'Pack name';

  @override
  String get packTypeAnimated => 'Animated';

  @override
  String get packTypeStatic => 'Static';

  @override
  String get packTypeHint =>
      'WhatsApp doesn’t mix animated and static stickers in one pack.';

  @override
  String get packCreate => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get packRename => 'Rename';

  @override
  String get packDelete => 'Delete pack';

  @override
  String packDeleteConfirm(String name) {
    return 'Delete the pack “$name”? The stickers stay in your collection.';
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
  String get packReady => 'Ready for WhatsApp';

  @override
  String packFull(int max) {
    return 'Pack full (max $max)';
  }

  @override
  String get packAddStickers => 'Add stickers';

  @override
  String get packAddToWhatsApp => 'Add to WhatsApp';

  @override
  String get packSetCover => 'Use as cover';

  @override
  String get packRemoveSticker => 'Remove from pack';

  @override
  String get packEmptyDetail =>
      'This pack is empty. Add stickers from your collection.';

  @override
  String get packPickerTitle => 'Choose stickers';

  @override
  String get packPickerNone => 'You have no stickers that fit this pack.';

  @override
  String packPickerAdd(int count) {
    return 'Add ($count)';
  }

  @override
  String get addToPackTitle => 'Add to pack';

  @override
  String addToPackDone(String name) {
    return 'Added to “$name”.';
  }

  @override
  String get addToPackIncompatible => 'None of these stickers fit that pack.';

  @override
  String get creationInPacks => 'In your packs';

  @override
  String get creationNotInPacks => 'Not in any pack yet.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsIntro => 'Show the intro';

  @override
  String get settingsAbout =>
      'Stickers with sound, made on your phone. Your stickers never leave your device.';

  @override
  String get onboarding1Title => 'Make stickers in seconds';

  @override
  String get onboarding1Body => 'Use a video, a GIF, a photo or just text.';

  @override
  String get onboarding2Title => 'Give them sound';

  @override
  String get onboarding2Body =>
      'Original audio, a song or your voice. They play when tapped in WhatsApp.';

  @override
  String get onboarding3Title => 'Build your packs';

  @override
  String get onboarding3Body =>
      'Group your stickers and add them to WhatsApp in one tap.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get moreAppsTitle => 'More from the developer';

  @override
  String get moreAppsSubtitle => 'Other apps by cry.code';

  @override
  String get moreAppsAllPlay => 'See all on Google Play';

  @override
  String get moreAppsAllAppStore => 'See all on the App Store';

  @override
  String get moreAppsError =>
      'We couldn’t load the list. Check your connection.';

  @override
  String get moreAppsRetry => 'Retry';

  @override
  String get settingsLicenses => 'Open-source licences';

  @override
  String get creationNoMp4 =>
      'Your phone couldn’t create the video, so this sticker can’t be saved or shared as a video. It still works in your WhatsApp pack.';
}
