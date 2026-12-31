// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tulu (`tcy`).
class AppLocalizationsTcy extends AppLocalizations {
  AppLocalizationsTcy([String locale = 'tcy']) : super(locale);

  @override
  String get actionCancel => 'ರದ್ದ್ ಮಲ್ಪುಲೆ';

  @override
  String get actionSave => 'ದಾಕಿಲೆ';

  @override
  String get actionSkip => 'ಬುಡ್ಲೆ';

  @override
  String get actionContinue => 'ಮುಂದರಿಯೊಂದು ಪೋಲೆ';

  @override
  String get actionDelete => 'ತೊಲಗಾಯಿಲೆ';

  @override
  String get actionAdd => 'ಸೇರಾಯಿಲೆ';

  @override
  String get actionBegin => 'ಸುರು ಮಲ್ಪುಲೆ';

  @override
  String get navDhyana => 'ಧ್ಯಾನ';

  @override
  String get navHistory => 'ಇತಿಹಾಸ';

  @override
  String get navStats => 'ಅಂಕೆ-ಶಾಂಕೆ';

  @override
  String get navSettings => 'ಸೆಟ್ಟಿಂಗ್ಸ್';

  @override
  String get splashGreeting => 'ನಮಸ್ಕಾರ';

  @override
  String splashGreetingWithName(String name) {
    return 'ನಮಸ್ಕಾರ, $name';
  }

  @override
  String get splashTapToBegin => 'ಸುರು ಮಲ್ಪೆರೆ ಟ್ಯಾಪ್ ಮಲ್ಪುಲೆ';

  @override
  String get welcomeTitle => 'Citta ರ್ ನಮಸ್ಕಾರ';

  @override
  String get welcomeNameHint => 'ಪೊಸ ಪೇರ್ ಬರೆಯಲೆ';

  @override
  String get firstTimeSetupSubtitle =>
      'ಸುರು ಮಲ್ಪುನ್ಡ್ ಮೊದಲು ನಮ ಕೆಲವು ಸಂಗತಿಲೆನ್ ಸೆಟ್ ಮಲ್ಪುವ.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'ನಿಮ್ಮ ಥೀಮ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'ನಿಮ್ಮ ಚಿಂತನೆಲೆಗ್ ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಮೊದಲೇ ಸಕ್ರಿಯ ಆದುಂಡು.';

  @override
  String get firstTimeSetupContinueButton => 'ಸುರು ಮಲ್ಪುಲೆ';

  @override
  String get homeBegin => 'ಸುರು ಮಲ್ಪುಲೆ';

  @override
  String get homeCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get homeStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get homeMin => 'ನಿಮಿಷ';

  @override
  String get historyTitle => 'ಇತಿಹಾಸ';

  @override
  String historySelected(int count) {
    return '$count ಆಯ್ಕೆ ಆಂಡ್';
  }

  @override
  String get historyDeleteTitle => 'ಸೆಶನ್ ತೊಲಗಾಯಿಲೆ';

  @override
  String historyDeleteConfirm(int count) {
    return '$count ಸೆಶನ್ ತೊಲಗಾವೊಡಾ? ಉಂದೆನ್ ಪಿರ ಪಡೆಯೆರೆ ಆಪುಜಿ.';
  }

  @override
  String get historyFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get historyEmpty => 'ಇನ್ನು ಸೆಶನ್ ಉಂಡಾಂಡ್';

  @override
  String get historyEmptyHint =>
      'ಇರೆನ ಸುರುತ ಧ್ಯಾನ ಸೆಶನ್ ಮುಗಿಪುಲೆ\nಅವು ಮುಲ್ಪ ತೋಜುಂಡು';

  @override
  String get statsTitle => 'ಅಂಕೆ-ಶಾಂಕೆ';

  @override
  String get statsToggleCalendar => 'ಕ್ಯಾಲೆಂಡರ್ ನೋಟ ಬದಲಾಪುಲೆ';

  @override
  String get statsCurrentStreak => 'ಇತ್ತೆ ಸರಣಿ';

  @override
  String get statsLongestStreak => 'ದೀರ್ಘ ಸರಣಿ';

