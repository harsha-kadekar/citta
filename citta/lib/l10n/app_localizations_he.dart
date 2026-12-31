// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get actionCancel => 'ביטול';

  @override
  String get actionSave => 'שמור';

  @override
  String get actionSkip => 'דלג';

  @override
  String get actionContinue => 'המשך';

  @override
  String get actionDelete => 'מחק';

  @override
  String get actionAdd => 'הוסף';

  @override
  String get actionBegin => 'התחל';

  @override
  String get navDhyana => 'דיאנה';

  @override
  String get navHistory => 'היסטוריה';

  @override
  String get navStats => 'סטטיסטיקה';

  @override
  String get navSettings => 'הגדרות';

  @override
  String get splashGreeting => 'נמסקרה';

  @override
  String splashGreetingWithName(String name) {
    return 'נמסקרה, $name';
  }

  @override
  String get splashTapToBegin => 'הקש להתחלה';

  @override
  String get welcomeTitle => 'ברוך הבא ל-Citta';

  @override
  String get welcomeNameHint => 'הזן את שמך';

  @override
  String get firstTimeSetupSubtitle => 'בואו נגדיר כמה דברים לפני שתתחילו.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'בחר את ערכת הנושא שלך';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'ההצפנה כבר מופעלת עבור ההרהורים שלך.';

  @override
  String get firstTimeSetupContinueButton => 'בואו נתחיל';

  @override
  String get homeBegin => 'התחל';

  @override
  String get homeCountdown => 'ספירה לאחור';

  @override
  String get homeStopwatch => 'שעון עצר';

  @override
  String get homeMin => 'דק\'';

  @override
  String get historyTitle => 'היסטוריה';

  @override
  String historySelected(int count) {
    return '$count נבחרו';
  }

  @override
  String get historyDeleteTitle => 'מחק מפגשים';

  @override
  String historyDeleteConfirm(int count) {
    return 'למחוק $count מפגשים? לא ניתן לבטל פעולה זו.';
  }

  @override
  String get historyFilterAll => 'הכל';

  @override
  String get historyEmpty => 'אין עדיין מפגשים';

  @override
  String get historyEmptyHint =>
      'השלם את מפגש הדיאנה הראשון שלך\nכדי לראות אותו כאן';

  @override
  String get statsTitle => 'סטטיסטיקה';

  @override
  String get statsToggleCalendar => 'החלף תצוגת לוח שנה';

  @override
  String get statsCurrentStreak => 'רצף נוכחי';

  @override
  String get statsLongestStreak => 'רצף ארוך ביותר';

  @override
  String get statsTotalSessions => 'סה\"כ מפגשים';

  @override
  String get statsAverage => 'ממוצע';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ימים',
      two: 'ימים',
      one: 'יום',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'הגדרות';

  @override
  String get settingsProfile => 'פרופיל';

  @override
  String get settingsName => 'שם';

  @override
  String get settingsNameNotSet => 'לא הוגדר';

  @override
  String get settingsEditName => 'ערוך שם';

  @override
  String get settingsAppearance => 'מראה';

  @override
  String get settingsTheme => 'ערכת נושא';

  @override
  String get settingsThemeDark => 'כהה';

  @override
  String get settingsThemeLight => 'בהיר';

  @override
  String get settingsThemeSystem => 'מערכת';

  @override
  String get settingsLanguage => 'שפה';

  @override
  String get settingsColorPalette => 'פלטת צבעים';

  @override
  String get paletteSage => 'מרווה';

  @override
  String get paletteOcean => 'אוקיינוס';

  @override
  String get paletteLavender => 'לבנדר';

  @override
  String get paletteClay => 'חימר';

  @override
  String get paletteSlate => 'צפחה';

  @override
  String get paletteAmber => 'ענבר';

  @override
  String get paletteForest => 'יער';

  @override
  String get paletteHoysala => 'הויסאלה';

  @override
  String get paletteRangoli => 'רנגולי';

  @override
  String get paletteIlkal => 'אילקל';

  @override
  String get settingsLanguageSystem => 'ברירת מחדל של המערכת';

  @override
  String get settingsTimer => 'טיימר';

  @override
  String get settingsDefaultMode => 'מצב ברירת מחדל';

  @override
  String get settingsDefaultDuration => 'משך ברירת מחדל';

  @override
  String settingsDurationMinutes(int count) {
    return '$count דקות';
  }

  @override
  String get settingsCountdown => 'ספירה לאחור';

  @override
  String get settingsCountdownDesc => 'הגדר משך, הטיימר סופר לאחור';

  @override
  String get settingsStopwatch => 'שעון עצר';

  @override
  String get settingsStopwatchDesc => 'פתוח, עצירה ידנית';

  @override
  String get settingsBellSounds => 'צלילי פעמון';

  @override
  String get settingsStartBell => 'פעמון פתיחה';

  @override
  String get settingsEndBell => 'פעמון סיום';

  @override
  String get settingsIntervalBell => 'פעמון אינטרוול';

  @override
  String get settingsBellNone => 'ללא';

  @override
  String get settingsBellCustomFile => 'קובץ מותאם אישית';

  @override
  String get settingsAudioFileMissing => 'הקובץ חסר';

  @override
  String get bellSoundBellMeditation => 'פעמון מדיטציה';

  @override
  String get bellSoundBrightTibetanBell => 'פעמון טיבטי בהיר';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'קערה טיבטית מזמרת שטוחה';

  @override
  String get bellSoundIndianTempleBell => 'פעמון מקדש הודי';

  @override
  String get bellSoundSingingBell => 'פעמון מזמר';

  @override
  String get bellSoundTempleBells => 'פעמוני מקדש';

  @override
  String get bellSoundWindChime => 'פעמוני רוח';

  @override
  String get bellSoundShivaBells => 'פעמוני שיווה';

  @override
  String get bellSoundHinduTempleBells => 'פעמוני מקדש הינדי';

  @override
  String get bellSoundGhanta => 'גאנטה (פעמון פוג\'ה)';

  @override
  String get bellSoundBrassBell => 'פעמון פליז';

  @override
  String get settingsPickFromDevice => 'בחר מהמכשיר...';

  @override
  String get settingsEnableInterval => 'הפעל פעמון אינטרוול';

  @override
  String settingsIntervalEvery(int count) {
    return 'כל $count דק\'';
  }

  @override
  String get settingsOff => 'כבוי';

  @override
  String get settingsIntervalDuration => 'משך אינטרוול';

  @override
  String get settingsIntervalSound => 'צליל אינטרוול';

  @override
  String get settingsBgMusic => 'מוזיקת רקע';

  @override
  String get settingsMusicFile => 'קובץ מוזיקה';

  @override
  String get settingsMusicSelected => 'נבחר';

  @override
  String get settingsMusicNone => 'ללא';

  @override
  String get settingsRemoveMusic => 'הסר מוזיקת רקע';

  @override
  String get settingsTags => 'תגיות';

  @override
  String get settingsAddTag => '+ הוסף';

  @override
  String get settingsAddTagTitle => 'הוסף תגית';

  @override
  String get settingsAddTagHint => 'לדוגמה, ממוקד';

  @override
  String get settingsQuotes => 'ציטוטים';

  @override
  String get settingsAddCustomQuote => 'הוסף ציטוט מותאם אישית';

  @override
  String settingsUserQuotes(int count) {
    return '$count ציטוטי משתמש';
  }

  @override
  String get settingsData => 'נתונים';

  @override
  String get settingsExport => 'ייצא נתונים';

  @override
  String get settingsExportDesc => 'שמור או שתף את המפגשים וההגדרות כ-JSON';

  @override
  String get settingsImport => 'ייבא נתונים';

  @override
  String get settingsImportDesc => 'טען מקובץ ייצוא Citta JSON';

  @override
  String get settingsImportReplaceMsg =>
      'החלף את כל הנתונים הקיימים, או מזג עם הנתונים הנוכחיים?';

  @override
  String get settingsMerge => 'מזג';

  @override
  String get settingsReplaceAll => 'החלף הכל';

  @override
  String get settingsImportSuccess => 'הנתונים יובאו בהצלחה';

  @override
  String get settingsImportError => 'קובץ ייבוא לא חוקי';

  @override
  String settingsExportFailed(String error) {
    return 'הייצוא נכשל: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ייצוא נתונים';

  @override
  String get settingsExportChooseMsg => 'לייצא כ-JSON רגיל או מוצפן?';

  @override
  String get settingsExportChoosePlain => 'JSON רגיל';

  @override
  String get settingsExportChooseEncrypted => 'מוצפן';

  @override
  String get settingsExportDestMsg =>
      'לשמור את הייצוא בקובץ במכשיר הזה, או לשתף אותו עם אפליקציה אחרת?';

  @override
  String get settingsExportSaveToFile => 'שמור לקובץ';

  @override
  String get settingsExportShare => 'שתף';

  @override
  String get settingsExportSaved => 'הייצוא נשמר';

  @override
  String get settingsImportEncryptedTitle => 'ייצוא מוצפן';

  @override
  String get settingsImportEncryptedSubtitle =>
      'הזן את הסיסמה או מפתח השחזור ששימש להצפנת ייצוא זה.';

  @override
  String get settingsImportEncryptedInputLabel => 'סיסמה או מפתח שחזור';

  @override
  String get settingsImportEncryptedSubmitButton => 'בטל נעילה';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'הזן את הסיסמה או מפתח השחזור';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'סיסמה או מפתח שחזור שגויים. נסה שוב.';

  @override
  String get notesTitle => 'הערות מפגש';

  @override
  String get notesPrompt => 'איך הייתה התרגול שלך?';

  @override
  String get notesHint => 'כתוב על החוויה שלך...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 מילים';
  }

  @override
  String get notesTags => 'תגיות';

  @override
  String get notesDiscardMessage =>
      'למחוק את ההערה והתגיות? המפגש עצמו נשאר שמור.';

  @override
  String get notesDiscardConfirm => 'מחק';

  @override
  String get notesKeepEditing => 'המשך לערוך';

  @override
  String get sessionComplete => 'המפגש הסתיים';

  @override
  String get sessionTitle => 'מפגש';

  @override
  String sessionDateAt(String date, String time) {
    return '$date בשעה $time';
  }

  @override
  String get sessionCountdown => 'ספירה לאחור';

  @override
  String get sessionStopwatch => 'שעון עצר';

  @override
  String get sessionCompleted => 'הושלם';

  @override
  String get sessionNotes => 'הערות';

  @override
  String get sessionNoNotes => 'אין הערות למפגש זה';

  @override
  String get addQuoteTitle => 'הוסף ציטוט';

  @override
  String get addQuoteOriginalText => 'טקסט מקורי *';

  @override
  String get addQuoteOriginalHint => 'הזן את הציטוט בכתב המקורי...';

  @override
  String get addQuoteLanguage => 'שפה';

  @override
  String get addQuoteTranslation => 'תרגום לאנגלית *';

  @override
  String get addQuoteTranslationHint => 'הזן את התרגום לאנגלית...';

  @override
  String get addQuoteSource => 'מקור';

  @override
  String get addQuoteSourceHint => 'לדוגמה, בהגוואד גיטה';

  @override
  String get addQuoteReference => 'הפניה';

  @override
  String get addQuoteReferenceHint => 'לדוגמה, פרק 2, פסוק 47';

  @override
  String get addQuoteSave => 'שמור ציטוט';

  @override
  String get addQuoteAdded => 'הציטוט נוסף';

  @override
  String get langEnglish => 'אנגלית';

  @override
  String get langHindi => 'הינדי';

  @override
  String get langKannada => 'קנאדה';

  @override
  String get langSanskrit => 'סנסקריט';

  @override
  String get langTelugu => 'טלוגו';

  @override
  String get langTamil => 'טמילית';

  @override
  String get langMalayalam => 'מלאיאלאם';

  @override
  String get langFrench => 'צרפתית';

  @override
  String get langGerman => 'גרמנית';

  @override
  String get langJapanese => 'יפנית';

  @override
  String get langHebrew => 'עברית';

  @override
  String get langChinese => 'סינית';

  @override
  String get langMarathi => 'מראטהי';

  @override
  String get langGujarati => 'גוג\'ראטי';

  @override
  String get langOdia => 'אודיה';

  @override
  String get langBengali => 'בנגלי';

  @override
  String get langTulu => 'טולו';

  @override
  String get langKonkani => 'קונקאני';

  @override
  String get langUrdu => 'אורדו';

  @override
  String get langItalian => 'איטלקית';

  @override
  String get langSpanish => 'ספרדית';

  @override
  String get langArabic => 'ערבית';

  @override
  String get langRussian => 'רוסית';

  @override
  String get langPortuguese => 'פורטוגזית';

  @override
  String get langMaithili => 'מייתילי';

  @override
  String get langAssamese => 'אסאמית';

  @override
  String get langPunjabi => 'פנג\'אבי';

  @override
  String get langOther => 'אחר';

  @override
  String get preSessionSetup => 'הגדרת מפגש';

  @override
  String get timerPaused => 'מושהה';

  @override
  String get encryptionToggleTitle => 'הצפן את ההרהורים שלי';

  @override
  String get encryptionToggleSubtitle =>
      'הגן על המפגשים שלך במכשיר זה באמצעות סיסמה';

  @override
  String get encryptionPasswordLabel => 'סיסמה';

  @override
  String get encryptionConfirmPasswordLabel => 'אישור סיסמה';

  @override
  String get encryptionEnableButton => 'הפעל הצפנה';

  @override
  String get encryptionErrorEmpty => 'הזן סיסמה';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'הסיסמה חייבת להכיל לפחות $minLength תווים';
  }

  @override
  String get encryptionErrorMismatch => 'הסיסמאות אינן תואמות';

  @override
  String get encryptionErrorGeneric => 'לא ניתן היה להפעיל הצפנה. נסה שוב.';

  @override
  String get recoveryKeyScreenTitle => 'שמור את מפתח השחזור שלך';

  @override
  String get recoveryKeyWarning =>
      'זוהי הדרך היחידה לשחזר את הנתונים שלך אם תשכח את הסיסמה. אם תאבד את שניהם, הנתונים שלך יהיו בלתי ניתנים לשחזור לצמיתות.';

  @override
  String get recoveryKeyCopyButton => 'העתק';

  @override
  String get recoveryKeyShareButton => 'שתף';

  @override
  String get recoveryKeyAckLabel => 'שמרתי את מפתח השחזור שלי במקום בטוח';

  @override
  String get recoveryKeyContinueButton => 'המשך';

  @override
  String get recoveryKeyErrorGeneric =>
      'לא ניתן היה ליצור מפתח שחזור. נסה שוב.';

  @override
  String get unlockTitle => 'בטל נעילת Citta';

  @override
  String get unlockSubtitle =>
      'הזן את הסיסמה או מפתח השחזור כדי לגשת להרהורים שלך.';

  @override
  String get unlockInputLabel => 'סיסמה או מפתח שחזור';

  @override
  String get unlockSubmitButton => 'בטל נעילה';

  @override
  String get unlockErrorEmpty => 'הזן את הסיסמה או מפתח השחזור שלך';

  @override
  String get unlockErrorGeneric => 'סיסמה או מפתח שחזור שגויים. נסה שוב.';

  @override
  String get unlockErrorCorrupted =>
      'לא ניתן היה לקרוא את הנתונים המוצפנים שלך. ייתכן שהם פגומים.';

  @override
  String get settingsEncryptionTitle => 'הצפנה';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'המפגשים שלך מוצפנים במכשיר זה';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'הגן על המפגשים שלך באמצעות סיסמה';

  @override
  String get enableEncryptionScreenTitle => 'הפעל הצפנה';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'לבטל את ההצפנה?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'המפגשים שלך יישמרו שוב כטקסט רגיל במכשיר זה.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'בטל';

  @override
  String get settingsEncryptionDisableError =>
      'לא ניתן היה לבטל את ההצפנה. נסה שוב.';

  @override
  String get settingsChangePasswordTitle => 'שינוי סיסמה';

  @override
  String get settingsChangePasswordSubtitle =>
      'עדכן את הסיסמה המגנה על המפגשים שלך';

  @override
  String get changePasswordScreenTitle => 'שינוי סיסמה';

  @override
  String get changePasswordCurrentLabel => 'סיסמה נוכחית';

  @override
  String get changePasswordNewLabel => 'סיסמה חדשה';

  @override
  String get changePasswordConfirmLabel => 'אישור סיסמה חדשה';

  @override
  String get changePasswordSubmitButton => 'שנה סיסמה';

  @override
  String get changePasswordErrorEmpty => 'הזן את הסיסמה הנוכחית והחדשה שלך';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'הסיסמה החדשה חייבת להכיל לפחות $minLength תווים';
  }

  @override
  String get changePasswordErrorMismatch => 'הסיסמאות החדשות אינן תואמות';

  @override
  String get changePasswordErrorWrongCurrent => 'הסיסמה הנוכחית שגויה';

  @override
  String get changePasswordErrorGeneric =>
      'לא ניתן היה לשנות את הסיסמה. נסה שוב.';

  @override
  String get changePasswordSuccess => 'הסיסמה שונתה בהצלחה';
}
