// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Maithili (`mai`).
class AppLocalizationsMai extends AppLocalizations {
  AppLocalizationsMai([String locale = 'mai']) : super(locale);

  @override
  String get actionCancel => 'रद्द करू';

  @override
  String get actionSave => 'सहेजू';

  @override
  String get actionSkip => 'छोड़ू';

  @override
  String get actionContinue => 'जारी राखू';

  @override
  String get actionDelete => 'हटाबू';

  @override
  String get actionAdd => 'जोड़ू';

  @override
  String get actionBegin => 'शुरू करू';

  @override
  String get navDhyana => 'ध्यान';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navStats => 'आँकड़ा';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get splashGreeting => 'नमस्कार';

  @override
  String splashGreetingWithName(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get splashTapToBegin => 'शुरू करबाक लेल टैप करू';

  @override
  String get welcomeTitle => 'Citta मे स्वागत अछि';

  @override
  String get welcomeNameHint => 'अपन नाम लिखू';

  @override
  String get firstTimeSetupSubtitle => 'शुरू करबाक पहिने हम किछु चीज सेट करी।';

  @override
  String get firstTimeSetupThemeSectionTitle => 'अपन थीम चुनू';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'अहाँक चिंतन लेल एन्क्रिप्शन पहिनहि सक्षम अछि।';

  @override
  String get firstTimeSetupContinueButton => 'शुरू करू';

  @override
  String get homeBegin => 'शुरू करू';

  @override
  String get homeCountdown => 'उलटी गिनती';

  @override
  String get homeStopwatch => 'स्टॉपवॉच';

  @override
  String get homeMin => 'मिनट';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String historySelected(int count) {
    return '$count चयनित';
  }

  @override
  String get historyDeleteTitle => 'सेशन हटाबू';

  @override
  String historyDeleteConfirm(int count) {
    return '$count सेशन मेटाबी? ई फेर वापस नहि आनल जा सकैत अछि।';
  }

  @override
  String get historyFilterAll => 'सभ';

  @override
  String get historyEmpty => 'अखनि धरि कोनो सेशन नहि';

  @override
  String get historyEmptyHint =>
      'अपन पहिल ध्यान सेशन पूरा करू\nतखन ई एतय देखाएत';

  @override
  String get statsTitle => 'आँकड़ा';

  @override
  String get statsToggleCalendar => 'कैलेंडर दृश्य बदलू';

  @override
  String get statsCurrentStreak => 'बर्तमान क्रम';

  @override
  String get statsLongestStreak => 'दीर्घतम क्रम';

  @override
  String get statsTotalSessions => 'कुल सेशन';

  @override
  String get statsAverage => 'औसत';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिन',
      one: 'दिन',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsProfile => 'प्रोफाइल';

  @override
  String get settingsName => 'नाम';

  @override
  String get settingsNameNotSet => 'सेट नहि अछि';

  @override
  String get settingsEditName => 'नाम बदलू';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeDark => 'गाढ़';

  @override
  String get settingsThemeLight => 'हल्लुक';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsColorPalette => 'रंग पैलेट';

  @override
  String get paletteSage => 'सेज हरियर';

  @override
  String get paletteOcean => 'महासागर';

  @override
  String get paletteLavender => 'लैवेंडर';

  @override
  String get paletteClay => 'चिकनी माटि';

  @override
  String get paletteSlate => 'स्लेट';

  @override
  String get paletteAmber => 'एम्बर';

  @override
  String get paletteForest => 'वन';

  @override
  String get paletteHoysala => 'होयसल';

  @override
  String get paletteRangoli => 'रंगोली';

  @override
  String get paletteIlkal => 'इलकल';

  @override
  String get settingsLanguageSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settingsTimer => 'टाइमर';

  @override
  String get settingsDefaultMode => 'डिफ़ॉल्ट मोड';

  @override
  String get settingsDefaultDuration => 'डिफ़ॉल्ट अवधि';

  @override
  String settingsDurationMinutes(int count) {
    return '$count मिनट';
  }

  @override
  String get settingsCountdown => 'उलटी गिनती';

  @override
  String get settingsCountdownDesc => 'अवधि तय करू, टाइमर उलटी गिनती करत';

  @override
  String get settingsStopwatch => 'स्टॉपवॉच';

  @override
  String get settingsStopwatchDesc => 'बिना समय सीमाक, अपनेसँ रोकू';

  @override
  String get settingsBellSounds => 'घंटीक आवाज';

  @override
  String get settingsStartBell => 'आरंभक घंटी';

  @override
  String get settingsEndBell => 'अंतक घंटी';

  @override
  String get settingsIntervalBell => 'अंतराल घंटी';

  @override
  String get settingsBellNone => 'किछु नहि';

  @override
  String get settingsBellCustomFile => 'अपन फाइल';

  @override
  String get settingsAudioFileMissing => 'फाइल नहि भेटल';

  @override
  String get bellSoundBellMeditation => 'ध्यान घंटी';

  @override
  String get bellSoundBrightTibetanBell => 'उज्ज्वल तिब्बती घंटी';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'चपटा तिब्बती गायन कटोरा';

  @override
  String get bellSoundIndianTempleBell => 'भारतीय मंदिरक घंटी';

  @override
  String get bellSoundSingingBell => 'गायन घंटी';

  @override
  String get bellSoundTempleBells => 'मंदिरक घंटी सभ';

  @override
  String get bellSoundWindChime => 'हवाक घंटी';

  @override
  String get bellSoundShivaBells => 'शिवक घंटी सभ';

  @override
  String get bellSoundHinduTempleBells => 'हिंदू मंदिरक घंटी सभ';

  @override
  String get bellSoundGhanta => 'घंटा (पूजाक घंटी)';

  @override
  String get bellSoundBrassBell => 'पीतरिक घंटी';

  @override
  String get settingsPickFromDevice => 'डिवाइससँ चुनू...';

  @override
  String get settingsEnableInterval => 'अंतराल घंटी चालू करू';

  @override
  String settingsIntervalEvery(int count) {
    return 'हर $count मिनट पर';
  }

  @override
  String get settingsOff => 'बंद';

  @override
  String get settingsIntervalDuration => 'अंतराल अवधि';

  @override
  String get settingsIntervalSound => 'अंतराल आवाज';

  @override
  String get settingsBgMusic => 'पृष्ठभूमि संगीत';

  @override
  String get settingsMusicFile => 'संगीत फाइल';

  @override
  String get settingsMusicSelected => 'चुनल गेल';

  @override
  String get settingsMusicNone => 'किछु नहि';

  @override
  String get settingsRemoveMusic => 'पृष्ठभूमि संगीत हटाउ';

  @override
  String get settingsTags => 'टैग';

  @override
  String get settingsAddTag => '+ जोड़ू';

  @override
  String get settingsAddTagTitle => 'टैग जोड़ू';

  @override
  String get settingsAddTagHint => 'जेना, एकाग्र';

  @override
  String get settingsQuotes => 'उद्धरण';

  @override
  String get settingsAddCustomQuote => 'अपन उद्धरण जोड़ू';

  @override
  String settingsUserQuotes(int count) {
    return '$count अपन उद्धरण';
  }

  @override
  String get settingsData => 'डेटा';

  @override
  String get settingsExport => 'डेटा निर्यात';

  @override
  String get settingsExportDesc =>
      'अपन सेशन आ सेटिंग्स JSON रूपमे सहेजू वा साझा करू';

  @override
  String get settingsImport => 'डेटा आयात';

  @override
  String get settingsImportDesc => 'Citta JSON निर्यात फाइलसँ लोड करू';

  @override
  String get settingsImportReplaceMsg =>
      'सभ मौजूदा डेटा बदलब, वा वर्तमान डेटाक संग मिलाएब?';

  @override
  String get settingsMerge => 'मिलाउ';

  @override
  String get settingsReplaceAll => 'सभ बदलू';

  @override
  String get settingsImportSuccess => 'डेटा सफलतापूर्वक आयात भेल';

  @override
  String get settingsImportError => 'अमान्य आयात फाइल';

  @override
  String settingsExportFailed(String error) {
    return 'निर्यात विफल: $error';
  }

  @override
  String get settingsExportChooseTitle => 'डेटा निर्यात करू';

  @override
  String get settingsExportChooseMsg =>
      'सामान्य JSON के रूपमे निर्यात करू, वा एन्क्रिप्टेड?';

  @override
  String get settingsExportChoosePlain => 'सामान्य JSON';

  @override
  String get settingsExportChooseEncrypted => 'एन्क्रिप्टेड';

  @override
  String get settingsExportDestMsg =>
      'एक्सपोर्टकेँ एहि डिवाइसक कोनो फाइलमे सहेजू, वा कोनो आन ऐपक संग साझा करू?';

  @override
  String get settingsExportSaveToFile => 'फाइलमे सहेजू';

  @override
  String get settingsExportShare => 'साझा करू';

  @override
  String get settingsExportSaved => 'एक्सपोर्ट सहेजल गेल';

  @override
  String get settingsImportEncryptedTitle => 'एन्क्रिप्टेड निर्यात';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ई निर्यातके एन्क्रिप्ट करबामे प्रयुक्त पासवर्ड वा रिकवरी की दर्ज करू।';

  @override
  String get settingsImportEncryptedInputLabel => 'पासवर्ड वा रिकवरी की';

  @override
  String get settingsImportEncryptedSubmitButton => 'अनलॉक करू';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'पासवर्ड वा रिकवरी की दर्ज करू';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'गलत पासवर्ड वा रिकवरी की। कृपया फेर प्रयास करू।';

  @override
  String get notesTitle => 'सेशन नोट्स';

  @override
  String get notesPrompt => 'अहाँक अभ्यास केहन रहल?';

  @override
  String get notesHint => 'अपन अनुभवक बारेमे लिखू... (सादा पाठ वा Markdown)';

  @override
  String notesWordCount(int count) {
    return '$count / 500 शब्द';
  }

  @override
  String get notesTags => 'टैग';

  @override
  String get notesDiscardMessage =>
      'अपन नोट आ टैग हटा दी? सेशन स्वयं सहेजल रहत।';

  @override
  String get notesDiscardConfirm => 'हटा दिअ';

  @override
  String get notesKeepEditing => 'संपादन जारी राखू';

  @override
  String get sessionComplete => 'सेशन पूर्ण';

  @override
  String get sessionTitle => 'सेशन';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'उलटी गिनती';

  @override
  String get sessionStopwatch => 'स्टॉपवॉच';

  @override
  String get sessionCompleted => 'पूर्ण';

  @override
  String get sessionNotes => 'नोट्स';

  @override
  String get sessionNoNotes => 'एहि सेशनक लेल कोनो नोट नहि';

  @override
  String get addQuoteTitle => 'उद्धरण जोड़ू';

  @override
  String get addQuoteOriginalText => 'मूल पाठ *';

  @override
  String get addQuoteOriginalHint => 'उद्धरण मूल लिपिमे लिखू...';

  @override
  String get addQuoteLanguage => 'भाषा';

  @override
  String get addQuoteTranslation => 'अंग्रेजी अनुवाद *';

  @override
  String get addQuoteTranslationHint => 'अंग्रेजी अनुवाद लिखू...';

  @override
  String get addQuoteSource => 'स्रोत';

  @override
  String get addQuoteSourceHint => 'जेना, भगवद्गीता';

  @override
  String get addQuoteReference => 'संदर्भ';

  @override
  String get addQuoteReferenceHint => 'जेना, अध्याय 2, श्लोक 47';

  @override
  String get addQuoteSave => 'उद्धरण सहेजू';

  @override
  String get addQuoteAdded => 'उद्धरण जोड़ल गेल';

  @override
  String get langEnglish => 'अंग्रेजी';

  @override
  String get langHindi => 'हिंदी';

  @override
  String get langKannada => 'कन्नड़';

  @override
  String get langSanskrit => 'संस्कृत';

  @override
  String get langTelugu => 'तेलुगु';

  @override
  String get langTamil => 'तमिल';

  @override
  String get langMalayalam => 'मलयालम';

  @override
  String get langFrench => 'फ्रेंच';

  @override
  String get langGerman => 'जर्मन';

  @override
  String get langJapanese => 'जापानी';

  @override
  String get langHebrew => 'हिब्रू';

  @override
  String get langChinese => 'चीनी';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langGujarati => 'गुजराती';

  @override
  String get langOdia => 'ओडिया';

  @override
  String get langBengali => 'बंगाली';

  @override
  String get langTulu => 'तुलु';

  @override
  String get langKonkani => 'कोंकणी';

  @override
  String get langUrdu => 'उर्दू';

  @override
  String get langItalian => 'इटालियन';

  @override
  String get langSpanish => 'स्पेनिश';

  @override
  String get langArabic => 'अरबी';

  @override
  String get langRussian => 'रूसी';

  @override
  String get langPortuguese => 'पुर्तगाली';

  @override
  String get langMaithili => 'मैथिली';

  @override
  String get langAssamese => 'असमिया';

  @override
  String get langPunjabi => 'पंजाबी';

  @override
  String get langOther => 'अन्य';

  @override
  String get preSessionSetup => 'सेशन सेटअप';

  @override
  String get timerPaused => 'रुकल';

  @override
  String get encryptionToggleTitle => 'हमर चिंतन एन्क्रिप्ट करू';

  @override
  String get encryptionToggleSubtitle =>
      'एहि डिवाइस पर अपन सत्रके पासवर्डसँ सुरक्षित करू';

  @override
  String get encryptionPasswordLabel => 'पासवर्ड';

  @override
  String get encryptionConfirmPasswordLabel => 'पासवर्डक पुष्टि करू';

  @override
  String get encryptionEnableButton => 'एन्क्रिप्शन सक्षम करू';

  @override
  String get encryptionErrorEmpty => 'एकटा पासवर्ड दर्ज करू';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'पासवर्ड कम सँ कम $minLength अक्षरक होबाक चाही';
  }