  @override
  String get statsTotalSessions => 'ಒಟ್ಟು ಸೆಶನ್';

  @override
  String get statsAverage => 'ಸಾಮಾನ್ಯ';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ದಿನೊಕ್ಲು',
      one: 'ದಿನ',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ಸೆಟ್ಟಿಂಗ್ಸ್';

  @override
  String get settingsProfile => 'ಪ್ರೊಫೈಲ್';

  @override
  String get settingsName => 'ಪುದರ್';

  @override
  String get settingsNameNotSet => 'ಸೆಟ್ ಮಲ್ಪುಜಿ';

  @override
  String get settingsEditName => 'ಪುದರ್ ಬದಲಾಪುಲೆ';

  @override
  String get settingsAppearance => 'ತೋಜುನ ರೀತಿ';

  @override
  String get settingsTheme => 'ಥೀಮ್';

  @override
  String get settingsThemeDark => 'ಕಪ್ಪು';

  @override
  String get settingsThemeLight => 'ಬೊಳ್ಪು';

  @override
  String get settingsThemeSystem => 'ಸಿಸ್ಟಮ್';

  @override
  String get settingsLanguage => 'ಬಾಸೆ';

  @override
  String get settingsColorPalette => 'ಬಣ್ಣದ ಪ್ಯಾಲೆಟ್';

  @override
  String get paletteSage => 'ಸೇಜ್ ಪಚ್ಚೆ';

  @override
  String get paletteOcean => 'ಕಡಲ್';

  @override
  String get paletteLavender => 'ಲ್ಯಾವೆಂಡರ್';

  @override
  String get paletteClay => 'ಆವೆ ಮಣ್ಣ್';

  @override
  String get paletteSlate => 'ಸ್ಲೇಟ್';

  @override
  String get paletteAmber => 'ಆಂಬರ್';

  @override
  String get paletteForest => 'ಕಾಡ್';

  @override
  String get paletteHoysala => 'ಹೊಯ್ಸಳ';

  @override
  String get paletteRangoli => 'ರಂಗೋಲಿ';

  @override
  String get paletteIlkal => 'ಇಳಕಲ್';

  @override
  String get settingsLanguageSystem => 'ಸಿಸ್ಟಮ್ ಡೀಫಾಲ್ಟ್';

  @override
  String get settingsTimer => 'ಟೈಮರ್';

  @override
  String get settingsDefaultMode => 'ಡೀಫಾಲ್ಟ್ ಮೋಡ್';

  @override
  String get settingsDefaultDuration => 'ಡೀಫಾಲ್ಟ್ ಅವಧಿ';

  @override
  String settingsDurationMinutes(int count) {
    return '$count ನಿಮಿಷ';
  }

  @override
  String get settingsCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get settingsCountdownDesc =>
      'ಅವಧಿ ಸೆಟ್ ಮಲ್ಪುಲೆ, ಟೈಮರ್ ಪಿರ ಲೆಕ್ಕ ಮಲ್ಪುಂಡು';

  @override
  String get settingsStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get settingsStopwatchDesc => 'ಸಮಯ ಮಿತಿ ಇಜ್ಜಿ, ಈರ್ ನಿಲ್ಲಾಲೆ';

  @override
  String get settingsBellSounds => 'ಗಂಟೆದ ಸದ್ದ್';

  @override
  String get settingsStartBell => 'ಸುರುತ ಗಂಟೆ';

  @override
  String get settingsEndBell => 'ಅಕೇರಿದ ಗಂಟೆ';

  @override
  String get settingsIntervalBell => 'ಅಂತರದ ಗಂಟೆ';

  @override
  String get settingsBellNone => 'ಒವ್ವುಲಾ ಇಜ್ಜಿ';

  @override
  String get settingsBellCustomFile => 'ಸ್ವಂತ ಫೈಲ್';

  @override
  String get settingsAudioFileMissing => 'ಫೈಲ್ ತಿಕ್ಕುಜಿ';

  @override
  String get bellSoundBellMeditation => 'ಧ್ಯಾನದ ಗಂಟೆ';

  @override
  String get bellSoundBrightTibetanBell => 'ಪೊರ್ಲುದ ಟಿಬೆಟಿಯನ್ ಗಂಟೆ';

