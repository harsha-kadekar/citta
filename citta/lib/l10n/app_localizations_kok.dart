// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Konkani (`kok`).
class AppLocalizationsKok extends AppLocalizations {
  AppLocalizationsKok([String locale = 'kok']) : super(locale);

  @override
  String get actionCancel => 'रद्द करात';

  @override
  String get actionSave => 'सांभाळात';

  @override
  String get actionSkip => 'सोडात';

  @override
  String get actionContinue => 'फुडें चलात';

  @override
  String get actionDelete => 'काडात';

  @override
  String get actionAdd => 'घालात';

  @override
  String get actionBegin => 'सुरू करात';

  @override
  String get navDhyana => 'ध्यान';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navStats => 'आंकडे';

  @override
  String get navSettings => 'सेटिंग्ज';

  @override
  String get splashGreeting => 'नमस्कार';

  @override
  String splashGreetingWithName(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get splashTapToBegin => 'सुरू करुंक टॅप करात';

  @override
  String get welcomeTitle => 'Citta मदीं तुमकां येवकार';

  @override
  String get welcomeNameHint => 'तुमचें नांव घालात';

  @override
  String get firstTimeSetupSubtitle =>
      'सुरू करचे पयलीं आमी कांय गजाली सेट करूया.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'तुमची थीम निवडात';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'तुमच्या चिंतनांखातीर एन्क्रिप्शन आदींच सक्षम आसा.';

  @override
  String get firstTimeSetupContinueButton => 'सुरू करात';

  @override
  String get homeBegin => 'सुरू करात';

  @override
  String get homeCountdown => 'काउंटडाउन';

  @override
  String get homeStopwatch => 'स्टॉपवॉच';

  @override
  String get homeMin => 'मिन';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String historySelected(int count) {
    return '$count वेंचल्यात';
  }

  @override
  String get historyDeleteTitle => 'सेशन काडात';

  @override
  String historyDeleteConfirm(int count) {
    return '$count सेशन काडूंक जाय? हें परत फाटीं घेवंक जायना.';
  }

  @override
  String get historyFilterAll => 'सगळे';

  @override
  String get historyEmpty => 'हजी कसलोच सेशन ना';

  @override
  String get historyEmptyHint =>
      'तुमचें पयलें ध्यान सेशन पुराय करात\nतें हांगा दिसतलें';

  @override
  String get statsTitle => 'आंकडे';

  @override
  String get statsToggleCalendar => 'कॅलेंडर दृश्य बदलात';

  @override
  String get statsCurrentStreak => 'हालींची मालिका';

  @override
  String get statsLongestStreak => 'व्हडलीभशी मालिका';

  @override
  String get statsTotalSessions => 'एकूण सेशन';

  @override
  String get statsAverage => 'सरासरी';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दीस',
      one: 'दीस',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get settingsProfile => 'प्रोफायल';

  @override
  String get settingsName => 'नांव';

  @override
  String get settingsNameNotSet => 'सेट केलां ना';

  @override
  String get settingsEditName => 'नांव बदलात';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeDark => 'काळें';

  @override
  String get settingsThemeLight => 'उजवाड';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsLanguage => 'भास';

  @override
  String get settingsColorPalette => 'रंग पॅलेट';

  @override
  String get paletteSage => 'सेज पाचवो';

  @override
  String get paletteOcean => 'म्हासागर';

  @override
  String get paletteLavender => 'लॅव्हेंडर';

  @override
  String get paletteClay => 'चिकण माती';

  @override
  String get paletteSlate => 'स्लेट';

  @override
  String get paletteAmber => 'अँबर';

  @override
  String get paletteForest => 'रान';

  @override
  String get paletteHoysala => 'होयसळ';

  @override
  String get paletteRangoli => 'रांगोळी';

  @override
  String get paletteIlkal => 'इलकल';

  @override
  String get settingsLanguageSystem => 'सिस्टम डिफॉल्ट';

  @override
  String get settingsTimer => 'टायमर';

  @override
  String get settingsDefaultMode => 'डिफॉल्ट मोड';

  @override
  String get settingsDefaultDuration => 'डिफॉल्ट वेळ';

  @override
  String settingsDurationMinutes(int count) {
    return '$count मिनटां';
  }

  @override
  String get settingsCountdown => 'काउंटडाउन';

  @override
  String get settingsCountdownDesc => 'वेळ थारायात, टायमर उलटी मेजणी करतलो';

  @override
  String get settingsStopwatch => 'स्टॉपवॉच';

  @override
  String get settingsStopwatchDesc => 'वेळेची मर्यादा ना, हातान थांबयात';

  @override
  String get settingsBellSounds => 'घांटेचे आवाज';

  @override
  String get settingsStartBell => 'सुरवातीची घांट';

  @override
  String get settingsEndBell => 'अखेरची घांट';

  @override
  String get settingsIntervalBell => 'अंतराल घांट';

  @override
  String get settingsBellNone => 'कांयच ना';

  @override
  String get settingsBellCustomFile => 'आपली फायल';

  @override
  String get settingsAudioFileMissing => 'फायल मेळना';

  @override
  String get bellSoundBellMeditation => 'ध्यान घांट';

  @override
  String get bellSoundBrightTibetanBell => 'उजळ तिबेटी घांट';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'चपटी तिबेटी गायन वाटी';

  @override
  String get bellSoundIndianTempleBell => 'भारतीय देवळाची घांट';

  @override
  String get bellSoundSingingBell => 'गायन घांट';

  @override
  String get bellSoundTempleBells => 'देवळाच्यो घांटी';

  @override
  String get bellSoundWindChime => 'वाऱ्याची घांट';

  @override
  String get bellSoundShivaBells => 'शिवाच्यो घांटी';

  @override
  String get bellSoundHinduTempleBells => 'हिंदू देवळाच्यो घांटी';

  @override
  String get bellSoundGhanta => 'घंटा (पुजेची घांट)';

  @override
  String get bellSoundBrassBell => 'पितळेची घांट';

  @override
  String get settingsPickFromDevice => 'उपकरणांतल्यान वेंचात...';

  @override
  String get settingsEnableInterval => 'अंतराल घांट सुरू करात';

  @override
  String settingsIntervalEvery(int count) {
    return 'दर $count मिनटांनी';
  }

  @override
  String get settingsOff => 'बंद';

  @override
  String get settingsIntervalDuration => 'अंतराल वेळ';

  @override
  String get settingsIntervalSound => 'अंतराल आवाज';

  @override
  String get settingsBgMusic => 'पार्श्वसंगीत';

  @override
  String get settingsMusicFile => 'संगीत फायल';

  @override
  String get settingsMusicSelected => 'वेंचलां';

  @override
  String get settingsMusicNone => 'कांयच ना';

  @override
  String get settingsRemoveMusic => 'पार्श्वसंगीत काडात';

  @override
  String get settingsTags => 'टॅग';

  @override
  String get settingsAddTag => '+ घालात';

  @override
  String get settingsAddTagTitle => 'टॅग घालात';

  @override
  String get settingsAddTagHint => 'देखीक, एकाग्र';

  @override
  String get settingsQuotes => 'उद्धरणां';

  @override
  String get settingsAddCustomQuote => 'आपलें उद्धरण घालात';

  @override
  String settingsUserQuotes(int count) {
    return '$count आपलीं उद्धरणां';
  }

  @override
  String get settingsData => 'डेटा';

  @override
  String get settingsExport => 'डेटा एक्सपोर्ट करात';

  @override
  String get settingsExportDesc =>
      'तुमचीं सेशन आनी सेटिंग्ज JSON म्हूण सांबाळात वा शेअर करात';

  @override
  String get settingsImport => 'डेटा इंपोर्ट करात';

  @override
  String get settingsImportDesc => 'Citta JSON एक्सपोर्ट फायलींतल्यान लोड करात';

  @override
  String get settingsImportReplaceMsg =>
      'सगळो आसपी डेटा बदलचो, वा सद्याच्या डेटा वांगडा एकठांय करचो?';

  @override
  String get settingsMerge => 'एकठांय करात';

  @override
  String get settingsReplaceAll => 'सगळें बदलात';

  @override
  String get settingsImportSuccess => 'डेटा यशस्वीपणान इंपोर्ट जालो';

  @override
  String get settingsImportError => 'चुकीची इंपोर्ट फायल';

  @override
  String settingsExportFailed(String error) {
    return 'एक्सपोर्ट अपेशी: $error';
  }

  @override
  String get settingsExportChooseTitle => 'डेटा एक्सपोर्ट करात';

  @override
  String get settingsExportChooseMsg =>
      'सादो JSON म्हूण एक्सपोर्ट करचें, वा एन्क्रिप्टेड?';

  @override
  String get settingsExportChoosePlain => 'सादो JSON';

  @override
  String get settingsExportChooseEncrypted => 'एन्क्रिप्टेड';

  @override
  String get settingsExportDestMsg =>
      'एक्सपोर्ट ह्या डिव्हायसाचेर एका फायलींत सांबाळचें, वा दुसऱ्या ॲपाकडेन शेअर करचें?';

  @override
  String get settingsExportSaveToFile => 'फायलींत सांबाळात';

  @override
  String get settingsExportShare => 'शेअर करात';

  @override
  String get settingsExportSaved => 'एक्सपोर्ट सांबाळ्ळें';

  @override
  String get settingsImportEncryptedTitle => 'एन्क्रिप्टेड एक्सपोर्ट';

  @override
  String get settingsImportEncryptedSubtitle =>
      'हो एक्सपोर्ट एन्क्रिप्ट करपाक वापरिल्लो पासवर्ड वा रिकव्हरी की दियात.';

  @override
  String get settingsImportEncryptedInputLabel => 'पासवर्ड वा रिकव्हरी की';

  @override
  String get settingsImportEncryptedSubmitButton => 'अनलॉक करात';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'पासवर्ड वा रिकव्हरी की दियात';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'चुकीचो पासवर्ड वा रिकव्हरी की. उपरांत परत यत्न करात.';

  @override
  String get notesTitle => 'सेशन टिपणां';

  @override
  String get notesPrompt => 'तुमचो अभ्यास कसो जालो?';

  @override
  String get notesHint =>
      'तुमच्या अणभवा विशीं बरयात... (सादो मजकूर वा Markdown)';

  @override
  String notesWordCount(int count) {
    return '$count / 500 उतरां';
  }

  @override
  String get notesTags => 'टॅग';

  @override
  String get notesDiscardMessage =>
      'तुमची टिपण आनी टॅग काडून उडोवप? सेशन मात्शें सांबाळून उरतलें.';

  @override
  String get notesDiscardConfirm => 'काडून उडयात';

  @override
  String get notesKeepEditing => 'संपादन चालू दवरात';

  @override
  String get sessionComplete => 'सेशन पूर्ण';

  @override
  String get sessionTitle => 'सेशन';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'काउंटडाउन';

  @override
  String get sessionStopwatch => 'स्टॉपवॉच';

  @override
  String get sessionCompleted => 'पूर्ण';

  @override
  String get sessionNotes => 'टिपणां';

  @override
  String get sessionNoNotes => 'ह्या सेशनाखातीर टिपणां नात';

  @override
  String get addQuoteTitle => 'उद्धरण घालात';

  @override
  String get addQuoteOriginalText => 'मूळ मजकूर *';

  @override
  String get addQuoteOriginalHint => 'उद्धरण मूळ लिपींत बरयात...';

  @override
  String get addQuoteLanguage => 'भास';

  @override
  String get addQuoteTranslation => 'इंग्लीश अणकार *';

  @override
  String get addQuoteTranslationHint => 'इंग्लीश अणकार बरयात...';

  @override
  String get addQuoteSource => 'स्रोत';

  @override
  String get addQuoteSourceHint => 'देखीक, भगवद्गीता';

  @override
  String get addQuoteReference => 'संदर्भ';

  @override
  String get addQuoteReferenceHint => 'देखीक, अध्याय 2, श्लोक 47';

  @override
  String get addQuoteSave => 'उद्धरण सांभाळात';

  @override
  String get addQuoteAdded => 'उद्धरण घालें';

  @override
  String get langEnglish => 'इंग्लिश';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langKannada => 'कानडी';

  @override
  String get langSanskrit => 'संस्कृत';

  @override
  String get langTelugu => 'तेलुगू';

  @override
  String get langTamil => 'तमिळ';

  @override
  String get langMalayalam => 'मलयाळम';

  @override
  String get langFrench => 'फ्रेंच';

  @override
  String get langGerman => 'जर्मन';

  @override
  String get langJapanese => 'जापानी';

  @override
  String get langHebrew => 'हिब्रू';

  @override
  String get langChinese => 'चिनी';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langGujarati => 'गुजराती';

  @override
  String get langOdia => 'ओडिया';

  @override
  String get langBengali => 'बंगाली';

  @override
  String get langTulu => 'तुळु';

  @override
  String get langKonkani => 'कोंकणी';

  @override
  String get langUrdu => 'उर्दू';

  @override
  String get langItalian => 'इटालियन';

  @override
  String get langSpanish => 'स्पॅनिश';

  @override
  String get langArabic => 'अरबी';

  @override
  String get langRussian => 'रशियन';

  @override
  String get langPortuguese => 'पोर्तुगीज';

  @override
  String get langMaithili => 'मैथिली';

  @override
  String get langAssamese => 'आसामी';

  @override
  String get langPunjabi => 'पंजाबी';

  @override
  String get langOther => 'हेर';

  @override
  String get preSessionSetup => 'सेशन सेटअप';

  @override
  String get timerPaused => 'थांबलां';

  @override
  String get encryptionToggleTitle => 'म्हजीं चिंतनां एन्क्रिप्ट करात';

  @override
  String get encryptionToggleSubtitle =>
      'ह्या उपकरणार तुमचीं सत्रां पासवर्डान राखात';

  @override
  String get encryptionPasswordLabel => 'पासवर्ड';

  @override
  String get encryptionConfirmPasswordLabel => 'पासवर्ड निश्चीत करात';

  @override
  String get encryptionEnableButton => 'एन्क्रिप्शन सक्षम करात';

  @override
  String get encryptionErrorEmpty => 'एक पासवर्ड दियात';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'पासवर्डांत उणेंत उणें $minLength अक्षरां आसपाक जाय';
  }

