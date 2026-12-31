// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionSkip => 'تخطي';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionAdd => 'إضافة';

  @override
  String get actionBegin => 'ابدأ';

  @override
  String get navDhyana => 'ديانا';

  @override
  String get navHistory => 'السجل';

  @override
  String get navStats => 'الإحصائيات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get splashGreeting => 'ناماسكارا';

  @override
  String splashGreetingWithName(String name) {
    return 'ناماسكارا، $name';
  }

  @override
  String get splashTapToBegin => 'اضغط للبدء';

  @override
  String get welcomeTitle => 'مرحباً بك في Citta';

  @override
  String get welcomeNameHint => 'أدخل اسمك';

  @override
  String get firstTimeSetupSubtitle => 'لنقم بضبط بعض الأمور قبل أن تبدأ.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'اختر السمة الخاصة بك';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'التشفير مُفعّل بالفعل لتأملاتك.';

  @override
  String get firstTimeSetupContinueButton => 'ابدأ الآن';

  @override
  String get homeBegin => 'ابدأ';

  @override
  String get homeCountdown => 'العد التنازلي';

  @override
  String get homeStopwatch => 'ساعة الإيقاف';

  @override
  String get homeMin => 'دقيقة';

  @override
  String get historyTitle => 'السجل';

  @override
  String historySelected(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get historyDeleteTitle => 'حذف الجلسات';

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف $count جلسة؟ لا يمكن التراجع عن هذا الإجراء.',
      few: 'حذف $count جلسات؟ لا يمكن التراجع عن هذا الإجراء.',
      two: 'حذف جلستين؟ لا يمكن التراجع عن هذا الإجراء.',
      one: 'حذف جلسة واحدة؟ لا يمكن التراجع عن هذا الإجراء.',
    );
    return '$_temp0';
  }

  @override
  String get historyFilterAll => 'الكل';

  @override
  String get historyEmpty => 'لا توجد جلسات بعد';

  @override
  String get historyEmptyHint => 'أكمل جلسة ديانا الأولى\nلرؤيتها هنا';

  @override
  String get statsTitle => 'الإحصائيات';

  @override
  String get statsToggleCalendar => 'تبديل التقويم';

  @override
  String get statsCurrentStreak => 'السلسلة الحالية';

  @override
  String get statsLongestStreak => 'أطول سلسلة';

  @override
  String get statsTotalSessions => 'إجمالي الجلسات';

  @override
  String get statsAverage => 'المتوسط';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم',
      many: 'يومًا',
      few: 'أيام',
      two: 'يومان',
      one: 'يوم',
      zero: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsProfile => 'الملف الشخصي';

  @override
  String get settingsName => 'الاسم';

  @override
  String get settingsNameNotSet => 'غير محدد';

  @override
  String get settingsEditName => 'تعديل الاسم';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get settingsThemeDark => 'داكن';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeSystem => 'النظام';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsColorPalette => 'لوحة الألوان';

  @override
  String get paletteSage => 'مريمية';

  @override
  String get paletteOcean => 'محيط';

  @override
  String get paletteLavender => 'خزامى';

  @override
  String get paletteClay => 'طين';

  @override
  String get paletteSlate => 'أردواز';

  @override
  String get paletteAmber => 'كهرمان';

  @override
  String get paletteForest => 'غابة';

  @override
  String get paletteHoysala => 'هويسالا';

  @override
  String get paletteRangoli => 'رانغولي';

  @override
  String get paletteIlkal => 'إلكال';

  @override
  String get settingsLanguageSystem => 'افتراضي النظام';

  @override
  String get settingsTimer => 'المؤقت';

  @override
  String get settingsDefaultMode => 'الوضع الافتراضي';

  @override
  String get settingsDefaultDuration => 'المدة الافتراضية';

  @override
  String settingsDurationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get settingsCountdown => 'العد التنازلي';

  @override
  String get settingsCountdownDesc => 'حدد مدة، وسيعد المؤقت تنازليًا';

  @override
  String get settingsStopwatch => 'ساعة الإيقاف';

  @override
  String get settingsStopwatchDesc => 'بلا مدة محددة، أوقفه يدويًا';

  @override
  String get settingsBellSounds => 'أصوات الجرس';

  @override
  String get settingsStartBell => 'جرس البداية';

  @override
  String get settingsEndBell => 'جرس النهاية';

  @override
  String get settingsIntervalBell => 'جرس الفاصل';

  @override
  String get settingsBellNone => 'بدون';

  @override
  String get settingsBellCustomFile => 'ملف مخصص';

  @override
  String get settingsAudioFileMissing => 'الملف مفقود';

  @override
  String get bellSoundBellMeditation => 'جرس التأمل';

  @override
  String get bellSoundBrightTibetanBell => 'جرس تبتي ساطع';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'وعاء غناء تبتي مسطح';

  @override
  String get bellSoundIndianTempleBell => 'جرس معبد هندي';

  @override
  String get bellSoundSingingBell => 'جرس غنائي';

  @override
  String get bellSoundTempleBells => 'أجراس المعبد';

  @override
  String get bellSoundWindChime => 'أجراس الرياح';

  @override
  String get bellSoundShivaBells => 'أجراس شيفا';

  @override
  String get bellSoundHinduTempleBells => 'أجراس معبد هندوسي';

  @override
  String get bellSoundGhanta => 'غانتا (جرس البوجا)';

  @override
  String get bellSoundBrassBell => 'جرس نحاسي';

  @override
  String get settingsPickFromDevice => 'اختر من الجهاز...';

  @override
  String get settingsEnableInterval => 'تفعيل جرس الفاصل';

  @override
  String settingsIntervalEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count دقيقة',
      few: 'كل $count دقائق',
      two: 'كل دقيقتين',
      one: 'كل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get settingsOff => 'إيقاف';

  @override
  String get settingsIntervalDuration => 'مدة الفاصل';

  @override
  String get settingsIntervalSound => 'صوت الفاصل';

  @override
  String get settingsBgMusic => 'موسيقى الخلفية';

  @override
  String get settingsMusicFile => 'ملف الموسيقى';

  @override
  String get settingsMusicSelected => 'محدد';

  @override
  String get settingsMusicNone => 'بدون';

  @override
  String get settingsRemoveMusic => 'إزالة موسيقى الخلفية';

  @override
  String get settingsTags => 'الوسوم';

  @override
  String get settingsAddTag => '+ إضافة';

  @override
  String get settingsAddTagTitle => 'إضافة وسم';

  @override
  String get settingsAddTagHint => 'مثال: مركّز';

  @override
  String get settingsQuotes => 'الاقتباسات';

  @override
  String get settingsAddCustomQuote => 'إضافة اقتباس مخصص';

  @override
  String settingsUserQuotes(int count) {
    return 'اقتباسات المستخدم: $count';
  }

  @override
  String get settingsData => 'البيانات';

  @override
  String get settingsExport => 'تصدير البيانات';

  @override
  String get settingsExportDesc => 'احفظ جلساتك وإعداداتك أو شاركها بصيغة JSON';

  @override
  String get settingsImport => 'استيراد البيانات';

  @override
  String get settingsImportDesc => 'التحميل من ملف تصدير JSON من Citta';

  @override
  String get settingsImportReplaceMsg =>
      'استبدال جميع البيانات الحالية، أم دمجها مع البيانات الموجودة؟';

  @override
  String get settingsMerge => 'دمج';

  @override
  String get settingsReplaceAll => 'استبدال الكل';

  @override
  String get settingsImportSuccess => 'تم استيراد البيانات بنجاح';

  @override
  String get settingsImportError => 'ملف غير صالح';

  @override
  String settingsExportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String get settingsExportChooseTitle => 'تصدير البيانات';

  @override
  String get settingsExportChooseMsg =>
      'هل تريد التصدير كملف JSON عادي أم مشفّر؟';

  @override
  String get settingsExportChoosePlain => 'JSON عادي';

  @override
  String get settingsExportChooseEncrypted => 'مشفّر';

  @override
  String get settingsExportDestMsg =>
      'هل تريد حفظ التصدير في ملف على هذا الجهاز، أم مشاركته مع تطبيق آخر؟';

  @override
  String get settingsExportSaveToFile => 'حفظ في ملف';

  @override
  String get settingsExportShare => 'مشاركة';

  @override
  String get settingsExportSaved => 'تم حفظ التصدير';

  @override
  String get settingsImportEncryptedTitle => 'تصدير مشفّر';

  @override
  String get settingsImportEncryptedSubtitle =>
      'أدخل كلمة المرور أو مفتاح الاسترداد المستخدم لتشفير هذا التصدير.';

  @override
  String get settingsImportEncryptedInputLabel =>
      'كلمة المرور أو مفتاح الاسترداد';

  @override
  String get settingsImportEncryptedSubmitButton => 'فتح القفل';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'أدخل كلمة المرور أو مفتاح الاسترداد';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'كلمة المرور أو مفتاح الاسترداد غير صحيح. يرجى المحاولة مرة أخرى.';

  @override
  String get notesTitle => 'ملاحظات الجلسة';

  @override
  String get notesPrompt => 'كيف كانت ممارستك؟';

  @override
  String get notesHint => 'اكتب عن تجربتك...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 كلمة';
  }

  @override
  String get notesTags => 'الوسوم';

  @override
  String get notesDiscardMessage =>
      'هل تريد تجاهل ملاحظتك والوسوم؟ تبقى الجلسة نفسها محفوظة.';

  @override
  String get notesDiscardConfirm => 'تجاهل';

  @override
  String get notesKeepEditing => 'متابعة التحرير';

  @override
  String get sessionComplete => 'اكتملت الجلسة';

  @override
  String get sessionTitle => 'الجلسة';

  @override
  String sessionDateAt(String date, String time) {
    return '$date في $time';
  }

  @override
  String get sessionCountdown => 'العد التنازلي';

  @override
  String get sessionStopwatch => 'ساعة الإيقاف';

  @override
  String get sessionCompleted => 'مكتمل';

  @override
  String get sessionNotes => 'الملاحظات';

  @override
  String get sessionNoNotes => 'لا توجد ملاحظات لهذه الجلسة';

  @override
  String get addQuoteTitle => 'إضافة اقتباس';

  @override
  String get addQuoteOriginalText => 'النص الأصلي *';

  @override
  String get addQuoteOriginalHint => 'أدخل الاقتباس بخطه الأصلي...';

  @override
  String get addQuoteLanguage => 'اللغة';

  @override
  String get addQuoteTranslation => 'الترجمة الإنجليزية *';

  @override
  String get addQuoteTranslationHint => 'أدخل الترجمة الإنجليزية...';

  @override
  String get addQuoteSource => 'المصدر';

  @override
  String get addQuoteSourceHint => 'مثال: بهاغافاد غيتا';

  @override
  String get addQuoteReference => 'المرجع';

  @override
  String get addQuoteReferenceHint => 'مثال: الفصل 2، الآية 47';

  @override
  String get addQuoteSave => 'حفظ الاقتباس';

  @override
  String get addQuoteAdded => 'تمت إضافة الاقتباس';

  @override
  String get langEnglish => 'الإنجليزية';

  @override
  String get langHindi => 'الهندية';

  @override
  String get langKannada => 'الكانادا';

  @override
  String get langSanskrit => 'السنسكريتية';

  @override
  String get langTelugu => 'التيلوغو';

  @override
  String get langTamil => 'التاميل';

  @override
  String get langMalayalam => 'المالايالامية';

  @override
  String get langFrench => 'الفرنسية';

  @override
  String get langGerman => 'الألمانية';

  @override
  String get langJapanese => 'اليابانية';

  @override
  String get langHebrew => 'العبرية';

  @override
  String get langChinese => 'الصينية';

  @override
  String get langMarathi => 'الماراثية';

  @override
  String get langGujarati => 'الغوجاراتية';

  @override
  String get langOdia => 'الأوديا';

  @override
  String get langBengali => 'البنغالية';

  @override
  String get langTulu => 'التولو';

  @override
  String get langKonkani => 'الكونكانية';

  @override
  String get langUrdu => 'الأردية';

  @override
  String get langItalian => 'الإيطالية';

  @override
  String get langSpanish => 'الإسبانية';

  @override
  String get langArabic => 'العربية';

  @override
  String get langRussian => 'الروسية';

  @override
  String get langPortuguese => 'البرتغالية';

  @override
  String get langMaithili => 'الميثيلية';

  @override
  String get langAssamese => 'الأسامية';

  @override
  String get langPunjabi => 'البنجابية';

  @override
  String get langOther => 'أخرى';

  @override
  String get preSessionSetup => 'إعداد الجلسة';

  @override
  String get timerPaused => 'متوقف مؤقتاً';

  @override
  String get encryptionToggleTitle => 'تشفير تأملاتي';

  @override
  String get encryptionToggleSubtitle =>
      'احمِ جلساتك على هذا الجهاز بكلمة مرور';

  @override
  String get encryptionPasswordLabel => 'كلمة المرور';

  @override
  String get encryptionConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get encryptionEnableButton => 'تفعيل التشفير';

  @override
  String get encryptionErrorEmpty => 'أدخل كلمة مرور';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'يجب أن تتكون كلمة المرور من $minLength أحرف على الأقل';
  }

  @override
  String get encryptionErrorMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get encryptionErrorGeneric =>
      'تعذّر تفعيل التشفير. يرجى المحاولة مرة أخرى.';

  @override
  String get recoveryKeyScreenTitle => 'احفظ مفتاح الاسترداد الخاص بك';

  @override
  String get recoveryKeyWarning =>
      'هذه هي الطريقة الوحيدة لاسترداد بياناتك إذا نسيت كلمة المرور. إذا فقدت كليهما، ستكون بياناتك غير قابلة للاسترداد نهائيًا.';

  @override
  String get recoveryKeyCopyButton => 'نسخ';

  @override
  String get recoveryKeyShareButton => 'مشاركة';

  @override
  String get recoveryKeyAckLabel =>
      'لقد حفظت مفتاح الاسترداد الخاص بي في مكان آمن';

  @override
  String get recoveryKeyContinueButton => 'متابعة';

  @override
  String get recoveryKeyErrorGeneric =>
      'تعذّر إنشاء مفتاح استرداد. يرجى المحاولة مرة أخرى.';

  @override
  String get unlockTitle => 'فتح قفل Citta';

  @override
  String get unlockSubtitle =>
      'أدخل كلمة المرور أو مفتاح الاسترداد للوصول إلى تأملاتك.';

  @override
  String get unlockInputLabel => 'كلمة المرور أو مفتاح الاسترداد';

  @override
  String get unlockSubmitButton => 'فتح القفل';

  @override
  String get unlockErrorEmpty => 'أدخل كلمة المرور أو مفتاح الاسترداد الخاص بك';

  @override
  String get unlockErrorGeneric =>
      'كلمة المرور أو مفتاح الاسترداد غير صحيح. يرجى المحاولة مرة أخرى.';

  @override
  String get unlockErrorCorrupted =>
      'تعذّرت قراءة بياناتك المشفّرة. قد تكون تالفة.';

  @override
  String get settingsEncryptionTitle => 'التشفير';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'جلساتك مشفّرة على هذا الجهاز';

  @override
  String get settingsEncryptionSubtitleDisabled => 'احمِ جلساتك بكلمة مرور';

  @override
  String get enableEncryptionScreenTitle => 'تفعيل التشفير';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'هل تريد تعطيل التشفير؟';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'سيتم تخزين جلساتك كنص عادي على هذا الجهاز مرة أخرى.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'تعطيل';

  @override
  String get settingsEncryptionDisableError =>
      'تعذّر تعطيل التشفير. يرجى المحاولة مرة أخرى.';

  @override
  String get settingsChangePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get settingsChangePasswordSubtitle =>
      'قم بتحديث كلمة المرور التي تحمي جلساتك';

  @override
  String get changePasswordScreenTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordCurrentLabel => 'كلمة المرور الحالية';

  @override
  String get changePasswordNewLabel => 'كلمة المرور الجديدة';

  @override
  String get changePasswordConfirmLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get changePasswordSubmitButton => 'تغيير كلمة المرور';

  @override
  String get changePasswordErrorEmpty => 'أدخل كلمة المرور الحالية والجديدة';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'يجب أن تتكون كلمة المرور الجديدة من $minLength أحرف على الأقل';
  }

  @override
  String get changePasswordErrorMismatch =>
      'كلمتا المرور الجديدتان غير متطابقتين';

  @override
  String get changePasswordErrorWrongCurrent => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get changePasswordErrorGeneric =>
      'تعذّر تغيير كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get changePasswordSuccess => 'تم تغيير كلمة المرور بنجاح';
}