  @override
  String get bellSoundFlatTibetanSingingBowl =>
      'ಸಪಾಟ್ ಟಿಬೆಟಿಯನ್ ಪದ ಪಾಡುನ ಬಟ್ಟಲ್';

  @override
  String get bellSoundIndianTempleBell => 'ಭಾರತೊದ ದೇವಸ್ಥಾನದ ಗಂಟೆ';

  @override
  String get bellSoundSingingBell => 'ಪದ ಪಾಡುನ ಗಂಟೆ';

  @override
  String get bellSoundTempleBells => 'ದೇವಸ್ಥಾನದ ಗಂಟೆಲು';

  @override
  String get bellSoundWindChime => 'ಗಾಳಿದ ಗಂಟೆ';

  @override
  String get bellSoundShivaBells => 'ಶಿವನ ಗಂಟೆಲು';

  @override
  String get bellSoundHinduTempleBells => 'ಹಿಂದೂ ದೇವಸ್ಥಾನದ ಗಂಟೆಲು';

  @override
  String get bellSoundGhanta => 'ಘಂಟೆ (ಪೂಜೆದ ಗಂಟೆ)';

  @override
  String get bellSoundBrassBell => 'ಪಿತ್ತಳೆದ ಗಂಟೆ';

  @override
  String get settingsPickFromDevice => 'ಸಾಧನೊಡ್ದ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ...';

  @override
  String get settingsEnableInterval => 'ಅಂತರದ ಗಂಟೆ ಸಕ್ರಿಯ ಮಲ್ಪುಲೆ';

  @override
  String settingsIntervalEvery(int count) {
    return 'ಪ್ರತಿ $count ನಿಮಿಷೊಗು';
  }

  @override
  String get settingsOff => 'ಬಂದ್';

  @override
  String get settingsIntervalDuration => 'ಅಂತರದ ಅವಧಿ';

  @override
  String get settingsIntervalSound => 'ಅಂತರದ ಸದ್ದ್';

  @override
  String get settingsBgMusic => 'ಹಿನ್ನೆಲೆ ಸಂಗೀತ';

  @override
  String get settingsMusicFile => 'ಸಂಗೀತ ಫೈಲ್';

  @override
  String get settingsMusicSelected => 'ಆಯ್ಕೆ ಆತ್ಂಡ್';

  @override
  String get settingsMusicNone => 'ಒವ್ವುಲಾ ಇಜ್ಜಿ';

  @override
  String get settingsRemoveMusic => 'ಹಿನ್ನೆಲೆ ಸಂಗೀತ ತೊಲಗಾಯಿಲೆ';

  @override
  String get settingsTags => 'ಟ್ಯಾಗ್‌ಲು';

  @override
  String get settingsAddTag => '+ ಸೇರಾಯಿಲೆ';

  @override
  String get settingsAddTagTitle => 'ಟ್ಯಾಗ್ ಸೇರಾಯಿಲೆ';

  @override
  String get settingsAddTagHint => 'ಉದಾ., ಏಕಾಗ್ರ';

  @override
  String get settingsQuotes => 'ಉದ್ಧರಣೊಲು';

  @override
  String get settingsAddCustomQuote => 'ಸ್ವಂತ ಉದ್ಧರಣ ಸೇರಾಯಿಲೆ';

  @override
  String settingsUserQuotes(int count) {
    return '$count ಸ್ವಂತ ಉದ್ಧರಣೊಲು';
  }

  @override
  String get settingsData => 'ಡೇಟಾ';

  @override
  String get settingsExport => 'ಡೇಟಾ ಎಕ್ಸ್‌ಪೋರ್ಟ್';

  @override
  String get settingsExportDesc =>
      'ಇರೆನ ಸೆಶನ್ ಬೊಕ್ಕ ಸೆಟ್ಟಿಂಗ್ಸ್‌ನ್ JSON ಆದ್ ಒರಿಪಾಲೆ ಅತ್ತಂಡ ಹಂಚಲೆ';

  @override
  String get settingsImport => 'ಡೇಟಾ ಇಂಪೋರ್ಟ್';

