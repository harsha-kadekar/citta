// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionSave => 'সংরক্ষণ';

  @override
  String get actionSkip => 'বাদ দাও';

  @override
  String get actionContinue => 'চালিয়ে যাও';

  @override
  String get actionDelete => 'মুছুন';

  @override
  String get actionAdd => 'যোগ করুন';

  @override
  String get actionBegin => 'শুরু করুন';

  @override
  String get navDhyana => 'ধ্যান';

  @override
  String get navHistory => 'ইতিহাস';

  @override
  String get navStats => 'পরিসংখ্যান';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get splashGreeting => 'নমস্কার';

  @override
  String splashGreetingWithName(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String get splashTapToBegin => 'শুরু করতে ট্যাপ করুন';

  @override
  String get welcomeTitle => 'Citta তে স্বাগতম';

  @override
  String get welcomeNameHint => 'আপনার নাম লিখুন';

  @override
  String get firstTimeSetupSubtitle => 'শুরু করার আগে চলুন কিছু জিনিস সেট করি।';

  @override
  String get firstTimeSetupThemeSectionTitle => 'আপনার থিম বেছে নিন';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'আপনার প্রতিফলনের জন্য এনক্রিপশন ইতিমধ্যে সক্রিয় আছে।';

  @override
  String get firstTimeSetupContinueButton => 'শুরু করুন';

  @override
  String get homeBegin => 'শুরু করুন';

  @override
  String get homeCountdown => 'কাউন্টডাউন';

  @override
  String get homeStopwatch => 'স্টপওয়াচ';

  @override
  String get homeMin => 'মি';

  @override
  String get historyTitle => 'ইতিহাস';

  @override
  String historySelected(int count) {
    return '$countটি নির্বাচিত';
  }

  @override
  String get historyDeleteTitle => 'সেশন মুছুন';

  @override
  String historyDeleteConfirm(int count) {
    return '$countটি সেশন মুছবেন? এটি আর ফেরানো যাবে না।';
  }

  @override
  String get historyFilterAll => 'সব';

  @override
  String get historyEmpty => 'এখনও কোনো সেশন নেই';

  @override
  String get historyEmptyHint => 'প্রথম ধ্যান সেশন সম্পূর্ণ করুন\nএখানে দেখতে';

  @override
  String get statsTitle => 'পরিসংখ্যান';

  @override
  String get statsToggleCalendar => 'ক্যালেন্ডার ভিউ পাল্টান';

  @override
  String get statsCurrentStreak => 'বর্তমান ধারা';

  @override
  String get statsLongestStreak => 'দীর্ঘতম ধারা';

  @override
  String get statsTotalSessions => 'মোট সেশন';

  @override
  String get statsAverage => 'গড়';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'দিন',
      one: 'দিন',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsProfile => 'প্রোফাইল';

  @override
  String get settingsName => 'নাম';

  @override
  String get settingsNameNotSet => 'সেট করা হয়নি';

  @override
  String get settingsEditName => 'নাম সম্পাদনা';

  @override
  String get settingsAppearance => 'চেহারা';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get settingsThemeDark => 'গাঢ়';

  @override
  String get settingsThemeLight => 'হালকা';

  @override
  String get settingsThemeSystem => 'সিস্টেম';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get settingsColorPalette => 'রঙের প্যালেট';

  @override
  String get paletteSage => 'সেজ সবুজ';

  @override
  String get paletteOcean => 'মহাসাগর';

  @override
  String get paletteLavender => 'ল্যাভেন্ডার';

  @override
  String get paletteClay => 'কাদামাটি';

  @override
  String get paletteSlate => 'স্লেট';

  @override
  String get paletteAmber => 'অ্যাম্বার';

  @override
  String get paletteForest => 'অরণ্য';

  @override
  String get paletteHoysala => 'হোয়সল';

  @override
  String get paletteRangoli => 'রঙ্গোলি';

  @override
  String get paletteIlkal => 'ইলকল';

  @override
  String get settingsLanguageSystem => 'সিস্টেম ডিফল্ট';

  @override
  String get settingsTimer => 'টাইমার';

  @override
  String get settingsDefaultMode => 'ডিফল্ট মোড';

  @override
  String get settingsDefaultDuration => 'ডিফল্ট সময়কাল';

  @override
  String settingsDurationMinutes(int count) {
    return '$count মিনিট';
  }

  @override
  String get settingsCountdown => 'কাউন্টডাউন';

  @override
  String get settingsCountdownDesc =>
      'সময়কাল ঠিক করুন, টাইমার উল্টো দিকে গুনবে';

  @override
  String get settingsStopwatch => 'স্টপওয়াচ';

  @override
  String get settingsStopwatchDesc => 'সময়সীমা ছাড়া, নিজে থামান';

  @override
  String get settingsBellSounds => 'ঘণ্টার শব্দ';

  @override
  String get settingsStartBell => 'শুরুর ঘণ্টা';

  @override
  String get settingsEndBell => 'শেষের ঘণ্টা';

  @override
  String get settingsIntervalBell => 'বিরতির ঘণ্টা';

  @override
  String get settingsBellNone => 'কোনোটি নয়';

  @override
  String get settingsBellCustomFile => 'নিজস্ব ফাইল';

  @override
  String get settingsAudioFileMissing => 'ফাইল পাওয়া যাচ্ছে না';

  @override
  String get bellSoundBellMeditation => 'ধ্যানের ঘণ্টা';

  @override
  String get bellSoundBrightTibetanBell => 'উজ্জ্বল তিব্বতি ঘণ্টা';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'চ্যাপ্টা তিব্বতি গায়ন বাটি';

  @override
  String get bellSoundIndianTempleBell => 'ভারতীয় মন্দিরের ঘণ্টা';

  @override
  String get bellSoundSingingBell => 'গায়ন ঘণ্টা';

  @override
  String get bellSoundTempleBells => 'মন্দিরের ঘণ্টাগুলি';

  @override
  String get bellSoundWindChime => 'হাওয়ার ঘণ্টি';

  @override
  String get bellSoundShivaBells => 'শিবের ঘণ্টাগুলি';

  @override
  String get bellSoundHinduTempleBells => 'হিন্দু মন্দিরের ঘণ্টাগুলি';

  @override
  String get bellSoundGhanta => 'ঘণ্টা (পূজার ঘণ্টা)';

  @override
  String get bellSoundBrassBell => 'পিতলের ঘণ্টা';

  @override
  String get settingsPickFromDevice => 'ডিভাইস থেকে বেছে নিন...';

  @override
  String get settingsEnableInterval => 'বিরতির ঘণ্টা চালু করুন';

  @override
  String settingsIntervalEvery(int count) {
    return 'প্রতি $count মিনিটে';
  }

  @override
  String get settingsOff => 'বন্ধ';

  @override
  String get settingsIntervalDuration => 'বিরতির সময়কাল';

  @override
  String get settingsIntervalSound => 'বিরতির শব্দ';

  @override
  String get settingsBgMusic => 'পটভূমি সংগীত';

  @override
  String get settingsMusicFile => 'সংগীত ফাইল';

  @override
  String get settingsMusicSelected => 'নির্বাচিত';

  @override
  String get settingsMusicNone => 'কোনোটি নয়';

  @override
  String get settingsRemoveMusic => 'পটভূমি সংগীত সরান';

  @override
  String get settingsTags => 'ট্যাগ';

  @override
  String get settingsAddTag => '+ যোগ করুন';

  @override
  String get settingsAddTagTitle => 'ট্যাগ যোগ করুন';

  @override
  String get settingsAddTagHint => 'যেমন, মনোযোগী';

  @override
  String get settingsQuotes => 'উদ্ধৃতি';

  @override
  String get settingsAddCustomQuote => 'নিজস্ব উদ্ধৃতি যোগ করুন';

  @override
  String settingsUserQuotes(int count) {
    return '$countটি নিজস্ব উদ্ধৃতি';
  }

  @override
  String get settingsData => 'ডেটা';

  @override
  String get settingsExport => 'ডেটা রপ্তানি';

  @override
  String get settingsExportDesc =>
      'আপনার সেশন ও সেটিংস JSON হিসেবে সংরক্ষণ বা শেয়ার করুন';

  @override
  String get settingsImport => 'ডেটা আমদানি';

  @override
  String get settingsImportDesc => 'Citta JSON রপ্তানি ফাইল থেকে লোড করুন';

  @override
  String get settingsImportReplaceMsg =>
      'সব বিদ্যমান ডেটা প্রতিস্থাপন করবেন, নাকি বর্তমান ডেটার সঙ্গে মার্জ করবেন?';

  @override
  String get settingsMerge => 'মার্জ করুন';

  @override
  String get settingsReplaceAll => 'সব প্রতিস্থাপন করুন';

  @override
  String get settingsImportSuccess => 'ডেটা সফলভাবে আমদানি হয়েছে';

  @override
  String get settingsImportError => 'অবৈধ ফাইল';

  @override
  String settingsExportFailed(String error) {
    return 'রপ্তানি ব্যর্থ: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ডেটা এক্সপোর্ট করুন';

  @override
  String get settingsExportChooseMsg =>
      'সাধারণ JSON হিসেবে এক্সপোর্ট করবেন, নাকি এনক্রিপ্টেড?';

  @override
  String get settingsExportChoosePlain => 'সাধারণ JSON';

  @override
  String get settingsExportChooseEncrypted => 'এনক্রিপ্টেড';

  @override
  String get settingsExportDestMsg =>
      'এক্সপোর্টটি এই ডিভাইসের একটি ফাইলে সংরক্ষণ করবেন, নাকি অন্য অ্যাপের সাথে শেয়ার করবেন?';

  @override
  String get settingsExportSaveToFile => 'ফাইলে সংরক্ষণ করুন';

  @override
  String get settingsExportShare => 'শেয়ার করুন';

  @override
  String get settingsExportSaved => 'এক্সপোর্ট সংরক্ষিত হয়েছে';

  @override
  String get settingsImportEncryptedTitle => 'এনক্রিপ্টেড এক্সপোর্ট';

  @override
  String get settingsImportEncryptedSubtitle =>
      'এই এক্সপোর্ট এনক্রিপ্ট করতে ব্যবহৃত পাসওয়ার্ড বা রিকভারি কী লিখুন।';

  @override
  String get settingsImportEncryptedInputLabel => 'পাসওয়ার্ড বা রিকভারি কী';

  @override
  String get settingsImportEncryptedSubmitButton => 'আনলক করুন';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'পাসওয়ার্ড বা রিকভারি কী লিখুন';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ভুল পাসওয়ার্ড বা রিকভারি কী। আবার চেষ্টা করুন।';

  @override
  String get notesTitle => 'সেশন নোট';

  @override
  String get notesPrompt => 'আপনার অনুশীলন কেমন ছিল?';

  @override
  String get notesHint => 'আপনার অভিজ্ঞতা লিখুন...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 শব্দ';
  }

  @override
  String get notesTags => 'ট্যাগ';

  @override
  String get notesDiscardMessage =>
      'আপনার নোট ও ট্যাগ বাদ দেবেন? সেশনটি নিজে সংরক্ষিতই থাকবে।';

  @override
  String get notesDiscardConfirm => 'বাদ দিন';

  @override
  String get notesKeepEditing => 'সম্পাদনা চালিয়ে যান';

  @override
  String get sessionComplete => 'সেশন সম্পূর্ণ';

  @override
  String get sessionTitle => 'সেশন';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'কাউন্টডাউন';

  @override
  String get sessionStopwatch => 'স্টপওয়াচ';

  @override
  String get sessionCompleted => 'সম্পূর্ণ';

  @override
  String get sessionNotes => 'নোট';

  @override
  String get sessionNoNotes => 'এই সেশনের কোনো নোট নেই';

  @override
  String get addQuoteTitle => 'উদ্ধৃতি যোগ করুন';

  @override
  String get addQuoteOriginalText => 'মূল পাঠ্য *';

  @override
  String get addQuoteOriginalHint => 'উদ্ধৃতিটি মূল লিপিতে লিখুন...';

  @override
  String get addQuoteLanguage => 'ভাষা';

  @override
  String get addQuoteTranslation => 'ইংরেজি অনুবাদ *';

  @override
  String get addQuoteTranslationHint => 'ইংরেজি অনুবাদ লিখুন...';

  @override
  String get addQuoteSource => 'উৎস';

  @override
  String get addQuoteSourceHint => 'যেমন, ভগবদ্গীতা';

  @override
  String get addQuoteReference => 'সূত্র';

  @override
  String get addQuoteReferenceHint => 'যেমন, অধ্যায় 2, শ্লোক 47';

  @override
  String get addQuoteSave => 'উদ্ধৃতি সংরক্ষণ করুন';

  @override
  String get addQuoteAdded => 'উদ্ধৃতি যোগ করা হয়েছে';

  @override
  String get langEnglish => 'ইংরেজি';

  @override
  String get langHindi => 'হিন্দি';

  @override
  String get langKannada => 'কন্নড';

  @override
  String get langSanskrit => 'সংস্কৃত';

  @override
  String get langTelugu => 'তেলুগু';

  @override
  String get langTamil => 'তামিল';

  @override
  String get langMalayalam => 'মালয়ালম';

  @override
  String get langFrench => 'ফরাসি';

  @override
  String get langGerman => 'জার্মান';

  @override
  String get langJapanese => 'জাপানি';

  @override
  String get langHebrew => 'হিব্রু';

  @override
  String get langChinese => 'চীনা';

  @override
  String get langMarathi => 'মারাঠি';

  @override
  String get langGujarati => 'গুজরাটি';

  @override
  String get langOdia => 'ওড়িয়া';

  @override
  String get langBengali => 'বাংলা';

  @override
  String get langTulu => 'তুলু';

  @override
  String get langKonkani => 'কোঙ্কণি';

  @override
  String get langUrdu => 'উর্দু';

  @override
  String get langItalian => 'ইতালীয়';

  @override
  String get langSpanish => 'স্প্যানিশ';

  @override
  String get langArabic => 'আরবি';

  @override
  String get langRussian => 'রাশিয়ান';

  @override
  String get langPortuguese => 'পর্তুগিজ';

  @override
  String get langMaithili => 'মৈথিলি';

  @override
  String get langAssamese => 'অসমিয়া';

  @override
  String get langPunjabi => 'পাঞ্জাবি';

  @override
  String get langOther => 'অন্যান্য';

  @override
  String get preSessionSetup => 'সেশন সেটআপ';

  @override
  String get timerPaused => 'বিরতি';

  @override
  String get encryptionToggleTitle => 'আমার প্রতিফলন এনক্রিপ্ট করুন';

  @override
  String get encryptionToggleSubtitle =>
      'এই ডিভাইসে আপনার সেশনগুলো পাসওয়ার্ড দিয়ে সুরক্ষিত করুন';

  @override
  String get encryptionPasswordLabel => 'পাসওয়ার্ড';

  @override
  String get encryptionConfirmPasswordLabel => 'পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get encryptionEnableButton => 'এনক্রিপশন সক্রিয় করুন';

  @override
  String get encryptionErrorEmpty => 'একটি পাসওয়ার্ড লিখুন';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'পাসওয়ার্ড অন্তত $minLength অক্ষরের হতে হবে';
  }

  @override
  String get encryptionErrorMismatch => 'পাসওয়ার্ড মিলছে না';

  @override
  String get encryptionErrorGeneric =>
      'এনক্রিপশন সক্রিয় করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get recoveryKeyScreenTitle => 'আপনার রিকভারি কী সংরক্ষণ করুন';

  @override
  String get recoveryKeyWarning =>
      'আপনি পাসওয়ার্ড ভুলে গেলে এটিই আপনার ডেটা পুনরুদ্ধারের একমাত্র উপায়। দুটোই হারালে, আপনার ডেটা স্থায়ীভাবে অপ্রাপ্য হয়ে যাবে।';

  @override
  String get recoveryKeyCopyButton => 'কপি করুন';

  @override
  String get recoveryKeyShareButton => 'শেয়ার করুন';

  @override
  String get recoveryKeyAckLabel =>
      'আমি আমার রিকভারি কী একটি নিরাপদ জায়গায় সংরক্ষণ করেছি';

  @override
  String get recoveryKeyContinueButton => 'চালিয়ে যান';

  @override
  String get recoveryKeyErrorGeneric =>
      'রিকভারি কী তৈরি করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get unlockTitle => 'Citta আনলক করুন';

  @override
  String get unlockSubtitle =>
      'আপনার প্রতিফলন দেখতে পাসওয়ার্ড বা রিকভারি কী লিখুন।';

  @override
  String get unlockInputLabel => 'পাসওয়ার্ড বা রিকভারি কী';

  @override
  String get unlockSubmitButton => 'আনলক করুন';

  @override
  String get unlockErrorEmpty => 'আপনার পাসওয়ার্ড বা রিকভারি কী লিখুন';

  @override
  String get unlockErrorGeneric =>
      'ভুল পাসওয়ার্ড বা রিকভারি কী। আবার চেষ্টা করুন।';

  @override
  String get unlockErrorCorrupted =>
      'আপনার এনক্রিপ্টেড ডেটা পড়া যায়নি। এটি ক্ষতিগ্রস্ত হতে পারে।';

  @override
  String get settingsEncryptionTitle => 'এনক্রিপশন';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'আপনার সেশনগুলো এই ডিভাইসে এনক্রিপ্টেড আছে';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'পাসওয়ার্ড দিয়ে আপনার সেশনগুলো সুরক্ষিত করুন';

  @override
  String get enableEncryptionScreenTitle => 'এনক্রিপশন সক্রিয় করুন';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'এনক্রিপশন নিষ্ক্রিয় করবেন?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'আপনার সেশনগুলো এই ডিভাইসে আবার প্লেইন টেক্সট হিসেবে সংরক্ষিত হবে।';

  @override
  String get settingsEncryptionDisableConfirmButton => 'নিষ্ক্রিয় করুন';

  @override
  String get settingsEncryptionDisableError =>
      'এনক্রিপশন নিষ্ক্রিয় করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get settingsChangePasswordTitle => 'পাসওয়ার্ড পরিবর্তন করুন';

  @override
  String get settingsChangePasswordSubtitle =>
      'আপনার সেশন সুরক্ষাকারী পাসওয়ার্ড আপডেট করুন';

  @override
  String get changePasswordScreenTitle => 'পাসওয়ার্ড পরিবর্তন করুন';

  @override
  String get changePasswordCurrentLabel => 'বর্তমান পাসওয়ার্ড';

  @override
  String get changePasswordNewLabel => 'নতুন পাসওয়ার্ড';

  @override
  String get changePasswordConfirmLabel => 'নতুন পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get changePasswordSubmitButton => 'পাসওয়ার্ড পরিবর্তন করুন';

  @override
  String get changePasswordErrorEmpty =>
      'আপনার বর্তমান এবং নতুন পাসওয়ার্ড লিখুন';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'নতুন পাসওয়ার্ড অন্তত $minLength অক্ষরের হতে হবে';
  }

  @override
  String get changePasswordErrorMismatch => 'নতুন পাসওয়ার্ড মিলছে না';

  @override
  String get changePasswordErrorWrongCurrent => 'বর্তমান পাসওয়ার্ড ভুল';

  @override
  String get changePasswordErrorGeneric =>
      'পাসওয়ার্ড পরিবর্তন করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get changePasswordSuccess => 'পাসওয়ার্ড সফলভাবে পরিবর্তিত হয়েছে';
}