  @override
  String get encryptionErrorMismatch => 'पासवर्ड मेल नहि खाइछ';

  @override
  String get encryptionErrorGeneric =>
      'एन्क्रिप्शन सक्षम नहि कएल जा सकल। कृपया फेर प्रयास करू।';

  @override
  String get recoveryKeyScreenTitle => 'अपन रिकवरी की सहेजू';

  @override
  String get recoveryKeyWarning =>
      'जँ अहाँ अपन पासवर्ड बिसरि जाइ छी त ई अहाँक डेटा पुनःप्राप्त करबाक एकमात्र उपाय अछि। जँ दुनू हेरा जाइ त अहाँक डेटा स्थायी रूपसँ अप्राप्य भऽ जाएत।';

  @override
  String get recoveryKeyCopyButton => 'कॉपी करू';

  @override
  String get recoveryKeyShareButton => 'शेयर करू';

  @override
  String get recoveryKeyAckLabel =>
      'हम अपन रिकवरी की एकटा सुरक्षित जगहपर सहेजि लेने छी';

  @override
  String get recoveryKeyContinueButton => 'जारी राखू';

  @override
  String get recoveryKeyErrorGeneric =>
      'रिकवरी की जेनरेट नहि कएल जा सकल। कृपया फेर प्रयास करू।';