  @override
  String get encryptionErrorMismatch => 'पासवर्ड जुळनांत';

  @override
  String get encryptionErrorGeneric =>
      'एन्क्रिप्शन सक्षम करूंक जालें ना. उपरांत परत यत्न करात.';

  @override
  String get recoveryKeyScreenTitle => 'तुमची रिकव्हरी की सांबाळात';

  @override
  String get recoveryKeyWarning =>
      'तुमी पासवर्ड विसल्यार तुमचो डेटा परत मेळोवपाची ही एकच तरा. दोनूय व्हडल्यार, तुमचो डेटा कायमचो परत मेळचो ना.';

  @override
  String get recoveryKeyCopyButton => 'कॉपी करात';

  @override
  String get recoveryKeyShareButton => 'शेअर करात';

  @override
  String get recoveryKeyAckLabel =>
      'हांवें म्हजी रिकव्हरी की सुरक्षीत सुवातेर सांबाळ्ळ्या';

  @override
  String get recoveryKeyContinueButton => 'फुडें चलात';

  @override
  String get recoveryKeyErrorGeneric =>
      'रिकव्हरी की तयार करूंक जाली ना. उपरांत परत यत्न करात.';

  @override
  String get unlockTitle => 'Citta अनलॉक करात';

  @override
  String get unlockSubtitle =>
      'तुमच्या चिंतनांक पावपाक तुमचो पासवर्ड वा रिकव्हरी की दियात.';