  @override
  String get settingsImportDesc =>
      'Citta JSON ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಫೈಲ್‌ಡ್ದ್ ಲೋಡ್ ಮಲ್ಪುಲೆ';

  @override
  String get settingsImportReplaceMsg =>
      'ಇತ್ತಿನ ಮಾತಾ ಡೇಟಾನ್ ಬದಲಾವೊಡಾ, ಅತ್ತ್‌ಂಡ ಈಗಿನ ಡೇಟಾದೊಟ್ಟುಗು ಸೇರಾವೊಡಾ?';

  @override
  String get settingsMerge => 'ಒಟ್ಟು ಮಲ್ಪುಲೆ';

  @override
  String get settingsReplaceAll => 'ಮಾತಾ ಬದಲಾಯಿಲೆ';

  @override
  String get settingsImportSuccess => 'ಡೇಟಾ ಯಶಸ್ವಿಯಾದ್ ಇಂಪೋರ್ಟ್ ಆಂಡ್';

  @override
  String get settingsImportError => 'ಸರಿ ಇಜ್ಜಂದಿ ಇಂಪೋರ್ಟ್ ಫೈಲ್';

  @override
  String settingsExportFailed(String error) {
    return 'ಎಕ್ಸ್‌ಪೋರ್ಟ್ ವಿಫಲ ಆಂಡ್: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ಡೇಟಾ ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಮಲ್ಪುಲೆ';

  @override
  String get settingsExportChooseMsg =>
      'ಸಾಮಾನ್ಯ JSON ಆದ್ ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಮಲ್ಪೊಡಾ, ಅತ್ತ್‌ಂಡ ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್?';

  @override
  String get settingsExportChoosePlain => 'ಸಾಮಾನ್ಯ JSON';

  @override
  String get settingsExportChooseEncrypted => 'ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್';

  @override
  String get settingsExportDestMsg =>
      'ಎಕ್ಸ್‌ಪೋರ್ಟ್‌ನ್ ಈ ಸಾಧನೊದ ಒಂಜಿ ಫೈಲ್‌ಡ್ ಒರಿಪಾವೊಡೆ, ಅತ್ತಂಡ ಬೇತೆ ಆ್ಯಪ್‌ದೊಟ್ಟುಗು ಹಂಚೊಡೆ?';

  @override
  String get settingsExportSaveToFile => 'ಫೈಲ್‌ಗ್ ಒರಿಪಾಲೆ';

  @override
  String get settingsExportShare => 'ಹಂಚಲೆ';

  @override
  String get settingsExportSaved => 'ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಒರಿಪಾಯಿನ';

  @override
  String get settingsImportEncryptedTitle => 'ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್ ಎಕ್ಸ್‌ಪೋರ್ಟ್';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ಈ ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಲ್ಪುಗ ಬಳಸಿಯಪ್ಪೆ ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ ಪಾಡ್‌ಲೆ.';

  @override
  String get settingsImportEncryptedInputLabel =>
      'ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ';

  @override
  String get settingsImportEncryptedSubmitButton => 'ಅನ್‌ಲಾಕ್ ಮಲ್ಪುಲೆ';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ ಪಾಡ್‌ಲೆ';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ತಪ್ಪು ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get notesTitle => 'ಸೆಶನ್ ಟಿಪ್ಪಣಿಲು';

  @override
  String get notesPrompt => 'ಇರೆನ ಅಭ್ಯಾಸ ಎಂಚ ಇತ್ತ್ಂಡ್?';

  @override
  String get notesHint =>
      'ಇರೆನ ಅನುಭವದ ಬಗ್ಗೆ ಬರೆಲೆ... (ಸಾಮಾನ್ಯ ಪಠ್ಯ ಅತ್ತ್‌ಂಡ Markdown)';

  @override
  String notesWordCount(int count) {
    return '$count / 500 ಪದೊಕುಲು';
  }

  @override
  String get notesTags => 'ಟ್ಯಾಗ್‌ಲು';

  @override
  String get notesDiscardMessage =>
      'ನಿಕ್ಲೆನ ಟಿಪ್ಪಣಿ ಬೊಕ್ಕ ಟ್ಯಾಗ್‌ಲೆನ್ ಬುಡ್ಪೊಡೆ? ಸೆಶನ್ ಒರಿಪಾದಿನ ಲೆಕ್ಕನೇ ಉಪ್ಪುಂಡು.';

  @override
  String get notesDiscardConfirm => 'ಬುಡ್ಲೆ';

  @override
  String get notesKeepEditing => 'ಸಂಪಾದನೆ ಮುಂದುವರಿಸಾಲೆ';

  @override
  String get sessionComplete => 'ಸೆಶನ್ ಮುಗಿಪ್ಪಿ';

  @override
  String get sessionTitle => 'ಸೆಶನ್';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get sessionStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get sessionCompleted => 'ಮುಗಿಪ್ಪಿ';

  @override
  String get sessionNotes => 'ಟಿಪ್ಪಣಿಲು';

  @override
  String get sessionNoNotes => 'ಈ ಸೆಶನ್‌ಗ್ ಟಿಪ್ಪಣಿ ಇಜ್ಜಿ';

  @override
  String get addQuoteTitle => 'ಉದ್ಧರಣ ಸೇರಾಯಿಲೆ';

  @override
  String get addQuoteOriginalText => 'ಮೂಲ ಪಠ್ಯ *';

  @override
  String get addQuoteOriginalHint => 'ಉದ್ಧರಣೊನು ಮೂಲ ಲಿಪಿಡ್ ಬರೆಲೆ...';

  @override
  String get addQuoteLanguage => 'ಬಾಸೆ';

  @override
  String get addQuoteTranslation => 'ಇಂಗ್ಲಿಷ್ ಅನುವಾದ *';

  @override
  String get addQuoteTranslationHint => 'ಇಂಗ್ಲಿಷ್ ಅನುವಾದ ಬರೆಲೆ...';

  @override
  String get addQuoteSource => 'ಮೂಲ';

  @override
  String get addQuoteSourceHint => 'ಉದಾ., ಭಗವದ್ಗೀತೆ';

  @override
  String get addQuoteReference => 'ಉಲ್ಲೇಖ';

  @override
  String get addQuoteReferenceHint => 'ಉದಾ., ಅಧ್ಯಾಯ 2, ಶ್ಲೋಕ 47';

  @override
  String get addQuoteSave => 'ಉದ್ಧರಣ ದಾಕಿಲೆ';

  @override
  String get addQuoteAdded => 'ಉದ್ಧರಣ ಸೇರಾಯಿನ';

  @override
  String get langEnglish => 'ಇಂಗ್ಲಿಷ್';

  @override
  String get langHindi => 'ಹಿಂದಿ';

  @override
  String get langKannada => 'ಕನ್ನಡ';

  @override
  String get langSanskrit => 'ಸಂಸ್ಕೃತ';

  @override
  String get langTelugu => 'ತೆಲುಗು';

  @override
  String get langTamil => 'ತಮಿಳ್';

  @override
  String get langMalayalam => 'ಮಲಯಾಳಂ';

  @override
  String get langFrench => 'ಫ್ರೆಂಚ್';

  @override
  String get langGerman => 'ಜರ್ಮನ್';

  @override
  String get langJapanese => 'ಜಪಾನೀಸ್';

  @override
  String get langHebrew => 'ಹಿಬ್ರೂ';

  @override
  String get langChinese => 'ಚೀನೀ';

  @override
  String get langMarathi => 'ಮರಾಠಿ';

  @override
  String get langGujarati => 'ಗುಜರಾತಿ';

  @override
  String get langOdia => 'ಒಡಿಯಾ';

  @override
  String get langBengali => 'ಬಂಗಾಳಿ';

  @override
  String get langTulu => 'ತುಳು';

  @override
  String get langKonkani => 'ಕೊಂಕಣಿ';

  @override
  String get langUrdu => 'ಉರ್ದು';

  @override
  String get langItalian => 'ಇಟಾಲಿಯನ್';

  @override
  String get langSpanish => 'ಸ್ಪ್ಯಾನಿಷ್';

  @override
  String get langArabic => 'ಅರಬ್ಬಿ';

  @override
  String get langRussian => 'ರಷ್ಯನ್';

  @override
  String get langPortuguese => 'ಪೋರ್ಚುಗೀಸ್';

  @override
  String get langMaithili => 'ಮೈಥಿಲಿ';

  @override
  String get langAssamese => 'ಅಸಾಮಿ';

  @override
  String get langPunjabi => 'ಪಂಜಾಬಿ';

  @override
  String get langOther => 'ಬೇತೆ';

  @override
  String get preSessionSetup => 'ಸೆಶನ್ ಸೆಟಪ್';

  @override
  String get timerPaused => 'ನಿಲ್ಲಿನ';

  @override
  String get encryptionToggleTitle => 'ಎನ್ನ ಚಿಂತನೆಲೆನ್ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಲ್ಪುಲೆ';

  @override
  String get encryptionToggleSubtitle =>
      'ಈ ಸಾಧನೊಡು ನಿಮ್ಮ ಸೆಷನ್‌ಲೆನ್ ಪಾಸ್‌ವರ್ಡ್‌ಡ್ ರಕ್ಷಣೆ ಮಲ್ಪುಲೆ';

  @override
  String get encryptionPasswordLabel => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get encryptionConfirmPasswordLabel => 'ಪಾಸ್‌ವರ್ಡ್ ದೃಢೀಕರಣ ಮಲ್ಪುಲೆ';

  @override
  String get encryptionEnableButton => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯ ಮಲ್ಪುಲೆ';

  @override
  String get encryptionErrorEmpty => 'ಒಂಜಿ ಪಾಸ್‌ವರ್ಡ್ ಪಾಡ್‌ಲೆ';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'ಪಾಸ್‌ವರ್ಡ್‌ಡ್ ಕಡಿಮೆ $minLength ಅಕ್ಷರೊಲು ಉಪ್ಪೊಡು';
  }