  @override
  String get unlockTitle => 'Citta अनलॉक करू';

  @override
  String get unlockSubtitle =>
      'अपन चिंतन तक पहुँचबाक लेल अपन पासवर्ड वा रिकवरी की दर्ज करू।';

  @override
  String get unlockInputLabel => 'पासवर्ड वा रिकवरी की';

  @override
  String get unlockSubmitButton => 'अनलॉक करू';

  @override
  String get unlockErrorEmpty => 'अपन पासवर्ड वा रिकवरी की दर्ज करू';

  @override
  String get unlockErrorGeneric =>
      'गलत पासवर्ड वा रिकवरी की। कृपया फेर प्रयास करू।';

  @override
  String get unlockErrorCorrupted =>
      'अहाँक एन्क्रिप्टेड डेटा पढ़ल नहि जा सकल। ई खराब भऽ सकैत अछि।';

  @override
  String get settingsEncryptionTitle => 'एन्क्रिप्शन';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'अहाँक सत्र एहि डिवाइसपर एन्क्रिप्टेड अछि';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'अपन सत्रके पासवर्डसँ सुरक्षित करू';

  @override
  String get enableEncryptionScreenTitle => 'एन्क्रिप्शन सक्षम करू';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'एन्क्रिप्शन अक्षम करू?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'अहाँक सत्र एहि डिवाइसपर फेरसँ सादा टेक्स्टक रूपमे राखल जाएत।';

