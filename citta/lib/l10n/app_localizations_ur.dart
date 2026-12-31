// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get actionCancel => 'منسوخ';

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionSkip => 'چھوڑیں';

  @override
  String get actionContinue => 'جاری رکھیں';

  @override
  String get actionDelete => 'حذف کریں';

  @override
  String get actionAdd => 'شامل کریں';

  @override
  String get actionBegin => 'شروع کریں';

  @override
  String get navDhyana => 'دھیان';

  @override
  String get navHistory => 'تاریخ';

  @override
  String get navStats => 'اعداد و شمار';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get splashGreeting => 'نمسکار';

  @override
  String splashGreetingWithName(String name) {
    return 'نمسکار، $name';
  }

  @override
  String get splashTapToBegin => 'شروع کرنے کے لیے ٹیپ کریں';

  @override
  String get welcomeTitle => 'Citta میں خوش آمدید';

  @override
  String get welcomeNameHint => 'اپنا نام درج کریں';

  @override
  String get firstTimeSetupSubtitle =>
      'شروع کرنے سے پہلے آئیے کچھ چیزیں سیٹ کر لیں۔';

  @override
  String get firstTimeSetupThemeSectionTitle => 'اپنی تھیم منتخب کریں';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'آپ کے مراقبوں کے لیے خفیہ کاری پہلے سے فعال ہے۔';

  @override
  String get firstTimeSetupContinueButton => 'شروع کریں';

  @override
  String get homeBegin => 'شروع کریں';

  @override
  String get homeCountdown => 'الٹی گنتی';

  @override
  String get homeStopwatch => 'اسٹاپ واچ';

  @override
  String get homeMin => 'منٹ';

  @override
  String get historyTitle => 'تاریخ';

  @override
  String historySelected(int count) {
    return '$count منتخب';
  }

  @override
  String get historyDeleteTitle => 'سیشن حذف کریں';

  @override
  String historyDeleteConfirm(int count) {
    return '$count سیشن حذف کریں؟ یہ عمل واپس نہیں ہو سکتا۔';
  }

  @override
  String get historyFilterAll => 'سب';

  @override
  String get historyEmpty => 'ابھی تک کوئی سیشن نہیں';

  @override
  String get historyEmptyHint =>
      'اپنا پہلا دھیان سیشن مکمل کریں\nیہاں دیکھنے کے لیے';

  @override
  String get statsTitle => 'اعداد و شمار';

  @override
  String get statsToggleCalendar => 'کیلنڈر منظر تبدیل کریں';

  @override
  String get statsCurrentStreak => 'موجودہ سلسلہ';

  @override
  String get statsLongestStreak => 'طویل ترین سلسلہ';

  @override
  String get statsTotalSessions => 'کل سیشن';

  @override
  String get statsAverage => 'اوسط';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دن',
      one: 'دن',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsProfile => 'پروفائل';

  @override
  String get settingsName => 'نام';

  @override
  String get settingsNameNotSet => 'مقرر نہیں';

  @override
  String get settingsEditName => 'نام میں ترمیم کریں';

  @override
  String get settingsAppearance => 'ظاہری شکل';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get settingsThemeDark => 'گہرا';

  @override
  String get settingsThemeLight => 'ہلکا';

  @override
  String get settingsThemeSystem => 'سسٹم';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsColorPalette => 'رنگ پیلیٹ';

  @override
  String get paletteSage => 'سیج سبز';

  @override
  String get paletteOcean => 'سمندر';

  @override
  String get paletteLavender => 'لیونڈر';

  @override
  String get paletteClay => 'چکنی مٹی';

  @override
  String get paletteSlate => 'سلیٹ';

  @override
  String get paletteAmber => 'کہربا';

  @override
  String get paletteForest => 'جنگل';

  @override
  String get paletteHoysala => 'ہوئسل';

  @override
  String get paletteRangoli => 'رنگولی';

  @override
  String get paletteIlkal => 'اِلکل';

  @override
  String get settingsLanguageSystem => 'سسٹم ڈیفالٹ';

  @override
  String get settingsTimer => 'ٹائمر';

  @override
  String get settingsDefaultMode => 'طے شدہ موڈ';

  @override
  String get settingsDefaultDuration => 'طے شدہ دورانیہ';

  @override
  String settingsDurationMinutes(int count) {
    return '$count منٹ';
  }

  @override
  String get settingsCountdown => 'الٹی گنتی';

  @override
  String get settingsCountdownDesc =>
      'دورانیہ مقرر کریں، ٹائمر الٹی گنتی کرے گا';

  @override
  String get settingsStopwatch => 'اسٹاپ واچ';

  @override
  String get settingsStopwatchDesc => 'بغیر حد کے، خود روکیں';

  @override
  String get settingsBellSounds => 'گھنٹی کی آوازیں';

  @override
  String get settingsStartBell => 'آغاز کی گھنٹی';

  @override
  String get settingsEndBell => 'اختتام کی گھنٹی';

  @override
  String get settingsIntervalBell => 'وقفے کی گھنٹی';

  @override
  String get settingsBellNone => 'کوئی نہیں';

  @override
  String get settingsBellCustomFile => 'اپنی فائل';

  @override
  String get settingsAudioFileMissing => 'فائل نہیں ملی';

  @override
  String get bellSoundBellMeditation => 'مراقبے کی گھنٹی';

  @override
  String get bellSoundBrightTibetanBell => 'روشن تبتی گھنٹی';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'چپٹا تبتی گانے والا پیالہ';

  @override
  String get bellSoundIndianTempleBell => 'ہندوستانی مندر کی گھنٹی';

  @override
  String get bellSoundSingingBell => 'گاتی گھنٹی';

  @override
  String get bellSoundTempleBells => 'مندر کی گھنٹیاں';

  @override
  String get bellSoundWindChime => 'ہوا کی گھنٹیاں';

  @override
  String get bellSoundShivaBells => 'شیو کی گھنٹیاں';

  @override
  String get bellSoundHinduTempleBells => 'ہندو مندر کی گھنٹیاں';

  @override
  String get bellSoundGhanta => 'گھنٹا (پوجا کی گھنٹی)';

  @override
  String get bellSoundBrassBell => 'پیتل کی گھنٹی';

  @override
  String get settingsPickFromDevice => 'ڈیوائس سے منتخب کریں...';

  @override
  String get settingsEnableInterval => 'وقفے کی گھنٹی فعال کریں';

  @override
  String settingsIntervalEvery(int count) {
    return 'ہر $count منٹ';
  }

  @override
  String get settingsOff => 'بند';

  @override
  String get settingsIntervalDuration => 'وقفے کا دورانیہ';

  @override
  String get settingsIntervalSound => 'وقفے کی آواز';

  @override
  String get settingsBgMusic => 'پس منظر موسیقی';

  @override
  String get settingsMusicFile => 'موسیقی فائل';

  @override
  String get settingsMusicSelected => 'منتخب شدہ';

  @override
  String get settingsMusicNone => 'کوئی نہیں';

  @override
  String get settingsRemoveMusic => 'پس منظر موسیقی ہٹائیں';

  @override
  String get settingsTags => 'ٹیگز';

  @override
  String get settingsAddTag => '+ شامل کریں';

  @override
  String get settingsAddTagTitle => 'ٹیگ شامل کریں';

  @override
  String get settingsAddTagHint => 'مثلاً، یکسو';

  @override
  String get settingsQuotes => 'اقتباسات';

  @override
  String get settingsAddCustomQuote => 'اپنا اقتباس شامل کریں';

  @override
  String settingsUserQuotes(int count) {
    return '$count اپنے اقتباسات';
  }

  @override
  String get settingsData => 'ڈیٹا';

  @override
  String get settingsExport => 'ڈیٹا برآمد کریں';

  @override
  String get settingsExportDesc =>
      'اپنے سیشنز اور ترتیبات JSON کے طور پر محفوظ یا شیئر کریں';

  @override
  String get settingsImport => 'ڈیٹا درآمد کریں';

  @override
  String get settingsImportDesc => 'Citta کی JSON برآمدی فائل سے لوڈ کریں';

  @override
  String get settingsImportReplaceMsg =>
      'تمام موجودہ ڈیٹا بدل دیں، یا موجودہ ڈیٹا کے ساتھ ضم کریں؟';

  @override
  String get settingsMerge => 'ضم کریں';

  @override
  String get settingsReplaceAll => 'سب بدلیں';

  @override
  String get settingsImportSuccess => 'ڈیٹا کامیابی سے درآمد ہوا';

  @override
  String get settingsImportError => 'غلط فائل';

  @override
  String settingsExportFailed(String error) {
    return 'برآمد ناکام: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ڈیٹا ایکسپورٹ کریں';

  @override
  String get settingsExportChooseMsg =>
      'عام JSON کے طور پر ایکسپورٹ کریں، یا خفیہ کردہ؟';

  @override
  String get settingsExportChoosePlain => 'عام JSON';

  @override
  String get settingsExportChooseEncrypted => 'خفیہ کردہ';

  @override
  String get settingsExportDestMsg =>
      'ایکسپورٹ کو اس ڈیوائس پر کسی فائل میں محفوظ کریں، یا کسی دوسری ایپ کے ساتھ شیئر کریں؟';

  @override
  String get settingsExportSaveToFile => 'فائل میں محفوظ کریں';

  @override
  String get settingsExportShare => 'شیئر کریں';

  @override
  String get settingsExportSaved => 'ایکسپورٹ محفوظ ہو گیا';

  @override
  String get settingsImportEncryptedTitle => 'خفیہ کردہ ایکسپورٹ';

  @override
  String get settingsImportEncryptedSubtitle =>
      'یہ ایکسپورٹ خفیہ کرنے کے لیے استعمال ہونے والا پاس ورڈ یا ریکوری کی درج کریں۔';

  @override
  String get settingsImportEncryptedInputLabel => 'پاس ورڈ یا ریکوری کی';

  @override
  String get settingsImportEncryptedSubmitButton => 'ان لاک کریں';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'پاس ورڈ یا ریکوری کی درج کریں';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'غلط پاس ورڈ یا ریکوری کی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get notesTitle => 'سیشن نوٹس';

  @override
  String get notesPrompt => 'آپ کی مشق کیسی رہی؟';

  @override
  String get notesHint => 'اپنا تجربہ لکھیں...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 الفاظ';
  }

  @override
  String get notesTags => 'ٹیگز';

  @override
  String get notesDiscardMessage =>
      'اپنا نوٹ اور ٹیگز رد کریں؟ سیشن خود محفوظ رہے گا۔';

  @override
  String get notesDiscardConfirm => 'رد کریں';

  @override
  String get notesKeepEditing => 'ترمیم جاری رکھیں';

  @override
  String get sessionComplete => 'سیشن مکمل';

  @override
  String get sessionTitle => 'سیشن';

  @override
  String sessionDateAt(String date, String time) {
    return '$date کو $time';
  }

  @override
  String get sessionCountdown => 'الٹی گنتی';

  @override
  String get sessionStopwatch => 'اسٹاپ واچ';

  @override
  String get sessionCompleted => 'مکمل';

  @override
  String get sessionNotes => 'نوٹس';

  @override
  String get sessionNoNotes => 'اس سیشن کے لیے کوئی نوٹس نہیں';

  @override
  String get addQuoteTitle => 'اقتباس شامل کریں';

  @override
  String get addQuoteOriginalText => 'اصل متن *';

  @override
  String get addQuoteOriginalHint => 'اقتباس اصل رسم الخط میں درج کریں...';

  @override
  String get addQuoteLanguage => 'زبان';

  @override
  String get addQuoteTranslation => 'انگریزی ترجمہ *';

  @override
  String get addQuoteTranslationHint => 'انگریزی ترجمہ درج کریں...';

  @override
  String get addQuoteSource => 'ماخذ';

  @override
  String get addQuoteSourceHint => 'مثلاً، بھگوت گیتا';

  @override
  String get addQuoteReference => 'حوالہ';

  @override
  String get addQuoteReferenceHint => 'مثلاً، باب 2، شلوک 47';

  @override
  String get addQuoteSave => 'اقتباس محفوظ کریں';

  @override
  String get addQuoteAdded => 'اقتباس شامل ہو گیا';

  @override
  String get langEnglish => 'انگریزی';

  @override
  String get langHindi => 'ہندی';

  @override
  String get langKannada => 'کنڑ';

  @override
  String get langSanskrit => 'سنسکرت';

  @override
  String get langTelugu => 'تیلگو';

  @override
  String get langTamil => 'تامل';

  @override
  String get langMalayalam => 'ملیالم';

  @override
  String get langFrench => 'فرانسیسی';

  @override
  String get langGerman => 'جرمن';

  @override
  String get langJapanese => 'جاپانی';

  @override
  String get langHebrew => 'عبرانی';

  @override
  String get langChinese => 'چینی';

  @override
  String get langMarathi => 'مراٹھی';

  @override
  String get langGujarati => 'گجراتی';

  @override
  String get langOdia => 'اوڈیہ';

  @override
  String get langBengali => 'بنگالی';

  @override
  String get langTulu => 'تلو';

  @override
  String get langKonkani => 'کونکنی';

  @override
  String get langUrdu => 'اردو';

  @override
  String get langItalian => 'اطالوی';

  @override
  String get langSpanish => 'ہسپانوی';

  @override
  String get langArabic => 'عربی';

  @override
  String get langRussian => 'روسی';

  @override
  String get langPortuguese => 'پرتگالی';

  @override
  String get langMaithili => 'میتھلی';

  @override
  String get langAssamese => 'آسامی';

  @override
  String get langPunjabi => 'پنجابی';

  @override
  String get langOther => 'دیگر';

  @override
  String get preSessionSetup => 'سیشن سیٹ اپ';

  @override
  String get timerPaused => 'رکا ہوا';

  @override
  String get encryptionToggleTitle => 'میرے مراقبے خفیہ کریں';

  @override
  String get encryptionToggleSubtitle =>
      'اس ڈیوائس پر اپنے سیشنز کو پاس ورڈ سے محفوظ بنائیں';

  @override
  String get encryptionPasswordLabel => 'پاس ورڈ';

  @override
  String get encryptionConfirmPasswordLabel => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get encryptionEnableButton => 'خفیہ کاری فعال کریں';

  @override
  String get encryptionErrorEmpty => 'ایک پاس ورڈ درج کریں';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'پاس ورڈ کم از کم $minLength حروف کا ہونا چاہیے';
  }

  @override
  String get encryptionErrorMismatch => 'پاس ورڈ مماثل نہیں ہیں';

  @override
  String get encryptionErrorGeneric =>
      'خفیہ کاری فعال نہیں کی جا سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get recoveryKeyScreenTitle => 'اپنی ریکوری کی محفوظ کریں';

  @override
  String get recoveryKeyWarning =>
      'اگر آپ اپنا پاس ورڈ بھول جائیں تو یہ آپ کا ڈیٹا واپس حاصل کرنے کا واحد طریقہ ہے۔ اگر آپ دونوں کھو دیں تو آپ کا ڈیٹا مستقل طور پر ناقابل بازیافت ہو جائے گا۔';

  @override
  String get recoveryKeyCopyButton => 'کاپی کریں';

  @override
  String get recoveryKeyShareButton => 'شیئر کریں';

  @override
  String get recoveryKeyAckLabel =>
      'میں نے اپنی ریکوری کی ایک محفوظ جگہ پر رکھ لی ہے';

  @override
  String get recoveryKeyContinueButton => 'جاری رکھیں';

  @override
  String get recoveryKeyErrorGeneric =>
      'ریکوری کی تیار نہیں کی جا سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get unlockTitle => 'Citta ان لاک کریں';

  @override
  String get unlockSubtitle =>
      'اپنے مراقبوں تک رسائی کے لیے اپنا پاس ورڈ یا ریکوری کی درج کریں۔';

  @override
  String get unlockInputLabel => 'پاس ورڈ یا ریکوری کی';

  @override
  String get unlockSubmitButton => 'ان لاک کریں';

  @override
  String get unlockErrorEmpty => 'اپنا پاس ورڈ یا ریکوری کی درج کریں';

  @override
  String get unlockErrorGeneric =>
      'غلط پاس ورڈ یا ریکوری کی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get unlockErrorCorrupted =>
      'آپ کا خفیہ کردہ ڈیٹا پڑھا نہیں جا سکا۔ ہو سکتا ہے یہ خراب ہو۔';

  @override
  String get settingsEncryptionTitle => 'خفیہ کاری';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'آپ کے سیشنز اس ڈیوائس پر خفیہ کردہ ہیں';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'اپنے سیشنز کو پاس ورڈ سے محفوظ بنائیں';

  @override
  String get enableEncryptionScreenTitle => 'خفیہ کاری فعال کریں';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'خفیہ کاری غیر فعال کریں؟';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'آپ کے سیشنز اس ڈیوائس پر دوبارہ سادہ متن کے طور پر محفوظ کیے جائیں گے۔';

  @override
  String get settingsEncryptionDisableConfirmButton => 'غیر فعال کریں';

  @override
  String get settingsEncryptionDisableError =>
      'خفیہ کاری غیر فعال نہیں کی جا سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get settingsChangePasswordTitle => 'پاس ورڈ تبدیل کریں';

  @override
  String get settingsChangePasswordSubtitle =>
      'اپنے سیشنز کی حفاظت کرنے والا پاس ورڈ اپ ڈیٹ کریں';

  @override
  String get changePasswordScreenTitle => 'پاس ورڈ تبدیل کریں';

  @override
  String get changePasswordCurrentLabel => 'موجودہ پاس ورڈ';

  @override
  String get changePasswordNewLabel => 'نیا پاس ورڈ';

  @override
  String get changePasswordConfirmLabel => 'نئے پاس ورڈ کی تصدیق کریں';

  @override
  String get changePasswordSubmitButton => 'پاس ورڈ تبدیل کریں';

  @override
  String get changePasswordErrorEmpty => 'اپنا موجودہ اور نیا پاس ورڈ درج کریں';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'نیا پاس ورڈ کم از کم $minLength حروف کا ہونا چاہیے';
  }

  @override
  String get changePasswordErrorMismatch => 'نئے پاس ورڈ مماثل نہیں ہیں';

  @override
  String get changePasswordErrorWrongCurrent => 'موجودہ پاس ورڈ غلط ہے';

  @override
  String get changePasswordErrorGeneric =>
      'پاس ورڈ تبدیل نہیں کیا جا سکا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get changePasswordSuccess => 'پاس ورڈ کامیابی سے تبدیل ہو گیا';
}
