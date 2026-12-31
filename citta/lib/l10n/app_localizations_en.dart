// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionBegin => 'Begin';

  @override
  String get navDhyana => 'Dhyana';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get splashGreeting => 'Namaskara';

  @override
  String splashGreetingWithName(String name) {
    return 'Namaskara, $name';
  }

  @override
  String get splashTapToBegin => 'tap to begin';

  @override
  String get welcomeTitle => 'Welcome to Citta';

  @override
  String get welcomeNameHint => 'Enter your name';

  @override
  String get firstTimeSetupSubtitle =>
      'Let\'s set a few things up before you begin.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'Choose your theme';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'Encryption is already enabled for your reflections.';

  @override
  String get firstTimeSetupContinueButton => 'Get Started';

  @override
  String get homeBegin => 'Begin';

  @override
  String get homeCountdown => 'Countdown';

  @override
  String get homeStopwatch => 'Stopwatch';

  @override
  String get homeMin => 'min';

  @override
  String get historyTitle => 'History';

  @override
  String historySelected(int count) {
    return '$count selected';
  }

  @override
  String get historyDeleteTitle => 'Delete Sessions';

  @override
  String historyDeleteConfirm(int count) {
    return 'Delete $count sessions? This cannot be undone.';
  }

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyEmpty => 'No sessions yet';

  @override
  String get historyEmptyHint =>
      'Complete your first dhyana session\nto see it here';

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsToggleCalendar => 'Toggle calendar view';

  @override
  String get statsCurrentStreak => 'Current Streak';

  @override
  String get statsLongestStreak => 'Longest Streak';

  @override
  String get statsTotalSessions => 'Total Sessions';

  @override
  String get statsAverage => 'Average';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsNameNotSet => 'Not set';

  @override
  String get settingsEditName => 'Edit Name';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsColorPalette => 'Color Palette';

  @override
  String get paletteSage => 'Sage';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get paletteClay => 'Clay';

  @override
  String get paletteSlate => 'Slate';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get paletteForest => 'Forest';

  @override
  String get paletteHoysala => 'Hoysala';

  @override
  String get paletteRangoli => 'Rangoli';

  @override
  String get paletteIlkal => 'Ilkal';

  @override
  String get settingsLanguageSystem => 'System Default';

  @override
  String get settingsTimer => 'Timer';

  @override
  String get settingsDefaultMode => 'Default Mode';

  @override
  String get settingsDefaultDuration => 'Default Duration';

  @override
  String settingsDurationMinutes(int count) {
    return '$count minutes';
  }

  @override
  String get settingsCountdown => 'Countdown';

  @override
  String get settingsCountdownDesc => 'Set a duration, timer counts down';

  @override
  String get settingsStopwatch => 'Stopwatch';

  @override
  String get settingsStopwatchDesc => 'Open-ended, stop manually';

  @override
  String get settingsBellSounds => 'Bell Sounds';

  @override
  String get settingsStartBell => 'Start Bell';

  @override
  String get settingsEndBell => 'End Bell';

  @override
  String get settingsIntervalBell => 'Interval Bell';

  @override
  String get settingsBellNone => 'None';

  @override
  String get settingsBellCustomFile => 'Custom file';

  @override
  String get settingsAudioFileMissing => 'File missing';

  @override
  String get bellSoundBellMeditation => 'Bell Meditation';

  @override
  String get bellSoundBrightTibetanBell => 'Bright Tibetan Bell';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'Flat Tibetan Singing Bowl';

  @override
  String get bellSoundIndianTempleBell => 'Indian Temple Bell';

  @override
  String get bellSoundSingingBell => 'Singing Bell';

  @override
  String get bellSoundTempleBells => 'Temple Bells';

  @override
  String get bellSoundWindChime => 'Wind Chime';

  @override
  String get bellSoundShivaBells => 'Shiva Bells';

  @override
  String get bellSoundHinduTempleBells => 'Hindu Temple Bells';

  @override
  String get bellSoundGhanta => 'Ghanta (Puja Bell)';

  @override
  String get bellSoundBrassBell => 'Brass Bell';

  @override
  String get settingsPickFromDevice => 'Pick from device...';

  @override
  String get settingsEnableInterval => 'Enable Interval Bell';

  @override
  String settingsIntervalEvery(int count) {
    return 'Every $count min';
  }

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsIntervalDuration => 'Interval Duration';

  @override
  String get settingsIntervalSound => 'Interval Sound';

  @override
  String get settingsBgMusic => 'Background Music';

  @override
  String get settingsMusicFile => 'Music File';

  @override
  String get settingsMusicSelected => 'Selected';

  @override
  String get settingsMusicNone => 'None';

  @override
  String get settingsRemoveMusic => 'Remove Background Music';

  @override
  String get settingsTags => 'Tags';

  @override
  String get settingsAddTag => '+ Add';

  @override
  String get settingsAddTagTitle => 'Add Tag';

  @override
  String get settingsAddTagHint => 'e.g., focused';

  @override
  String get settingsQuotes => 'Quotes';

  @override
  String get settingsAddCustomQuote => 'Add Custom Quote';

  @override
  String settingsUserQuotes(int count) {
    return '$count user quotes';
  }

  @override
  String get settingsData => 'Data';

  @override
  String get settingsExport => 'Export Data';

  @override
  String get settingsExportDesc =>
      'Save or share your sessions & config as JSON';

  @override
  String get settingsImport => 'Import Data';

  @override
  String get settingsImportDesc => 'Load from a Citta JSON export file';

  @override
  String get settingsImportReplaceMsg =>
      'Replace all existing data, or merge with current data?';

  @override
  String get settingsMerge => 'Merge';

  @override
  String get settingsReplaceAll => 'Replace All';

  @override
  String get settingsImportSuccess => 'Data imported successfully';

  @override
  String get settingsImportError => 'Invalid import file';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsExportChooseTitle => 'Export Data';

  @override
  String get settingsExportChooseMsg => 'Export as plain JSON, or encrypted?';

  @override
  String get settingsExportChoosePlain => 'Plain JSON';

  @override
  String get settingsExportChooseEncrypted => 'Encrypted';

  @override
  String get settingsExportDestMsg =>
      'Save the export to a file on this device, or share it with another app?';

  @override
  String get settingsExportSaveToFile => 'Save to file';

  @override
  String get settingsExportShare => 'Share';

  @override
  String get settingsExportSaved => 'Export saved';

  @override
  String get settingsImportEncryptedTitle => 'Encrypted Export';

  @override
  String get settingsImportEncryptedSubtitle =>
      'Enter the password or recovery key used to encrypt this export.';

  @override
  String get settingsImportEncryptedInputLabel => 'Password or recovery key';

  @override
  String get settingsImportEncryptedSubmitButton => 'Unlock';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'Enter the password or recovery key';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'Incorrect password or recovery key. Please try again.';

  @override
  String get notesTitle => 'Session Notes';

  @override
  String get notesPrompt => 'How was your practice?';

  @override
  String get notesHint =>
      'Write about your experience... (plain text or markdown)';

  @override
  String notesWordCount(int count) {
    return '$count / 500 words';
  }

  @override
  String get notesTags => 'Tags';

  @override
  String get notesDiscardMessage =>
      'Discard your note and tags? The session itself stays saved.';

  @override
  String get notesDiscardConfirm => 'Discard';

  @override
  String get notesKeepEditing => 'Keep editing';

  @override
  String get sessionComplete => 'Session Complete';

  @override
  String get sessionTitle => 'Session';

  @override
  String sessionDateAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get sessionCountdown => 'Countdown';

  @override
  String get sessionStopwatch => 'Stopwatch';

  @override
  String get sessionCompleted => 'Completed';

  @override
  String get sessionNotes => 'Notes';

  @override
  String get sessionNoNotes => 'No notes for this session';

  @override
  String get addQuoteTitle => 'Add Quote';

  @override
  String get addQuoteOriginalText => 'Original Text *';

  @override
  String get addQuoteOriginalHint => 'Enter the quote in original script...';

  @override
  String get addQuoteLanguage => 'Language';

  @override
  String get addQuoteTranslation => 'English Translation *';

  @override
  String get addQuoteTranslationHint => 'Enter the English translation...';

  @override
  String get addQuoteSource => 'Source';

  @override
  String get addQuoteSourceHint => 'e.g., Bhagavad Gita';

  @override
  String get addQuoteReference => 'Reference';

  @override
  String get addQuoteReferenceHint => 'e.g., Chapter 2, Verse 47';

  @override
  String get addQuoteSave => 'Save Quote';

  @override
  String get addQuoteAdded => 'Quote added';

  @override
  String get langEnglish => 'English';

  @override
  String get langHindi => 'Hindi';

  @override
  String get langKannada => 'Kannada';

  @override
  String get langSanskrit => 'Sanskrit';

  @override
  String get langTelugu => 'Telugu';

  @override
  String get langTamil => 'Tamil';

  @override
  String get langMalayalam => 'Malayalam';

  @override
  String get langFrench => 'French';

  @override
  String get langGerman => 'German';

  @override
  String get langJapanese => 'Japanese';

  @override
  String get langHebrew => 'Hebrew';

  @override
  String get langChinese => 'Chinese';

  @override
  String get langMarathi => 'Marathi';

  @override
  String get langGujarati => 'Gujarati';

  @override
  String get langOdia => 'Odia';

  @override
  String get langBengali => 'Bengali';

  @override
  String get langTulu => 'Tulu';

  @override
  String get langKonkani => 'Konkani';

  @override
  String get langUrdu => 'Urdu';

  @override
  String get langItalian => 'Italian';

  @override
  String get langSpanish => 'Spanish';

  @override
  String get langArabic => 'Arabic';

  @override
  String get langRussian => 'Russian';

  @override
  String get langPortuguese => 'Portuguese';

  @override
  String get langMaithili => 'Maithili';

  @override
  String get langAssamese => 'Assamese';

  @override
  String get langPunjabi => 'Punjabi';

  @override
  String get langOther => 'Other';

  @override
  String get preSessionSetup => 'Session Setup';

  @override
  String get timerPaused => 'PAUSED';

  @override
  String get encryptionToggleTitle => 'Encrypt my reflections';

  @override
  String get encryptionToggleSubtitle =>
      'Protect your sessions on this device with a password';

  @override
  String get encryptionPasswordLabel => 'Password';

  @override
  String get encryptionConfirmPasswordLabel => 'Confirm password';

  @override
  String get encryptionEnableButton => 'Enable Encryption';

  @override
  String get encryptionErrorEmpty => 'Enter a password';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'Password must be at least $minLength characters';
  }

  @override
  String get encryptionErrorMismatch => 'Passwords don\'t match';

  @override
  String get encryptionErrorGeneric =>
      'Couldn\'t enable encryption. Please try again.';

  @override
  String get recoveryKeyScreenTitle => 'Save your recovery key';

  @override
  String get recoveryKeyWarning =>
      'This is the only way to recover your data if you forget your password. If you lose both, your data is permanently unrecoverable.';

  @override
  String get recoveryKeyCopyButton => 'Copy';

  @override
  String get recoveryKeyShareButton => 'Share';

  @override
  String get recoveryKeyAckLabel =>
      'I\'ve saved my recovery key in a safe place';

  @override
  String get recoveryKeyContinueButton => 'Continue';

  @override
  String get recoveryKeyErrorGeneric =>
      'Couldn\'t generate a recovery key. Please try again.';

  @override
  String get unlockTitle => 'Unlock Citta';

  @override
  String get unlockSubtitle =>
      'Enter your password or recovery key to access your reflections.';

  @override
  String get unlockInputLabel => 'Password or recovery key';

  @override
  String get unlockSubmitButton => 'Unlock';

  @override
  String get unlockErrorEmpty => 'Enter your password or recovery key';

  @override
  String get unlockErrorGeneric =>
      'Incorrect password or recovery key. Please try again.';

  @override
  String get unlockErrorCorrupted =>
      'Your encrypted data couldn\'t be read. It may be damaged.';

  @override
  String get settingsEncryptionTitle => 'Encryption';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'Your sessions are encrypted on this device';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'Protect your sessions with a password';

  @override
  String get enableEncryptionScreenTitle => 'Enable Encryption';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'Disable encryption?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'Your sessions will be stored as plain text on this device again.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'Disable';

  @override
  String get settingsEncryptionDisableError =>
      'Couldn\'t disable encryption. Please try again.';

  @override
  String get settingsChangePasswordTitle => 'Change Password';

  @override
  String get settingsChangePasswordSubtitle =>
      'Update the password protecting your sessions';

  @override
  String get changePasswordScreenTitle => 'Change Password';

  @override
  String get changePasswordCurrentLabel => 'Current password';

  @override
  String get changePasswordNewLabel => 'New password';

  @override
  String get changePasswordConfirmLabel => 'Confirm new password';

  @override
  String get changePasswordSubmitButton => 'Change Password';

  @override
  String get changePasswordErrorEmpty => 'Enter your current and new passwords';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'New password must be at least $minLength characters';
  }

  @override
  String get changePasswordErrorMismatch => 'New passwords don\'t match';

  @override
  String get changePasswordErrorWrongCurrent => 'Current password is incorrect';

  @override
  String get changePasswordErrorGeneric =>
      'Couldn\'t change password. Please try again.';

  @override
  String get changePasswordSuccess => 'Password changed successfully';
}