  @override
  String get encryptionErrorMismatch => 'ಪಾಸ್‌ವರ್ಡ್‌ಲು ಹೊಂದಾವೊಂದುಜ್ಜಿ';

  @override
  String get encryptionErrorGeneric =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯ ಮಲ್ಪುಗ ಆಪುಜ್ಜಿ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get recoveryKeyScreenTitle => 'ನಿಮ್ಮ ರಿಕವರಿ ಕೀ ದಾಕಿಲೆ';

  @override
  String get recoveryKeyWarning =>
      'ನಿಮ ಪಾಸ್‌ವರ್ಡ್ ಮರತ್ಂಡ ನಿಮ್ಮ ಡೇಟಾ ಮರಲ್ ಪಡೆಪುನ ಒಂಜೇ ದಾರಿ ಇತ್ತ್‍ಂಡ್. ಎರಡ್ಲಾ ಕಳೆದ್ಂಡ, ನಿಮ್ಮ ಡೇಟಾ ಸದಾಕಾಲೊಗು ಮರಲ್ ಪಡೆಪುಗಾವಂದೆ ಆಪುಂಡು.';

  @override
  String get recoveryKeyCopyButton => 'ಕಾಪಿ ಮಲ್ಪುಲೆ';

  @override
  String get recoveryKeyShareButton => 'ಶೇರ್ ಮಲ್ಪುಲೆ';

