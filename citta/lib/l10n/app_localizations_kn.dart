// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get actionCancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get actionSave => 'ಉಳಿಸಿ';

  @override
  String get actionSkip => 'ಬಿಟ್ಟುಬಿಡಿ';

  @override
  String get actionContinue => 'ಮುಂದುವರಿಯಿರಿ';

  @override
  String get actionDelete => 'ಅಳಿಸಿ';

  @override
  String get actionAdd => 'ಸೇರಿಸಿ';

  @override
  String get actionBegin => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get navDhyana => 'ಧ್ಯಾನ';

  @override
  String get navHistory => 'ಇತಿಹಾಸ';

  @override
  String get navStats => 'ಅಂಕಿಅಂಶ';

  @override
  String get navSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get splashGreeting => 'ನಮಸ್ಕಾರ';

  @override
  String splashGreetingWithName(String name) {
    return 'ನಮಸ್ಕಾರ, $name';
  }

  @override
  String get splashTapToBegin => 'ಪ್ರಾರಂಭಿಸಲು ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get welcomeTitle => 'ಚಿತ್ತಕ್ಕೆ ಸ್ವಾಗತ';

  @override
  String get welcomeNameHint => 'ನಿಮ್ಮ ಹೆಸರು ನಮೂದಿಸಿ';

  @override
  String get firstTimeSetupSubtitle =>
      'ಪ್ರಾರಂಭಿಸುವ ಮೊದಲು ಕೆಲವು ವಿಷಯಗಳನ್ನು ಹೊಂದಿಸೋಣ.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'ನಿಮ್ಮ ಥೀಮ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'ನಿಮ್ಮ ಚಿಂತನೆಗಳಿಗಾಗಿ ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಈಗಾಗಲೇ ಸಕ್ರಿಯಗೊಂಡಿದೆ.';

  @override
  String get firstTimeSetupContinueButton => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get homeBegin => 'ಪ್ರಾರಂಭ';

  @override
  String get homeCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get homeStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get homeMin => 'ನಿ';

  @override
  String get historyTitle => 'ಇತಿಹಾಸ';

  @override
  String historySelected(int count) {
    return '$count ಆಯ್ಕೆಯಾಗಿದೆ';
  }

  @override
  String get historyDeleteTitle => 'ಸೆಷನ್‌ಗಳನ್ನು ಅಳಿಸಿ';

  @override
  String historyDeleteConfirm(int count) {
    return '$count ಸೆಷನ್‌ಗಳನ್ನು ಅಳಿಸುವುದೇ? ಇದನ್ನು ರದ್ದು ಮಾಡಲಾಗುವುದಿಲ್ಲ.';
  }

  @override
  String get historyFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get historyEmpty => 'ಇನ್ನೂ ಯಾವ ಸೆಷನ್‌ಗಳಿಲ್ಲ';

  @override
  String get historyEmptyHint =>
      'ನಿಮ್ಮ ಮೊದಲ ಧ್ಯಾನ ಸೆಷನ್ ಪೂರ್ಣಗೊಳಿಸಿ\nಇಲ್ಲಿ ನೋಡಲು';

  @override
  String get statsTitle => 'ಅಂಕಿಅಂಶ';

  @override
  String get statsToggleCalendar => 'ಕ್ಯಾಲೆಂಡರ್ ನೋಟ ಬದಲಿಸಿ';

  @override
  String get statsCurrentStreak => 'ಪ್ರಸ್ತುತ ಸ್ಟ್ರೀಕ್';

  @override
  String get statsLongestStreak => 'ದೀರ್ಘ ಸ್ಟ್ರೀಕ್';

  @override
  String get statsTotalSessions => 'ಒಟ್ಟು ಸೆಷನ್‌ಗಳು';

  @override
  String get statsAverage => 'ಸರಾಸರಿ';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ದಿನಗಳು',
      one: 'ದಿನ',
      zero: 'ದಿನಗಳು',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get settingsProfile => 'ಪ್ರೊಫೈಲ್';

  @override
  String get settingsName => 'ಹೆಸರು';

  @override
  String get settingsNameNotSet => 'ಹೊಂದಿಸಲಾಗಿಲ್ಲ';

  @override
  String get settingsEditName => 'ಹೆಸರು ಸಂಪಾದಿಸಿ';

  @override
  String get settingsAppearance => 'ನೋಟ';

  @override
  String get settingsTheme => 'ಥೀಮ್';

  @override
  String get settingsThemeDark => 'ಕಡುಗತ್ತಲೆ';

  @override
  String get settingsThemeLight => 'ಬೆಳಕು';

  @override
  String get settingsThemeSystem => 'ವ್ಯವಸ್ಥೆ';

  @override
  String get settingsLanguage => 'ಭಾಷೆ';

  @override
  String get settingsColorPalette => 'ಬಣ್ಣದ ಪ್ಯಾಲೆಟ್';

  @override
  String get paletteSage => 'ಸೇಜ್ ಹಸಿರು';

  @override
  String get paletteOcean => 'ಸಾಗರ';

  @override
  String get paletteLavender => 'ಲ್ಯಾವೆಂಡರ್';

  @override
  String get paletteClay => 'ಜೇಡಿಮಣ್ಣು';

  @override
  String get paletteSlate => 'ಸ್ಲೇಟ್';

  @override
  String get paletteAmber => 'ಆಂಬರ್';

  @override
  String get paletteForest => 'ಕಾಡು';

  @override
  String get paletteHoysala => 'ಹೊಯ್ಸಳ';

  @override
  String get paletteRangoli => 'ರಂಗೋಲಿ';

  @override
  String get paletteIlkal => 'ಇಳಕಲ್';

  @override
  String get settingsLanguageSystem => 'ವ್ಯವಸ್ಥೆ ಡಿಫಾಲ್ಟ್';

  @override
  String get settingsTimer => 'ಟೈಮರ್';

  @override
  String get settingsDefaultMode => 'ಡಿಫಾಲ್ಟ್ ಮೋಡ್';

  @override
  String get settingsDefaultDuration => 'ಡಿಫಾಲ್ಟ್ ಅವಧಿ';

  @override
  String settingsDurationMinutes(int count) {
    return '$count ನಿಮಿಷ';
  }

  @override
  String get settingsCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get settingsCountdownDesc => 'ಅವಧಿ ನಿಗದಿಪಡಿಸಿ, ಟೈಮರ್ ಕ್ಷೀಣಿಸುತ್ತದೆ';

  @override
  String get settingsStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get settingsStopwatchDesc => 'ಮುಕ್ತ-ಅಂತ್ಯ, ಕೈಯಾರೆ ನಿಲ್ಲಿಸಿ';

  @override
  String get settingsBellSounds => 'ಗಂಟೆ ಶಬ್ದಗಳು';

  @override
  String get settingsStartBell => 'ಪ್ರಾರಂಭ ಗಂಟೆ';

  @override
  String get settingsEndBell => 'ಅಂತ್ಯ ಗಂಟೆ';

  @override
  String get settingsIntervalBell => 'ಮಧ್ಯಂತರ ಗಂಟೆ';

  @override
  String get settingsBellNone => 'ಇಲ್ಲ';

  @override
  String get settingsBellCustomFile => 'ಸ್ವಂತ ಫೈಲ್';

  @override
  String get settingsAudioFileMissing => 'ಫೈಲ್ ಕಾಣೆಯಾಗಿದೆ';

  @override
  String get bellSoundBellMeditation => 'ಧ್ಯಾನ ಗಂಟೆ';

  @override
  String get bellSoundBrightTibetanBell => 'ಪ್ರಕಾಶಮಾನ ಟಿಬೆಟಿಯನ್ ಗಂಟೆ';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'ಚಪ್ಪಟೆ ಟಿಬೆಟಿಯನ್ ಗಾಯನ ಬಟ್ಟಲು';

  @override
  String get bellSoundIndianTempleBell => 'ಭಾರತೀಯ ದೇವಾಲಯದ ಗಂಟೆ';

  @override
  String get bellSoundSingingBell => 'ಗಾಯನ ಗಂಟೆ';

  @override
  String get bellSoundTempleBells => 'ದೇವಾಲಯದ ಗಂಟೆಗಳು';

  @override
  String get bellSoundWindChime => 'ಗಾಳಿ ಗಂಟೆ';

  @override
  String get bellSoundShivaBells => 'ಶಿವ ಗಂಟೆಗಳು';

  @override
  String get bellSoundHinduTempleBells => 'ಹಿಂದೂ ದೇವಾಲಯದ ಗಂಟೆಗಳು';

  @override
  String get bellSoundGhanta => 'ಘಂಟೆ (ಪೂಜೆಯ ಗಂಟೆ)';

  @override
  String get bellSoundBrassBell => 'ಹಿತ್ತಾಳೆ ಗಂಟೆ';

  @override
  String get settingsPickFromDevice => 'ಸಾಧನದಿಂದ ಆಯ್ಕೆ ಮಾಡಿ...';

  @override
  String get settingsEnableInterval => 'ಮಧ್ಯಂತರ ಗಂಟೆ ಸಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String settingsIntervalEvery(int count) {
    return 'ಪ್ರತಿ $count ನಿ';
  }

  @override
  String get settingsOff => 'ಆಫ್';

  @override
  String get settingsIntervalDuration => 'ಮಧ್ಯಂತರ ಅವಧಿ';

  @override
  String get settingsIntervalSound => 'ಮಧ್ಯಂತರ ಶಬ್ದ';

  @override
  String get settingsBgMusic => 'ಹಿನ್ನೆಲೆ ಸಂಗೀತ';

  @override
  String get settingsMusicFile => 'ಸಂಗೀತ ಫೈಲ್';

  @override
  String get settingsMusicSelected => 'ಆಯ್ಕೆಯಾಗಿದೆ';

  @override
  String get settingsMusicNone => 'ಇಲ್ಲ';

  @override
  String get settingsRemoveMusic => 'ಹಿನ್ನೆಲೆ ಸಂಗೀತ ತೆಗೆದುಹಾಕಿ';

  @override
  String get settingsTags => 'ಟ್ಯಾಗ್‌ಗಳು';

  @override
  String get settingsAddTag => '+ ಸೇರಿಸಿ';

  @override
  String get settingsAddTagTitle => 'ಟ್ಯಾಗ್ ಸೇರಿಸಿ';

  @override
  String get settingsAddTagHint => 'ಉದಾ., ಏಕಾಗ್ರ';

  @override
  String get settingsQuotes => 'ಉದ್ಧರಣಗಳು';

  @override
  String get settingsAddCustomQuote => 'ಕಸ್ಟಮ್ ಉದ್ಧರಣ ಸೇರಿಸಿ';

  @override
  String settingsUserQuotes(int count) {
    return '$count ಬಳಕೆದಾರ ಉದ್ಧರಣಗಳು';
  }

  @override
  String get settingsData => 'ದತ್ತಾಂಶ';

  @override
  String get settingsExport => 'ದತ್ತಾಂಶ ರಫ್ತು';

  @override
  String get settingsExportDesc =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಗಳು ಮತ್ತು ಕಾನ್ಫಿಗ್ JSON ಆಗಿ ಉಳಿಸಿ ಅಥವಾ ಹಂಚಿ';

  @override
  String get settingsImport => 'ದತ್ತಾಂಶ ಆಮದು';

  @override
  String get settingsImportDesc => 'ಚಿತ್ತ JSON ರಫ್ತು ಫೈಲ್‌ನಿಂದ ಲೋಡ್ ಮಾಡಿ';

  @override
  String get settingsImportReplaceMsg =>
      'ಎಲ್ಲಾ ಅಸ್ತಿತ್ವದಲ್ಲಿರುವ ದತ್ತಾಂಶ ಬದಲಿಸುವುದೇ, ಅಥವಾ ಪ್ರಸ್ತುತ ದತ್ತಾಂಶದೊಂದಿಗೆ ವಿಲೀನಗೊಳಿಸುವುದೇ?';

  @override
  String get settingsMerge => 'ವಿಲೀನ';

  @override
  String get settingsReplaceAll => 'ಎಲ್ಲವನ್ನೂ ಬದಲಿಸಿ';

  @override
  String get settingsImportSuccess => 'ದತ್ತಾಂಶ ಯಶಸ್ವಿಯಾಗಿ ಆಮದಾಗಿದೆ';

  @override
  String get settingsImportError => 'ಅಮಾನ್ಯ ಆಮದು ಫೈಲ್';

  @override
  String settingsExportFailed(String error) {
    return 'ರಫ್ತು ವಿಫಲವಾಗಿದೆ: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ದತ್ತಾಂಶ ರಫ್ತು ಮಾಡಿ';

  @override
  String get settingsExportChooseMsg =>
      'ಸಾಮಾನ್ಯ JSON ಆಗಿ ರಫ್ತು ಮಾಡುವುದೇ, ಅಥವಾ ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್?';

  @override
  String get settingsExportChoosePlain => 'ಸಾಮಾನ್ಯ JSON';

  @override
  String get settingsExportChooseEncrypted => 'ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್';

  @override
  String get settingsExportDestMsg =>
      'ರಫ್ತನ್ನು ಈ ಸಾಧನದ ಫೈಲ್‌ನಲ್ಲಿ ಉಳಿಸಬೇಕೇ, ಅಥವಾ ಬೇರೆ ಆ್ಯಪ್‌ನೊಂದಿಗೆ ಹಂಚಬೇಕೇ?';

  @override
  String get settingsExportSaveToFile => 'ಫೈಲ್‌ಗೆ ಉಳಿಸಿ';

  @override
  String get settingsExportShare => 'ಹಂಚಿ';

  @override
  String get settingsExportSaved => 'ರಫ್ತು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get settingsImportEncryptedTitle => 'ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್ ರಫ್ತು';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ಈ ರಫ್ತನ್ನು ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಲು ಬಳಸಿದ ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀಯನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get settingsImportEncryptedInputLabel => 'ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀ';

  @override
  String get settingsImportEncryptedSubmitButton => 'ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀಯನ್ನು ನಮೂದಿಸಿ';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ತಪ್ಪಾದ ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get notesTitle => 'ಸೆಷನ್ ಟಿಪ್ಪಣಿಗಳು';

  @override
  String get notesPrompt => 'ನಿಮ್ಮ ಅಭ್ಯಾಸ ಹೇಗಿತ್ತು?';

  @override
  String get notesHint => 'ನಿಮ್ಮ ಅನುಭವದ ಬಗ್ಗೆ ಬರೆಯಿರಿ...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 ಪದಗಳು';
  }

  @override
  String get notesTags => 'ಟ್ಯಾಗ್‌ಗಳು';

  @override
  String get notesDiscardMessage =>
      'ನಿಮ್ಮ ಟಿಪ್ಪಣಿ ಮತ್ತು ಟ್ಯಾಗ್‌ಗಳನ್ನು ತ್ಯಜಿಸಬೇಕೇ? ಸೆಷನ್ ಮಾತ್ರ ಉಳಿಸಿದಂತೆಯೇ ಇರುತ್ತದೆ.';

  @override
  String get notesDiscardConfirm => 'ತ್ಯಜಿಸಿ';

  @override
  String get notesKeepEditing => 'ಸಂಪಾದನೆ ಮುಂದುವರಿಸಿ';

  @override
  String get sessionComplete => 'ಸೆಷನ್ ಪೂರ್ಣ';

  @override
  String get sessionTitle => 'ಸೆಷನ್';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'ಕೌಂಟ್‌ಡೌನ್';

  @override
  String get sessionStopwatch => 'ಸ್ಟಾಪ್‌ವಾಚ್';

  @override
  String get sessionCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get sessionNotes => 'ಟಿಪ್ಪಣಿಗಳು';

  @override
  String get sessionNoNotes => 'ಈ ಸೆಷನ್‌ಗೆ ಯಾವ ಟಿಪ್ಪಣಿಗಳಿಲ್ಲ';

  @override
  String get addQuoteTitle => 'ಉದ್ಧರಣ ಸೇರಿಸಿ';

  @override
  String get addQuoteOriginalText => 'ಮೂಲ ಪಠ್ಯ *';

  @override
  String get addQuoteOriginalHint => 'ಮೂಲ ಲಿಪಿಯಲ್ಲಿ ಉದ್ಧರಣ ನಮೂದಿಸಿ...';

  @override
  String get addQuoteLanguage => 'ಭಾಷೆ';

  @override
  String get addQuoteTranslation => 'ಇಂಗ್ಲಿಷ್ ಅನುವಾದ *';

  @override
  String get addQuoteTranslationHint => 'ಇಂಗ್ಲಿಷ್ ಅನುವಾದ ನಮೂದಿಸಿ...';

  @override
  String get addQuoteSource => 'ಮೂಲ';

  @override
  String get addQuoteSourceHint => 'ಉದಾ., ಭಗವದ್ಗೀತೆ';

  @override
  String get addQuoteReference => 'ಉಲ್ಲೇಖ';

  @override
  String get addQuoteReferenceHint => 'ಉದಾ., ಅಧ್ಯಾಯ 2, ಶ್ಲೋಕ 47';

  @override
  String get addQuoteSave => 'ಉದ್ಧರಣ ಉಳಿಸಿ';

  @override
  String get addQuoteAdded => 'ಉದ್ಧರಣ ಸೇರಿಸಲಾಗಿದೆ';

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
  String get langTamil => 'ತಮಿಳು';

  @override
  String get langMalayalam => 'ಮಲಯಾಳಂ';

  @override
  String get langFrench => 'ಫ್ರೆಂಚ್';

  @override
  String get langGerman => 'ಜರ್ಮನ್';

  @override
  String get langJapanese => 'ಜಪಾನಿ';

  @override
  String get langHebrew => 'ಹೀಬ್ರೂ';

  @override
  String get langChinese => 'ಚೀನಿ';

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
  String get langOther => 'ಇತರೆ';

  @override
  String get preSessionSetup => 'ಸೆಷನ್ ಸೆಟಪ್';

  @override
  String get timerPaused => 'ನಿಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get encryptionToggleTitle => 'ನನ್ನ ಚಿಂತನೆಗಳನ್ನು ಎನ್‌ಕ್ರಿಪ್ಟ್ ಮಾಡಿ';

  @override
  String get encryptionToggleSubtitle =>
      'ಈ ಸಾಧನದಲ್ಲಿ ನಿಮ್ಮ ಸೆಷನ್‌ಗಳನ್ನು ಪಾಸ್‌ವರ್ಡ್‌ನಿಂದ ರಕ್ಷಿಸಿ';

  @override
  String get encryptionPasswordLabel => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get encryptionConfirmPasswordLabel => 'ಪಾಸ್‌ವರ್ಡ್ ದೃಢೀಕರಿಸಿ';

  @override
  String get encryptionEnableButton => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get encryptionErrorEmpty => 'ಒಂದು ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'ಪಾಸ್‌ವರ್ಡ್ ಕನಿಷ್ಠ $minLength ಅಕ್ಷರಗಳಿರಬೇಕು';
  }

  @override
  String get encryptionErrorMismatch => 'ಪಾಸ್‌ವರ್ಡ್‌ಗಳು ಹೊಂದಿಕೆಯಾಗುತ್ತಿಲ್ಲ';

  @override
  String get encryptionErrorGeneric =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get recoveryKeyScreenTitle => 'ನಿಮ್ಮ ರಿಕವರಿ ಕೀಯನ್ನು ಉಳಿಸಿ';

  @override
  String get recoveryKeyWarning =>
      'ನೀವು ಪಾಸ್‌ವರ್ಡ್ ಮರೆತರೆ ನಿಮ್ಮ ದತ್ತಾಂಶವನ್ನು ಮರಳಿ ಪಡೆಯುವ ಏಕೈಕ ಮಾರ್ಗ ಇದು. ಎರಡನ್ನೂ ಕಳೆದುಕೊಂಡರೆ, ನಿಮ್ಮ ದತ್ತಾಂಶ ಶಾಶ್ವತವಾಗಿ ಮರಳಿ ಪಡೆಯಲಾಗದಂತೆ ಆಗುತ್ತದೆ.';

  @override
  String get recoveryKeyCopyButton => 'ನಕಲಿಸಿ';

  @override
  String get recoveryKeyShareButton => 'ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get recoveryKeyAckLabel =>
      'ನಾನು ನನ್ನ ರಿಕವರಿ ಕೀಯನ್ನು ಸುರಕ್ಷಿತ ಸ್ಥಳದಲ್ಲಿ ಉಳಿಸಿದ್ದೇನೆ';

  @override
  String get recoveryKeyContinueButton => 'ಮುಂದುವರಿಯಿರಿ';

  @override
  String get recoveryKeyErrorGeneric =>
      'ರಿಕವರಿ ಕೀಯನ್ನು ರಚಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get unlockTitle => 'Citta ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get unlockSubtitle =>
      'ನಿಮ್ಮ ಚಿಂತನೆಗಳನ್ನು ಪ್ರವೇಶಿಸಲು ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀಯನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get unlockInputLabel => 'ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀ';

  @override
  String get unlockSubmitButton => 'ಅನ್‌ಲಾಕ್ ಮಾಡಿ';

  @override
  String get unlockErrorEmpty => 'ನಿಮ್ಮ ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀಯನ್ನು ನಮೂದಿಸಿ';

  @override
  String get unlockErrorGeneric =>
      'ತಪ್ಪಾದ ಪಾಸ್‌ವರ್ಡ್ ಅಥವಾ ರಿಕವರಿ ಕೀ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get unlockErrorCorrupted =>
      'ನಿಮ್ಮ ಎನ್‌ಕ್ರಿಪ್ಟೆಡ್ ದತ್ತಾಂಶವನ್ನು ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಅದು ಹಾಳಾಗಿರಬಹುದು.';

  @override
  String get settingsEncryptionTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಗಳು ಈ ಸಾಧನದಲ್ಲಿ ಎನ್‌ಕ್ರಿಪ್ಟ್ ಆಗಿವೆ';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'ಪಾಸ್‌ವರ್ಡ್‌ನಿಂದ ನಿಮ್ಮ ಸೆಷನ್‌ಗಳನ್ನು ರಕ್ಷಿಸಿ';

  @override
  String get enableEncryptionScreenTitle => 'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ಸಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸುವುದೇ?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಗಳು ಈ ಸಾಧನದಲ್ಲಿ ಮತ್ತೆ ಸಾಮಾನ್ಯ ಪಠ್ಯವಾಗಿ ಸಂಗ್ರಹಿಸಲ್ಪಡುತ್ತವೆ.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get settingsEncryptionDisableError =>
      'ಎನ್‌ಕ್ರಿಪ್ಶನ್ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get settingsChangePasswordTitle => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಯಿಸಿ';

  @override
  String get settingsChangePasswordSubtitle =>
      'ನಿಮ್ಮ ಸೆಷನ್‌ಗಳನ್ನು ರಕ್ಷಿಸುವ ಪಾಸ್‌ವರ್ಡ್ ಅನ್ನು ನವೀಕರಿಸಿ';

  @override
  String get changePasswordScreenTitle => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಯಿಸಿ';

  @override
  String get changePasswordCurrentLabel => 'ಪ್ರಸ್ತುತ ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get changePasswordNewLabel => 'ಹೊಸ ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get changePasswordConfirmLabel => 'ಹೊಸ ಪಾಸ್‌ವರ್ಡ್ ದೃಢೀಕರಿಸಿ';

  @override
  String get changePasswordSubmitButton => 'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಯಿಸಿ';

  @override
  String get changePasswordErrorEmpty =>
      'ನಿಮ್ಮ ಪ್ರಸ್ತುತ ಮತ್ತು ಹೊಸ ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'ಹೊಸ ಪಾಸ್‌ವರ್ಡ್ ಕನಿಷ್ಠ $minLength ಅಕ್ಷರಗಳಿರಬೇಕು';
  }

  @override
  String get changePasswordErrorMismatch =>
      'ಹೊಸ ಪಾಸ್‌ವರ್ಡ್‌ಗಳು ಹೊಂದಿಕೆಯಾಗುತ್ತಿಲ್ಲ';

  @override
  String get changePasswordErrorWrongCurrent => 'ಪ್ರಸ್ತುತ ಪಾಸ್‌ವರ್ಡ್ ತಪ್ಪಾಗಿದೆ';

  @override
  String get changePasswordErrorGeneric =>
      'ಪಾಸ್‌ವರ್ಡ್ ಬದಲಾಯಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get changePasswordSuccess => 'ಪಾಸ್‌ವರ್ಡ್ ಯಶಸ್ವಿಯಾಗಿ ಬದಲಾಯಿಸಲಾಗಿದೆ';
}