  @override
  String get unlockInputLabel => 'पासवर्ड वा रिकव्हरी की';

  @override
  String get unlockSubmitButton => 'अनलॉक करात';

  @override
  String get unlockErrorEmpty => 'तुमचो पासवर्ड वा रिकव्हरी की दियात';

  @override
  String get unlockErrorGeneric =>
      'चुकीचो पासवर्ड वा रिकव्हरी की. उपरांत परत यत्न करात.';

  @override
  String get unlockErrorCorrupted =>
      'तुमचो एन्क्रिप्टेड डेटा वाचूंक जालो ना. तो बिगडला जावं येता.';

  @override
  String get settingsEncryptionTitle => 'एन्क्रिप्शन';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'तुमचीं सत्रां ह्या उपकरणार एन्क्रिप्टेड आसात';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'तुमचीं सत्रां पासवर्डान राखात';

  @override
  String get enableEncryptionScreenTitle => 'एन्क्रिप्शन सक्षम करात';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'एन्क्रिप्शन बंद करचें?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'तुमचीं सत्रां ह्या उपकरणार परत सादो मजकूर म्हूण साठयतलीं.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'बंद करात';

  @override
  String get settingsEncryptionDisableError =>
      'एन्क्रिप्शन बंद करूंक जालें ना. उपरांत परत यत्न करात.';

