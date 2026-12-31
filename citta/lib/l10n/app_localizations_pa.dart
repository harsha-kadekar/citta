// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get actionCancel => 'ਰੱਦ ਕਰੋ';

  @override
  String get actionSave => 'ਸੁਰੱਖਿਅਤ ਕਰੋ';

  @override
  String get actionSkip => 'ਛੱਡੋ';

  @override
  String get actionContinue => 'ਜਾਰੀ ਰੱਖੋ';

  @override
  String get actionDelete => 'ਮਿਟਾਓ';

  @override
  String get actionAdd => 'ਜੋੜੋ';

  @override
  String get actionBegin => 'ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get navDhyana => 'ਧਿਆਨ';

  @override
  String get navHistory => 'ਇਤਿਹਾਸ';

  @override
  String get navStats => 'ਅੰਕੜੇ';

  @override
  String get navSettings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get splashGreeting => 'ਨਮਸਕਾਰ';

  @override
  String splashGreetingWithName(String name) {
    return 'ਨਮਸਕਾਰ, $name';
  }

  @override
  String get splashTapToBegin => 'ਸ਼ੁਰੂ ਕਰਨ ਲਈ ਟੈਪ ਕਰੋ';

  @override
  String get welcomeTitle => 'Citta ਵਿੱਚ ਜੀ ਆਇਆਂ';

  @override
  String get welcomeNameHint => 'ਆਪਣਾ ਨਾਮ ਦਰਜ ਕਰੋ';

  @override
  String get firstTimeSetupSubtitle =>
      'ਸ਼ੁਰੂ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਆਓ ਕੁਝ ਚੀਜ਼ਾਂ ਸੈੱਟ ਕਰੀਏ।';

  @override
  String get firstTimeSetupThemeSectionTitle => 'ਆਪਣੀ ਥੀਮ ਚੁਣੋ';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'ਤੁਹਾਡੇ ਰਿਫਲੈਕਸ਼ਨਾਂ ਲਈ ਐਨਕ੍ਰਿਪਸ਼ਨ ਪਹਿਲਾਂ ਹੀ ਸਮਰੱਥ ਹੈ।';

  @override
  String get firstTimeSetupContinueButton => 'ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get homeBegin => 'ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get homeCountdown => 'ਉਲਟੀ ਗਿਣਤੀ';

  @override
  String get homeStopwatch => 'ਸਟਾਪਵਾਚ';

  @override
  String get homeMin => 'ਮਿ';

  @override
  String get historyTitle => 'ਇਤਿਹਾਸ';

  @override
  String historySelected(int count) {
    return '$count ਚੁਣੇ ਗਏ';
  }

  @override
  String get historyDeleteTitle => 'ਸੈਸ਼ਨ ਮਿਟਾਓ';

  @override
  String historyDeleteConfirm(int count) {
    return 'ਕੀ $count ਸੈਸ਼ਨ ਮਿਟਾਉਣੇ ਹਨ? ਇਸਨੂੰ ਵਾਪਸ ਨਹੀਂ ਕੀਤਾ ਜਾ ਸਕਦਾ।';
  }

  @override
  String get historyFilterAll => 'ਸਭ';

  @override
  String get historyEmpty => 'ਅਜੇ ਕੋਈ ਸੈਸ਼ਨ ਨਹੀਂ';

  @override
  String get historyEmptyHint => 'ਆਪਣਾ ਪਹਿਲਾ ਧਿਆਨ ਸੈਸ਼ਨ ਪੂਰਾ ਕਰੋ\nਇੱਥੇ ਦੇਖਣ ਲਈ';

  @override
  String get statsTitle => 'ਅੰਕੜੇ';

  @override
  String get statsToggleCalendar => 'ਕੈਲੰਡਰ ਦ੍ਰਿਸ਼ ਬਦਲੋ';

  @override
  String get statsCurrentStreak => 'ਮੌਜੂਦਾ ਲੜੀ';

  @override
  String get statsLongestStreak => 'ਸਭ ਤੋਂ ਲੰਮੀ ਲੜੀ';

  @override
  String get statsTotalSessions => 'ਕੁੱਲ ਸੈਸ਼ਨ';

  @override
  String get statsAverage => 'ਔਸਤ';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ਦਿਨ',
      one: 'ਦਿਨ',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get settingsProfile => 'ਪ੍ਰੋਫਾਈਲ';

  @override
  String get settingsName => 'ਨਾਮ';

  @override
  String get settingsNameNotSet => 'ਸੈੱਟ ਨਹੀਂ';

  @override
  String get settingsEditName => 'ਨਾਮ ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get settingsAppearance => 'ਦਿੱਖ';

  @override
  String get settingsTheme => 'ਥੀਮ';

  @override
  String get settingsThemeDark => 'ਗੂੜ੍ਹਾ';

  @override
  String get settingsThemeLight => 'ਹਲਕਾ';

  @override
  String get settingsThemeSystem => 'ਸਿਸਟਮ';

  @override
  String get settingsLanguage => 'ਭਾਸ਼ਾ';

  @override
  String get settingsColorPalette => 'ਰੰਗ ਪੈਲੇਟ';

  @override
  String get paletteSage => 'ਸੇਜ ਹਰਾ';

  @override
  String get paletteOcean => 'ਸਮੁੰਦਰ';

  @override
  String get paletteLavender => 'ਲੈਵੈਂਡਰ';

  @override
  String get paletteClay => 'ਚੀਕਣੀ ਮਿੱਟੀ';

  @override
  String get paletteSlate => 'ਸਲੇਟ';

  @override
  String get paletteAmber => 'ਐਂਬਰ';

  @override
  String get paletteForest => 'ਜੰਗਲ';

  @override
  String get paletteHoysala => 'ਹੋਯਸਲ';

  @override
  String get paletteRangoli => 'ਰੰਗੋਲੀ';

  @override
  String get paletteIlkal => 'ਇਲਕਲ';

  @override
  String get settingsLanguageSystem => 'ਸਿਸਟਮ ਡਿਫੌਲਟ';

  @override
  String get settingsTimer => 'ਟਾਈਮਰ';

  @override
  String get settingsDefaultMode => 'ਡਿਫ਼ਾਲਟ ਮੋਡ';

  @override
  String get settingsDefaultDuration => 'ਡਿਫ਼ਾਲਟ ਮਿਆਦ';

  @override
  String settingsDurationMinutes(int count) {
    return '$count ਮਿੰਟ';
  }

  @override
  String get settingsCountdown => 'ਉਲਟੀ ਗਿਣਤੀ';

  @override
  String get settingsCountdownDesc => 'ਮਿਆਦ ਤੈਅ ਕਰੋ, ਟਾਈਮਰ ਉਲਟੀ ਗਿਣਤੀ ਕਰੇਗਾ';

  @override
  String get settingsStopwatch => 'ਸਟਾਪਵਾਚ';

  @override
  String get settingsStopwatchDesc => 'ਬਿਨਾਂ ਸਮਾਂ-ਸੀਮਾ ਦੇ, ਹੱਥੀਂ ਰੋਕੋ';

  @override
  String get settingsBellSounds => 'ਘੰਟੀ ਆਵਾਜ਼ਾਂ';

  @override
  String get settingsStartBell => 'ਸ਼ੁਰੂਆਤੀ ਘੰਟੀ';

  @override
  String get settingsEndBell => 'ਸਮਾਪਤੀ ਘੰਟੀ';

  @override
  String get settingsIntervalBell => 'ਅੰਤਰਾਲ ਘੰਟੀ';

  @override
  String get settingsBellNone => 'ਕੋਈ ਨਹੀਂ';

  @override
  String get settingsBellCustomFile => 'ਆਪਣੀ ਫ਼ਾਈਲ';

  @override
  String get settingsAudioFileMissing => 'ਫ਼ਾਈਲ ਨਹੀਂ ਮਿਲੀ';

  @override
  String get bellSoundBellMeditation => 'ਧਿਆਨ ਘੰਟੀ';

  @override
  String get bellSoundBrightTibetanBell => 'ਚਮਕਦਾਰ ਤਿੱਬਤੀ ਘੰਟੀ';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'ਚਪਟਾ ਤਿੱਬਤੀ ਗਾਇਨ ਕਟੋਰਾ';

  @override
  String get bellSoundIndianTempleBell => 'ਭਾਰਤੀ ਮੰਦਰ ਦੀ ਘੰਟੀ';

  @override
  String get bellSoundSingingBell => 'ਗਾਇਨ ਘੰਟੀ';

  @override
  String get bellSoundTempleBells => 'ਮੰਦਰ ਦੀਆਂ ਘੰਟੀਆਂ';

  @override
  String get bellSoundWindChime => 'ਹਵਾ ਦੀ ਘੰਟੀ';

  @override
  String get bellSoundShivaBells => 'ਸ਼ਿਵ ਘੰਟੀਆਂ';

  @override
  String get bellSoundHinduTempleBells => 'ਹਿੰਦੂ ਮੰਦਰ ਦੀਆਂ ਘੰਟੀਆਂ';

  @override
  String get bellSoundGhanta => 'ਘੰਟਾ (ਪੂਜਾ ਦੀ ਘੰਟੀ)';

  @override
  String get bellSoundBrassBell => 'ਪਿੱਤਲ ਦੀ ਘੰਟੀ';

  @override
  String get settingsPickFromDevice => 'ਡਿਵਾਈਸ ਤੋਂ ਚੁਣੋ...';

  @override
  String get settingsEnableInterval => 'ਅੰਤਰਾਲ ਘੰਟੀ ਚਾਲੂ ਕਰੋ';

  @override
  String settingsIntervalEvery(int count) {
    return 'ਹਰ $count ਮਿੰਟ';
  }

  @override
  String get settingsOff => 'ਬੰਦ';

  @override
  String get settingsIntervalDuration => 'ਅੰਤਰਾਲ ਮਿਆਦ';

  @override
  String get settingsIntervalSound => 'ਅੰਤਰਾਲ ਆਵਾਜ਼';

  @override
  String get settingsBgMusic => 'ਪਿਛੋਕੜ ਸੰਗੀਤ';

  @override
  String get settingsMusicFile => 'ਸੰਗੀਤ ਫ਼ਾਈਲ';

  @override
  String get settingsMusicSelected => 'ਚੁਣਿਆ ਗਿਆ';

  @override
  String get settingsMusicNone => 'ਕੋਈ ਨਹੀਂ';

  @override
  String get settingsRemoveMusic => 'ਪਿਛੋਕੜ ਸੰਗੀਤ ਹਟਾਓ';

  @override
  String get settingsTags => 'ਟੈਗ';

  @override
  String get settingsAddTag => '+ ਜੋੜੋ';

  @override
  String get settingsAddTagTitle => 'ਟੈਗ ਜੋੜੋ';

  @override
  String get settingsAddTagHint => 'ਜਿਵੇਂ, ਇਕਾਗਰ';

  @override
  String get settingsQuotes => 'ਹਵਾਲੇ';

  @override
  String get settingsAddCustomQuote => 'ਆਪਣਾ ਹਵਾਲਾ ਜੋੜੋ';

  @override
  String settingsUserQuotes(int count) {
    return '$count ਆਪਣੇ ਹਵਾਲੇ';
  }

  @override
  String get settingsData => 'ਡੇਟਾ';

  @override
  String get settingsExport => 'ਡੇਟਾ ਨਿਰਯਾਤ';

  @override
  String get settingsExportDesc =>
      'ਆਪਣੇ ਸੈਸ਼ਨ ਅਤੇ ਸੈਟਿੰਗਾਂ JSON ਵਜੋਂ ਸੰਭਾਲੋ ਜਾਂ ਸਾਂਝੀਆਂ ਕਰੋ';

  @override
  String get settingsImport => 'ਡੇਟਾ ਆਯਾਤ';

  @override
  String get settingsImportDesc => 'Citta JSON ਨਿਰਯਾਤ ਫ਼ਾਈਲ ਤੋਂ ਲੋਡ ਕਰੋ';

  @override
  String get settingsImportReplaceMsg =>
      'ਕੀ ਸਾਰਾ ਮੌਜੂਦਾ ਡੇਟਾ ਬਦਲਣਾ ਹੈ, ਜਾਂ ਮੌਜੂਦਾ ਡੇਟਾ ਨਾਲ ਮਿਲਾਉਣਾ ਹੈ?';

  @override
  String get settingsMerge => 'ਮਿਲਾਓ';

  @override
  String get settingsReplaceAll => 'ਸਭ ਬਦਲੋ';

  @override
  String get settingsImportSuccess => 'ਡੇਟਾ ਸਫਲਤਾਪੂਰਵਕ ਆਯਾਤ ਕੀਤਾ';

  @override
  String get settingsImportError => 'ਅਵੈਧ ਫਾਈਲ';

  @override
  String settingsExportFailed(String error) {
    return 'ਨਿਰਯਾਤ ਅਸਫਲ: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ਡੇਟਾ ਨਿਰਯਾਤ ਕਰੋ';

  @override
  String get settingsExportChooseMsg =>
      'ਸਧਾਰਨ JSON ਵਜੋਂ ਨਿਰਯਾਤ ਕਰਨਾ ਹੈ, ਜਾਂ ਐਨਕ੍ਰਿਪਟਡ?';

  @override
  String get settingsExportChoosePlain => 'ਸਧਾਰਨ JSON';

  @override
  String get settingsExportChooseEncrypted => 'ਐਨਕ੍ਰਿਪਟਡ';

  @override
  String get settingsExportDestMsg =>
      'ਐਕਸਪੋਰਟ ਨੂੰ ਇਸ ਡਿਵਾਈਸ ਦੀ ਕਿਸੇ ਫ਼ਾਈਲ ਵਿੱਚ ਸੰਭਾਲਣਾ ਹੈ, ਜਾਂ ਕਿਸੇ ਹੋਰ ਐਪ ਨਾਲ ਸਾਂਝਾ ਕਰਨਾ ਹੈ?';

  @override
  String get settingsExportSaveToFile => 'ਫ਼ਾਈਲ ਵਿੱਚ ਸੰਭਾਲੋ';

  @override
  String get settingsExportShare => 'ਸਾਂਝਾ ਕਰੋ';

  @override
  String get settingsExportSaved => 'ਐਕਸਪੋਰਟ ਸੰਭਾਲਿਆ ਗਿਆ';

  @override
  String get settingsImportEncryptedTitle => 'ਐਨਕ੍ਰਿਪਟਡ ਨਿਰਯਾਤ';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ਇਸ ਨਿਰਯਾਤ ਨੂੰ ਐਨਕ੍ਰਿਪਟ ਕਰਨ ਲਈ ਵਰਤਿਆ ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ ਦਰਜ ਕਰੋ।';

  @override
  String get settingsImportEncryptedInputLabel => 'ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ';

  @override
  String get settingsImportEncryptedSubmitButton => 'ਅਨਲਾਕ ਕਰੋ';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ ਦਰਜ ਕਰੋ';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ਗਲਤ ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get notesTitle => 'ਸੈਸ਼ਨ ਨੋਟਸ';

  @override
  String get notesPrompt => 'ਤੁਹਾਡਾ ਅਭਿਆਸ ਕਿਵੇਂ ਰਿਹਾ?';

  @override
  String get notesHint => 'ਆਪਣੇ ਤਜ਼ਰਬੇ ਬਾਰੇ ਲਿਖੋ...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 ਸ਼ਬਦ';
  }

  @override
  String get notesTags => 'ਟੈਗ';

  @override
  String get notesDiscardMessage =>
      'ਕੀ ਆਪਣਾ ਨੋਟ ਅਤੇ ਟੈਗ ਛੱਡ ਦੇਣੇ ਹਨ? ਸੈਸ਼ਨ ਆਪਣੇ ਆਪ ਵਿੱਚ ਸੰਭਾਲਿਆ ਰਹੇਗਾ।';

  @override
  String get notesDiscardConfirm => 'ਛੱਡ ਦਿਓ';

  @override
  String get notesKeepEditing => 'ਸੋਧਣਾ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get sessionComplete => 'ਸੈਸ਼ਨ ਪੂਰਾ';

  @override
  String get sessionTitle => 'ਸੈਸ਼ਨ';

  @override
  String sessionDateAt(String date, String time) {
    return '$date ਨੂੰ $time';
  }

  @override
  String get sessionCountdown => 'ਉਲਟੀ ਗਿਣਤੀ';

  @override
  String get sessionStopwatch => 'ਸਟਾਪਵਾਚ';

  @override
  String get sessionCompleted => 'ਪੂਰਾ';

  @override
  String get sessionNotes => 'ਨੋਟਸ';

  @override
  String get sessionNoNotes => 'ਇਸ ਸੈਸ਼ਨ ਲਈ ਕੋਈ ਨੋਟਸ ਨਹੀਂ';

  @override
  String get addQuoteTitle => 'ਹਵਾਲਾ ਜੋੜੋ';

  @override
  String get addQuoteOriginalText => 'ਮੂਲ ਲਿਖਤ *';

  @override
  String get addQuoteOriginalHint => 'ਹਵਾਲਾ ਮੂਲ ਲਿਪੀ ਵਿੱਚ ਦਰਜ ਕਰੋ...';

  @override
  String get addQuoteLanguage => 'ਭਾਸ਼ਾ';

  @override
  String get addQuoteTranslation => 'ਅੰਗਰੇਜ਼ੀ ਅਨੁਵਾਦ *';

  @override
  String get addQuoteTranslationHint => 'ਅੰਗਰੇਜ਼ੀ ਅਨੁਵਾਦ ਦਰਜ ਕਰੋ...';

  @override
  String get addQuoteSource => 'ਸਰੋਤ';

  @override
  String get addQuoteSourceHint => 'ਜਿਵੇਂ, ਭਗਵਦ ਗੀਤਾ';

  @override
  String get addQuoteReference => 'ਸੰਦਰਭ';

  @override
  String get addQuoteReferenceHint => 'ਜਿਵੇਂ, ਅਧਿਆਇ 2, ਸ਼ਲੋਕ 47';

  @override
  String get addQuoteSave => 'ਹਵਾਲਾ ਸੰਭਾਲੋ';

  @override
  String get addQuoteAdded => 'ਹਵਾਲਾ ਜੋੜਿਆ ਗਿਆ';

  @override
  String get langEnglish => 'ਅੰਗਰੇਜ਼ੀ';

  @override
  String get langHindi => 'ਹਿੰਦੀ';

  @override
  String get langKannada => 'ਕੰਨੜ';

  @override
  String get langSanskrit => 'ਸੰਸਕ੍ਰਿਤ';

  @override
  String get langTelugu => 'ਤੇਲਗੂ';

  @override
  String get langTamil => 'ਤਮਿਲ';

  @override
  String get langMalayalam => 'ਮਲਿਆਲਮ';

  @override
  String get langFrench => 'ਫ਼ਰਾਂਸੀਸੀ';

  @override
  String get langGerman => 'ਜਰਮਨ';

  @override
  String get langJapanese => 'ਜਾਪਾਨੀ';

  @override
  String get langHebrew => 'ਹਿਬਰੂ';

  @override
  String get langChinese => 'ਚੀਨੀ';

  @override
  String get langMarathi => 'ਮਰਾਠੀ';

  @override
  String get langGujarati => 'ਗੁਜਰਾਤੀ';

  @override
  String get langOdia => 'ਓਡੀਆ';

  @override
  String get langBengali => 'ਬੰਗਾਲੀ';

  @override
  String get langTulu => 'ਤੁਲੂ';

  @override
  String get langKonkani => 'ਕੋਂਕਣੀ';

  @override
  String get langUrdu => 'ਉਰਦੂ';

  @override
  String get langItalian => 'ਇਤਾਲਵੀ';

  @override
  String get langSpanish => 'ਸਪੇਨੀ';

  @override
  String get langArabic => 'ਅਰਬੀ';

  @override
  String get langRussian => 'ਰੂਸੀ';

  @override
  String get langPortuguese => 'ਪੁਰਤਗਾਲੀ';

  @override
  String get langMaithili => 'ਮੈਥਿਲੀ';

  @override
  String get langAssamese => 'ਅਸਾਮੀ';

  @override
  String get langPunjabi => 'ਪੰਜਾਬੀ';

  @override
  String get langOther => 'ਹੋਰ';

  @override
  String get preSessionSetup => 'ਸੈਸ਼ਨ ਸੈੱਟਅੱਪ';

  @override
  String get timerPaused => 'ਰੁਕਿਆ ਹੋਇਆ';

  @override
  String get encryptionToggleTitle => 'ਮੇਰੇ ਰਿਫਲੈਕਸ਼ਨਾਂ ਨੂੰ ਐਨਕ੍ਰਿਪਟ ਕਰੋ';

  @override
  String get encryptionToggleSubtitle =>
      'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਆਪਣੇ ਸੈਸ਼ਨਾਂ ਨੂੰ ਪਾਸਵਰਡ ਨਾਲ ਸੁਰੱਖਿਅਤ ਕਰੋ';

  @override
  String get encryptionPasswordLabel => 'ਪਾਸਵਰਡ';

  @override
  String get encryptionConfirmPasswordLabel => 'ਪਾਸਵਰਡ ਦੀ ਪੁਸ਼ਟੀ ਕਰੋ';

  @override
  String get encryptionEnableButton => 'ਐਨਕ੍ਰਿਪਸ਼ਨ ਸਮਰੱਥ ਕਰੋ';

  @override
  String get encryptionErrorEmpty => 'ਇੱਕ ਪਾਸਵਰਡ ਦਰਜ ਕਰੋ';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'ਪਾਸਵਰਡ ਘੱਟੋ-ਘੱਟ $minLength ਅੱਖਰਾਂ ਦਾ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';
  }

  @override
  String get encryptionErrorMismatch => 'ਪਾਸਵਰਡ ਮੇਲ ਨਹੀਂ ਖਾਂਦੇ';

  @override
  String get encryptionErrorGeneric =>
      'ਐਨਕ੍ਰਿਪਸ਼ਨ ਸਮਰੱਥ ਨਹੀਂ ਕੀਤੀ ਜਾ ਸਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get recoveryKeyScreenTitle => 'ਆਪਣੀ ਰਿਕਵਰੀ ਕੀ ਸੰਭਾਲੋ';

  @override
  String get recoveryKeyWarning =>
      'ਜੇ ਤੁਸੀਂ ਆਪਣਾ ਪਾਸਵਰਡ ਭੁੱਲ ਜਾਂਦੇ ਹੋ ਤਾਂ ਇਹ ਤੁਹਾਡਾ ਡੇਟਾ ਵਾਪਸ ਲੈਣ ਦਾ ਇੱਕੋ-ਇੱਕ ਤਰੀਕਾ ਹੈ। ਜੇ ਤੁਸੀਂ ਦੋਵੇਂ ਗੁਆ ਦਿੰਦੇ ਹੋ, ਤਾਂ ਤੁਹਾਡਾ ਡੇਟਾ ਹਮੇਸ਼ਾ ਲਈ ਵਾਪਸ ਨਹੀਂ ਮਿਲੇਗਾ।';

  @override
  String get recoveryKeyCopyButton => 'ਕਾਪੀ ਕਰੋ';

  @override
  String get recoveryKeyShareButton => 'ਸਾਂਝਾ ਕਰੋ';

  @override
  String get recoveryKeyAckLabel =>
      'ਮੈਂ ਆਪਣੀ ਰਿਕਵਰੀ ਕੀ ਇੱਕ ਸੁਰੱਖਿਅਤ ਥਾਂ \'ਤੇ ਸੰਭਾਲ ਲਈ ਹੈ';

  @override
  String get recoveryKeyContinueButton => 'ਜਾਰੀ ਰੱਖੋ';

  @override
  String get recoveryKeyErrorGeneric =>
      'ਰਿਕਵਰੀ ਕੀ ਤਿਆਰ ਨਹੀਂ ਕੀਤੀ ਜਾ ਸਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get unlockTitle => 'Citta ਅਨਲਾਕ ਕਰੋ';

  @override
  String get unlockSubtitle =>
      'ਆਪਣੇ ਰਿਫਲੈਕਸ਼ਨਾਂ ਤੱਕ ਪਹੁੰਚਣ ਲਈ ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ ਦਰਜ ਕਰੋ।';

  @override
  String get unlockInputLabel => 'ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ';

  @override
  String get unlockSubmitButton => 'ਅਨਲਾਕ ਕਰੋ';

  @override
  String get unlockErrorEmpty => 'ਆਪਣਾ ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ ਦਰਜ ਕਰੋ';

  @override
  String get unlockErrorGeneric =>
      'ਗਲਤ ਪਾਸਵਰਡ ਜਾਂ ਰਿਕਵਰੀ ਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get unlockErrorCorrupted =>
      'ਤੁਹਾਡਾ ਐਨਕ੍ਰਿਪਟਡ ਡੇਟਾ ਪੜ੍ਹਿਆ ਨਹੀਂ ਜਾ ਸਕਿਆ। ਇਹ ਖਰਾਬ ਹੋ ਸਕਦਾ ਹੈ।';

  @override
  String get settingsEncryptionTitle => 'ਐਨਕ੍ਰਿਪਸ਼ਨ';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'ਤੁਹਾਡੇ ਸੈਸ਼ਨ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਐਨਕ੍ਰਿਪਟਡ ਹਨ';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'ਪਾਸਵਰਡ ਨਾਲ ਆਪਣੇ ਸੈਸ਼ਨਾਂ ਨੂੰ ਸੁਰੱਖਿਅਤ ਕਰੋ';

  @override
  String get enableEncryptionScreenTitle => 'ਐਨਕ੍ਰਿਪਸ਼ਨ ਸਮਰੱਥ ਕਰੋ';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'ਐਨਕ੍ਰਿਪਸ਼ਨ ਅਸਮਰੱਥ ਕਰਨੀ ਹੈ?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'ਤੁਹਾਡੇ ਸੈਸ਼ਨ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਦੁਬਾਰਾ ਸਧਾਰਨ ਟੈਕਸਟ ਵਜੋਂ ਸਟੋਰ ਕੀਤੇ ਜਾਣਗੇ।';

  @override
  String get settingsEncryptionDisableConfirmButton => 'ਅਸਮਰੱਥ ਕਰੋ';

  @override
  String get settingsEncryptionDisableError =>
      'ਐਨਕ੍ਰਿਪਸ਼ਨ ਅਸਮਰੱਥ ਨਹੀਂ ਕੀਤੀ ਜਾ ਸਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get settingsChangePasswordTitle => 'ਪਾਸਵਰਡ ਬਦਲੋ';

  @override
  String get settingsChangePasswordSubtitle =>
      'ਤੁਹਾਡੇ ਸੈਸ਼ਨਾਂ ਦੀ ਸੁਰੱਖਿਆ ਕਰਨ ਵਾਲਾ ਪਾਸਵਰਡ ਅੱਪਡੇਟ ਕਰੋ';

  @override
  String get changePasswordScreenTitle => 'ਪਾਸਵਰਡ ਬਦਲੋ';

  @override
  String get changePasswordCurrentLabel => 'ਮੌਜੂਦਾ ਪਾਸਵਰਡ';

  @override
  String get changePasswordNewLabel => 'ਨਵਾਂ ਪਾਸਵਰਡ';

  @override
  String get changePasswordConfirmLabel => 'ਨਵੇਂ ਪਾਸਵਰਡ ਦੀ ਪੁਸ਼ਟੀ ਕਰੋ';

  @override
  String get changePasswordSubmitButton => 'ਪਾਸਵਰਡ ਬਦਲੋ';

  @override
  String get changePasswordErrorEmpty => 'ਆਪਣਾ ਮੌਜੂਦਾ ਅਤੇ ਨਵਾਂ ਪਾਸਵਰਡ ਦਰਜ ਕਰੋ';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'ਨਵਾਂ ਪਾਸਵਰਡ ਘੱਟੋ-ਘੱਟ $minLength ਅੱਖਰਾਂ ਦਾ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';
  }

  @override
  String get changePasswordErrorMismatch => 'ਨਵੇਂ ਪਾਸਵਰਡ ਮੇਲ ਨਹੀਂ ਖਾਂਦੇ';

  @override
  String get changePasswordErrorWrongCurrent => 'ਮੌਜੂਦਾ ਪਾਸਵਰਡ ਗਲਤ ਹੈ';

  @override
  String get changePasswordErrorGeneric =>
      'ਪਾਸਵਰਡ ਬਦਲਿਆ ਨਹੀਂ ਜਾ ਸਕਿਆ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get changePasswordSuccess => 'ਪਾਸਵਰਡ ਸਫਲਤਾਪੂਰਵਕ ਬਦਲਿਆ ਗਿਆ';
}