  @override
  String get recoveryKeyAckLabel =>
      'ಯಾನ್ ಎನ್ನ ರಿಕವರಿ ಕೀನ್ ಸುರಕ್ಷಿತ ಜಾಗೆಡ್ ದಾಕಿನಂದೆ';

  @override
  String get recoveryKeyContinueButton => 'ಮುಂದರಿಯೊಂದು ಪೋಲೆ';

  @override
  String get recoveryKeyErrorGeneric =>
      'ರಿಕವರಿ ಕೀ ತಯಾರ್ ಮಲ್ಪುಗ ಆಪುಜ್ಜಿ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get unlockTitle => 'Citta ಅನ್‌ಲಾಕ್ ಮಲ್ಪುಲೆ';

  @override
  String get unlockSubtitle =>
      'ನಿಮ್ಮ ಚಿಂತನೆಲೆಗ್ ತಲುಪುಗ ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ ಪಾಡ್‌ಲೆ.';

  @override
  String get unlockInputLabel => 'ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ';

  @override
  String get unlockSubmitButton => 'ಅನ್‌ಲಾಕ್ ಮಲ್ಪುಲೆ';

  @override
  String get unlockErrorEmpty => 'ನಿಮ್ಮ ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ ಪಾಡ್‌ಲೆ';

  @override
  String get unlockErrorGeneric =>
      'ತಪ್ಪು ಪಾಸ್‌ವರ್ಡ್ ಅತ್ತ್‌ಂಡ ರಿಕವರಿ ಕೀ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get unlockErrorCorrupted =>
      'ನಿಮ್ಮ ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್ ಡೇಟಾನ್ ಓದುಗ ಆಪುಜ್ಜಿ. ಅವು ಹಾಳಾದಿಪ್ಪೊಲಿ.';