  @override
  String get settingsChangePasswordTitle => 'पासवर्ड बदलात';

  @override
  String get settingsChangePasswordSubtitle =>
      'तुमचीं सत्रां राखपी पासवर्ड अपडेट करात';

  @override
  String get changePasswordScreenTitle => 'पासवर्ड बदलात';

  @override
  String get changePasswordCurrentLabel => 'सद्याचो पासवर्ड';

  @override
  String get changePasswordNewLabel => 'नवो पासवर्ड';

  @override
  String get changePasswordConfirmLabel => 'नवो पासवर्ड निश्चीत करात';

  @override
  String get changePasswordSubmitButton => 'पासवर्ड बदलात';

  @override
  String get changePasswordErrorEmpty => 'तुमचो सद्याचो आनी नवो पासवर्ड दियात';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'नव्या पासवर्डांत उणेंत उणें $minLength अक्षरां आसपाक जाय';
  }

  @override
  String get changePasswordErrorMismatch => 'नवे पासवर्ड जुळनांत';

  @override
  String get changePasswordErrorWrongCurrent => 'सद्याचो पासवर्ड चुकीचो आसा';

  @override
  String get changePasswordErrorGeneric =>
      'पासवर्ड बदलूंक जालो ना. उपरांत परत यत्न करात.';

  @override
  String get changePasswordSuccess => 'पासवर्ड यशस्वीपणान बदल्लो';
}
