// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get actionCancel => 'రద్దు చేయి';

  @override
  String get actionSave => 'సేవ్ చేయి';

  @override
  String get actionSkip => 'దాటవేయి';

  @override
  String get actionContinue => 'కొనసాగించు';

  @override
  String get actionDelete => 'తొలగించు';

  @override
  String get actionAdd => 'జోడించు';

  @override
  String get actionBegin => 'ప్రారంభించు';

  @override
  String get navDhyana => 'ధ్యానం';

  @override
  String get navHistory => 'చరిత్ర';

  @override
  String get navStats => 'గణాంకాలు';

  @override
  String get navSettings => 'సెట్టింగులు';

  @override
  String get splashGreeting => 'నమస్కారం';

  @override
  String splashGreetingWithName(String name) {
    return 'నమస్కారం, $name';
  }

  @override
  String get splashTapToBegin => 'ప్రారంభించడానికి నొక్కండి';

  @override
  String get welcomeTitle => 'చిత్తకు స్వాగతం';

  @override
  String get welcomeNameHint => 'మీ పేరు నమోదు చేయండి';

  @override
  String get firstTimeSetupSubtitle =>
      'ప్రారంభించే ముందు కొన్ని విషయాలు సెట్ చేద్దాం.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'మీ థీమ్‌ని ఎంచుకోండి';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'మీ ప్రతిబింబాల కోసం ఎన్‌క్రిప్షన్ ఇప్పటికే ప్రారంభించబడింది.';

  @override
  String get firstTimeSetupContinueButton => 'ప్రారంభించండి';

  @override
  String get homeBegin => 'ప్రారంభం';

  @override
  String get homeCountdown => 'కౌంట్‌డౌన్';

  @override
  String get homeStopwatch => 'స్టాప్‌వాచ్';

  @override
  String get homeMin => 'నిమి';

  @override
  String get historyTitle => 'చరిత్ర';

  @override
  String historySelected(int count) {
    return '$count ఎంచుకున్నారు';
  }

  @override
  String get historyDeleteTitle => 'సెషన్లు తొలగించు';

  @override
  String historyDeleteConfirm(int count) {
    return '$count సెషన్లు తొలగించాలా? ఇది రద్దు చేయలేరు.';
  }

  @override
  String get historyFilterAll => 'అన్నీ';

  @override
  String get historyEmpty => 'ఇంకా సెషన్లు లేవు';

  @override
  String get historyEmptyHint =>
      'మీ మొదటి ధ్యాన సెషన్ పూర్తి చేయండి\nఇక్కడ చూడండి';

  @override
  String get statsTitle => 'గణాంకాలు';

  @override
  String get statsToggleCalendar => 'క్యాలెండర్ వ్యూ మార్చండి';

  @override
  String get statsCurrentStreak => 'ప్రస్తుత స్ట్రీక్';

  @override
  String get statsLongestStreak => 'పొడవైన స్ట్రీక్';

  @override
  String get statsTotalSessions => 'మొత్తం సెషన్లు';

  @override
  String get statsAverage => 'సగటు';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'రోజులు',
      one: 'రోజు',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'సెట్టింగులు';

  @override
  String get settingsProfile => 'ప్రొఫైల్';

  @override
  String get settingsName => 'పేరు';

  @override
  String get settingsNameNotSet => 'సెట్ చేయబడలేదు';

  @override
  String get settingsEditName => 'పేరు సవరించు';

  @override
  String get settingsAppearance => 'రూపం';

  @override
  String get settingsTheme => 'థీమ్';

  @override
  String get settingsThemeDark => 'డార్క్';

  @override
  String get settingsThemeLight => 'లైట్';

  @override
  String get settingsThemeSystem => 'సిస్టమ్';

  @override
  String get settingsLanguage => 'భాష';

  @override
  String get settingsColorPalette => 'రంగుల పాలెట్';

  @override
  String get paletteSage => 'సేజ్ ఆకుపచ్చ';

  @override
  String get paletteOcean => 'సముద్రం';

  @override
  String get paletteLavender => 'లావెండర్';

  @override
  String get paletteClay => 'బంకమట్టి';

  @override
  String get paletteSlate => 'స్లేట్';

  @override
  String get paletteAmber => 'అంబర్';

  @override
  String get paletteForest => 'అడవి';

  @override
  String get paletteHoysala => 'హోయసల';

  @override
  String get paletteRangoli => 'రంగవల్లి';

  @override
  String get paletteIlkal => 'ఇల్కల్';

  @override
  String get settingsLanguageSystem => 'సిస్టమ్ డిఫాల్ట్';

  @override
  String get settingsTimer => 'టైమర్';

  @override
  String get settingsDefaultMode => 'డిఫాల్ట్ మోడ్';

  @override
  String get settingsDefaultDuration => 'డిఫాల్ట్ వ్యవధి';

  @override
  String settingsDurationMinutes(int count) {
    return '$count నిమిషాలు';
  }

  @override
  String get settingsCountdown => 'కౌంట్‌డౌన్';

  @override
  String get settingsCountdownDesc => 'వ్యవధి నిర్ణయించు, టైమర్ తగ్గుతుంది';

  @override
  String get settingsStopwatch => 'స్టాప్‌వాచ్';

  @override
  String get settingsStopwatchDesc => 'ముక్త-అంత్యం, మానవీయంగా ఆపండి';

  @override
  String get settingsBellSounds => 'గంట శబ్దాలు';

  @override
  String get settingsStartBell => 'ప్రారంభ గంట';

  @override
  String get settingsEndBell => 'ముగింపు గంట';

  @override
  String get settingsIntervalBell => 'అంతర గంట';

  @override
  String get settingsBellNone => 'లేదు';

  @override
  String get settingsBellCustomFile => 'సొంత ఫైల్';

  @override
  String get settingsAudioFileMissing => 'ఫైల్ కనిపించడం లేదు';

  @override
  String get bellSoundBellMeditation => 'ధ్యాన గంట';

  @override
  String get bellSoundBrightTibetanBell => 'ప్రకాశవంతమైన టిబెటన్ గంట';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'చదునైన టిబెటన్ గాన పాత్ర';

  @override
  String get bellSoundIndianTempleBell => 'భారతీయ ఆలయ గంట';

  @override
  String get bellSoundSingingBell => 'గాన గంట';

  @override
  String get bellSoundTempleBells => 'ఆలయ గంటలు';

  @override
  String get bellSoundWindChime => 'గాలి గంటలు';

  @override
  String get bellSoundShivaBells => 'శివ గంటలు';

  @override
  String get bellSoundHinduTempleBells => 'హిందూ ఆలయ గంటలు';

  @override
  String get bellSoundGhanta => 'ఘంట (పూజ గంట)';

  @override
  String get bellSoundBrassBell => 'ఇత్తడి గంట';

  @override
  String get settingsPickFromDevice => 'పరికరం నుండి ఎంచుకోండి...';

  @override
  String get settingsEnableInterval => 'అంతర గంట ప్రారంభించు';

  @override
  String settingsIntervalEvery(int count) {
    return 'ప్రతి $count నిమి';
  }

  @override
  String get settingsOff => 'ఆఫ్';

  @override
  String get settingsIntervalDuration => 'అంతర వ్యవధి';

  @override
  String get settingsIntervalSound => 'అంతర శబ్దం';

  @override
  String get settingsBgMusic => 'నేపథ్య సంగీతం';

  @override
  String get settingsMusicFile => 'సంగీత ఫైల్';

  @override
  String get settingsMusicSelected => 'ఎంచుకున్నారు';

  @override
  String get settingsMusicNone => 'లేదు';

  @override
  String get settingsRemoveMusic => 'నేపథ్య సంగీతం తొలగించు';

  @override
  String get settingsTags => 'ట్యాగులు';

  @override
  String get settingsAddTag => '+ జోడించు';

  @override
  String get settingsAddTagTitle => 'ట్యాగ్ జోడించు';

  @override
  String get settingsAddTagHint => 'ఉదా., దృష్టి';

  @override
  String get settingsQuotes => 'కోట్లు';

  @override
  String get settingsAddCustomQuote => 'కస్టమ్ కోట్ జోడించు';

  @override
  String settingsUserQuotes(int count) {
    return '$count వినియోగదారు కోట్లు';
  }

  @override
  String get settingsData => 'డేటా';

  @override
  String get settingsExport => 'డేటా ఎగుమతి';

  @override
  String get settingsExportDesc =>
      'మీ సెషన్లను JSON గా సేవ్ చేయండి లేదా పంచుకోండి';

  @override
  String get settingsImport => 'డేటా దిగుమతి';

  @override
  String get settingsImportDesc => 'చిత్త JSON ఫైల్ నుండి లోడ్ చేయండి';

  @override
  String get settingsImportReplaceMsg =>
      'అన్ని ఉన్న డేటా భర్తీ చేయాలా, లేదా ప్రస్తుత డేటాతో విలీనం చేయాలా?';

  @override
  String get settingsMerge => 'విలీనం';

  @override
  String get settingsReplaceAll => 'అన్నీ భర్తీ చేయి';

  @override
  String get settingsImportSuccess => 'డేటా విజయవంతంగా దిగుమతి అయింది';

  @override
  String get settingsImportError => 'చెల్లని దిగుమతి ఫైల్';

  @override
  String settingsExportFailed(String error) {
    return 'ఎగుమతి విఫలమైంది: $error';
  }

  @override
  String get settingsExportChooseTitle => 'డేటా ఎగుమతి చేయండి';

  @override
  String get settingsExportChooseMsg =>
      'సాధారణ JSON గా ఎగుమతి చేయాలా, లేదా ఎన్‌క్రిప్టెడ్‌గానా?';

  @override
  String get settingsExportChoosePlain => 'సాధారణ JSON';

  @override
  String get settingsExportChooseEncrypted => 'ఎన్‌క్రిప్టెడ్';

  @override
  String get settingsExportDestMsg =>
      'ఎగుమతిని ఈ పరికరంలోని ఫైల్‌లో సేవ్ చేయాలా, లేక వేరే యాప్‌తో పంచుకోవాలా?';

  @override
  String get settingsExportSaveToFile => 'ఫైల్‌లో సేవ్ చేయండి';

  @override
  String get settingsExportShare => 'పంచుకోండి';

  @override
  String get settingsExportSaved => 'ఎగుమతి సేవ్ అయింది';

  @override
  String get settingsImportEncryptedTitle => 'ఎన్‌క్రిప్టెడ్ ఎగుమతి';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ఈ ఎగుమతిని ఎన్‌క్రిప్ట్ చేయడానికి ఉపయోగించిన పాస్‌వర్డ్ లేదా రికవరీ కీని నమోదు చేయండి.';

  @override
  String get settingsImportEncryptedInputLabel => 'పాస్‌వర్డ్ లేదా రికవరీ కీ';

  @override
  String get settingsImportEncryptedSubmitButton => 'అన్‌లాక్ చేయండి';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'పాస్‌వర్డ్ లేదా రికవరీ కీని నమోదు చేయండి';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'తప్పు పాస్‌వర్డ్ లేదా రికవరీ కీ. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get notesTitle => 'సెషన్ నోట్స్';

  @override
  String get notesPrompt => 'మీ సాధన ఎలా ఉంది?';

  @override
  String get notesHint => 'మీ అనుభవం గురించి రాయండి...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 పదాలు';
  }

  @override
  String get notesTags => 'ట్యాగులు';

  @override
  String get notesDiscardMessage =>
      'మీ నోట్ మరియు ట్యాగులను విస్మరించాలా? సెషన్ మాత్రం సేవ్ చేయబడే ఉంటుంది.';

  @override
  String get notesDiscardConfirm => 'విస్మరించు';

  @override
  String get notesKeepEditing => 'సవరణ కొనసాగించు';

  @override
  String get sessionComplete => 'సెషన్ పూర్తి';

  @override
  String get sessionTitle => 'సెషన్';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'కౌంట్‌డౌన్';

  @override
  String get sessionStopwatch => 'స్టాప్‌వాచ్';

  @override
  String get sessionCompleted => 'పూర్తయింది';

  @override
  String get sessionNotes => 'నోట్స్';

  @override
  String get sessionNoNotes => 'ఈ సెషన్‌కు నోట్స్ లేవు';

  @override
  String get addQuoteTitle => 'కోట్ జోడించు';

  @override
  String get addQuoteOriginalText => 'మూల పాఠం *';

  @override
  String get addQuoteOriginalHint => 'మూల లిపిలో కోట్ నమోదు చేయండి...';

  @override
  String get addQuoteLanguage => 'భాష';

  @override
  String get addQuoteTranslation => 'ఇంగ్లీష్ అనువాదం *';

  @override
  String get addQuoteTranslationHint => 'ఇంగ్లీష్ అనువాదం నమోదు చేయండి...';

  @override
  String get addQuoteSource => 'మూలం';

  @override
  String get addQuoteSourceHint => 'ఉదా., భగవద్గీత';

  @override
  String get addQuoteReference => 'సూచన';

  @override
  String get addQuoteReferenceHint => 'ఉదా., అధ్యాయం 2, శ్లోకం 47';

  @override
  String get addQuoteSave => 'కోట్ సేవ్ చేయి';

  @override
  String get addQuoteAdded => 'కోట్ జోడించబడింది';

  @override
  String get langEnglish => 'ఇంగ్లీష్';

  @override
  String get langHindi => 'హిందీ';

  @override
  String get langKannada => 'కన్నడ';

  @override
  String get langSanskrit => 'సంస్కృతం';

  @override
  String get langTelugu => 'తెలుగు';

  @override
  String get langTamil => 'తమిళం';

  @override
  String get langMalayalam => 'మలయాళం';

  @override
  String get langFrench => 'ఫ్రెంచ్';

  @override
  String get langGerman => 'జర్మన్';

  @override
  String get langJapanese => 'జపనీస్';

  @override
  String get langHebrew => 'హీబ్రూ';

  @override
  String get langChinese => 'చైనీస్';

  @override
  String get langMarathi => 'మరాఠీ';

  @override
  String get langGujarati => 'గుజరాతీ';

  @override
  String get langOdia => 'ఒడియా';

  @override
  String get langBengali => 'బెంగాలీ';

  @override
  String get langTulu => 'తుళు';

  @override
  String get langKonkani => 'కొంకణి';

  @override
  String get langUrdu => 'ఉర్దూ';

  @override
  String get langItalian => 'ఇటాలియన్';

  @override
  String get langSpanish => 'స్పానిష్';

  @override
  String get langArabic => 'అరబిక్';

  @override
  String get langRussian => 'రష్యన్';

  @override
  String get langPortuguese => 'పోర్చుగీస్';

  @override
  String get langMaithili => 'మైథిలి';

  @override
  String get langAssamese => 'అస్సామీ';

  @override
  String get langPunjabi => 'పంజాబీ';

  @override
  String get langOther => 'ఇతర';

  @override
  String get preSessionSetup => 'సెషన్ సెటప్';

  @override
  String get timerPaused => 'ఆపబడింది';

  @override
  String get encryptionToggleTitle => 'నా ప్రతిబింబాలను ఎన్‌క్రిప్ట్ చేయండి';

  @override
  String get encryptionToggleSubtitle =>
      'ఈ పరికరంలో మీ సెషన్‌లను పాస్‌వర్డ్‌తో రక్షించండి';

  @override
  String get encryptionPasswordLabel => 'పాస్‌వర్డ్';

  @override
  String get encryptionConfirmPasswordLabel => 'పాస్‌వర్డ్‌ని నిర్ధారించండి';

  @override
  String get encryptionEnableButton => 'ఎన్‌క్రిప్షన్‌ని ప్రారంభించండి';

  @override
  String get encryptionErrorEmpty => 'పాస్‌వర్డ్‌ని నమోదు చేయండి';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'పాస్‌వర్డ్ కనీసం $minLength అక్షరాలు ఉండాలి';
  }

  @override
  String get encryptionErrorMismatch => 'పాస్‌వర్డ్‌లు సరిపోలడం లేదు';

  @override
  String get encryptionErrorGeneric =>
      'ఎన్‌క్రిప్షన్‌ని ప్రారంభించలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get recoveryKeyScreenTitle => 'మీ రికవరీ కీని సేవ్ చేయండి';

  @override
  String get recoveryKeyWarning =>
      'మీరు పాస్‌వర్డ్‌ని మర్చిపోతే మీ డేటాను తిరిగి పొందడానికి ఇదే ఏకైక మార్గం. రెండూ కోల్పోతే, మీ డేటా శాశ్వతంగా తిరిగి పొందలేని విధంగా మారిపోతుంది.';

  @override
  String get recoveryKeyCopyButton => 'కాపీ చేయండి';

  @override
  String get recoveryKeyShareButton => 'షేర్ చేయండి';

  @override
  String get recoveryKeyAckLabel =>
      'నేను నా రికవరీ కీని సురక్షితమైన స్థలంలో సేవ్ చేశాను';

  @override
  String get recoveryKeyContinueButton => 'కొనసాగించు';

  @override
  String get recoveryKeyErrorGeneric =>
      'రికవరీ కీని రూపొందించలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get unlockTitle => 'Citta ని అన్‌లాక్ చేయండి';

  @override
  String get unlockSubtitle =>
      'మీ ప్రతిబింబాలను యాక్సెస్ చేయడానికి పాస్‌వర్డ్ లేదా రికవరీ కీని నమోదు చేయండి.';

  @override
  String get unlockInputLabel => 'పాస్‌వర్డ్ లేదా రికవరీ కీ';

  @override
  String get unlockSubmitButton => 'అన్‌లాక్ చేయండి';

  @override
  String get unlockErrorEmpty => 'మీ పాస్‌వర్డ్ లేదా రికవరీ కీని నమోదు చేయండి';

  @override
  String get unlockErrorGeneric =>
      'తప్పు పాస్‌వర్డ్ లేదా రికవరీ కీ. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get unlockErrorCorrupted =>
      'మీ ఎన్‌క్రిప్టెడ్ డేటాను చదవలేకపోయాము. అది దెబ్బతిని ఉండవచ్చు.';

  @override
  String get settingsEncryptionTitle => 'ఎన్‌క్రిప్షన్';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'మీ సెషన్‌లు ఈ పరికరంలో ఎన్‌క్రిప్ట్ చేయబడ్డాయి';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'పాస్‌వర్డ్‌తో మీ సెషన్‌లను రక్షించండి';

  @override
  String get enableEncryptionScreenTitle => 'ఎన్‌క్రిప్షన్‌ని ప్రారంభించండి';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'ఎన్‌క్రిప్షన్‌ని నిలిపివేయాలా?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'మీ సెషన్‌లు ఈ పరికరంలో మళ్లీ సాదా టెక్స్ట్‌గా నిల్వ చేయబడతాయి.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'నిలిపివేయండి';

  @override
  String get settingsEncryptionDisableError =>
      'ఎన్‌క్రిప్షన్‌ని నిలిపివేయలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get settingsChangePasswordTitle => 'పాస్‌వర్డ్‌ని మార్చండి';

  @override
  String get settingsChangePasswordSubtitle =>
      'మీ సెషన్‌లను రక్షించే పాస్‌వర్డ్‌ని అప్‌డేట్ చేయండి';

  @override
  String get changePasswordScreenTitle => 'పాస్‌వర్డ్‌ని మార్చండి';

  @override
  String get changePasswordCurrentLabel => 'ప్రస్తుత పాస్‌వర్డ్';

  @override
  String get changePasswordNewLabel => 'కొత్త పాస్‌వర్డ్';

  @override
  String get changePasswordConfirmLabel => 'కొత్త పాస్‌వర్డ్‌ని నిర్ధారించండి';

  @override
  String get changePasswordSubmitButton => 'పాస్‌వర్డ్‌ని మార్చండి';

  @override
  String get changePasswordErrorEmpty =>
      'మీ ప్రస్తుత మరియు కొత్త పాస్‌వర్డ్‌ని నమోదు చేయండి';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'కొత్త పాస్‌వర్డ్ కనీసం $minLength అక్షరాలు ఉండాలి';
  }

  @override
  String get changePasswordErrorMismatch => 'కొత్త పాస్‌వర్డ్‌లు సరిపోలడం లేదు';

  @override
  String get changePasswordErrorWrongCurrent => 'ప్రస్తుత పాస్‌వర్డ్ తప్పు';

  @override
  String get changePasswordErrorGeneric =>
      'పాస్‌వర్డ్‌ని మార్చలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get changePasswordSuccess => 'పాస్‌వర్డ్ విజయవంతంగా మార్చబడింది';
}