  @override
  String get settingsEncryptionTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಲು ಈ ಸಾಧನೊಡು ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆದುಂಡು';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'ಪಾಸ್‌ವರ್ಡ್‌ಡ್ ನಿಮ್ಮ ಸೆಷನ್‌ಲೆನ್ ರಕ್ಷಣೆ ಮಲ್ಪುಲೆ';

  @override
  String get enableEncryptionScreenTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯ ಮಲ್ಪುಲೆ';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ನಿಷ್ಕ್ರಿಯ ಮಲ್ಪೊಡಾ?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಲು ಈ ಸಾಧನೊಡು ಮತ್ತೊಂತೆ ಸಾಮಾನ್ಯ ಪಠ್ಯ ಆದ್ ದಾಕಾವೊಂದುಂಡು.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'ನಿಷ್ಕ್ರಿಯ ಮಲ್ಪುಲೆ';

  @override
  String get settingsEncryptionDisableError =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ನಿಷ್ಕ್ರಿಯ ಮಲ್ಪುಗ ಆಪುಜ್ಜಿ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get settingsChangePasswordTitle => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಪುಲೆ';

  @override
  String get settingsChangePasswordSubtitle =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಲೆನ್ ರಕ್ಷಣೆ ಮಲ್ಪುನ ಪಾಸ್‌ವರ್ಡ್ ಅಪ್‌ಡೇಟ್ ಮಲ್ಪುಲೆ';

  @override
  String get changePasswordScreenTitle => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಪುಲೆ';

  @override
  String get changePasswordCurrentLabel => 'ಈಗಿನ ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get changePasswordNewLabel => 'ಪೊಸ ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get changePasswordConfirmLabel => 'ಪೊಸ ಪಾಸ್‌ವರ್ಡ್ ದೃಢೀಕರಣ ಮಲ್ಪುಲೆ';

  @override
  String get changePasswordSubmitButton => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಪುಲೆ';

  @override
  String get changePasswordErrorEmpty =>
      'ನಿಮ್ಮ ಈಗಿನ ಬೊಕ್ಕ ಪೊಸ ಪಾಸ್‌ವರ್ಡ್ ಪಾಡ್‌ಲೆ';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'ಪೊಸ ಪಾಸ್‌ವರ್ಡ್‌ಡ್ ಕಡಿಮೆ $minLength ಅಕ್ಷರೊಲು ಉಪ್ಪೊಡು';
  }

  @override
  String get changePasswordErrorMismatch => 'ಪೊಸ ಪಾಸ್‌ವರ್ಡ್‌ಲು ಹೊಂದಾವೊಂದುಜ್ಜಿ';

  @override
  String get changePasswordErrorWrongCurrent => 'ಈಗಿನ ಪಾಸ್‌ವರ್ಡ್ ತಪ್ಪುಂಡು';

  @override
  String get changePasswordErrorGeneric =>
      'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಪುಗ ಆಪುಜ್ಜಿ. ದಯಮಲ್ಪಿನ್ದ್ ಮತ್ತೊಂತೆ ಪ್ರಯತ್ನ ಮಲ್ಪುಲೆ.';

  @override
  String get changePasswordSuccess => 'ಪಾಸ್‌ವರ್ಡ್ ಯಶಸ್ವಿಯಾದ್ ಬದಲಾತ್‌ಂಡ್';
}