  @override
  String get settingsEncryptionDisableConfirmButton => 'अक्षम करू';

  @override
  String get settingsEncryptionDisableError =>
      'एन्क्रिप्शन अक्षम नहि कएल जा सकल। कृपया फेर प्रयास करू।';

  @override
  String get settingsChangePasswordTitle => 'पासवर्ड बदलू';

  @override
  String get settingsChangePasswordSubtitle =>
      'अपन सत्रके सुरक्षित रखनिहार पासवर्ड अपडेट करू';

  @override
  String get changePasswordScreenTitle => 'पासवर्ड बदलू';

  @override
  String get changePasswordCurrentLabel => 'वर्तमान पासवर्ड';

  @override
  String get changePasswordNewLabel => 'नव पासवर्ड';

  @override
  String get changePasswordConfirmLabel => 'नव पासवर्डक पुष्टि करू';

  @override
  String get changePasswordSubmitButton => 'पासवर्ड बदलू';

  @override
  String get changePasswordErrorEmpty => 'अपन वर्तमान आ नव पासवर्ड दर्ज करू';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'नव पासवर्ड कम सँ कम $minLength अक्षरक होबाक चाही';
  }

  @override
  String get changePasswordErrorMismatch => 'नव पासवर्ड मेल नहि खाइछ';

  @override
  String get changePasswordErrorWrongCurrent => 'वर्तमान पासवर्ड गलत अछि';

  @override
  String get changePasswordErrorGeneric =>
      'पासवर्ड बदलल नहि जा सकल। कृपया फेर प्रयास करू।';

  @override
  String get changePasswordSuccess => 'पासवर्ड सफलतापूर्वक बदलल गेल';
}
