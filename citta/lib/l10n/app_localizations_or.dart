// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oriya (`or`).
class AppLocalizationsOr extends AppLocalizations {
  AppLocalizationsOr([String locale = 'or']) : super(locale);

  @override
  String get actionCancel => 'ବାତିଲ';

  @override
  String get actionSave => 'ସଞ୍ଚୟ';

  @override
  String get actionSkip => 'ଛାଡ଼ନ୍ତୁ';

  @override
  String get actionContinue => 'ଜାରି ରଖନ୍ତୁ';

  @override
  String get actionDelete => 'ଲିଭାନ୍ତୁ';

  @override
  String get actionAdd => 'ଯୋଡ଼ନ୍ତୁ';

  @override
  String get actionBegin => 'ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get navDhyana => 'ଧ୍ୟାନ';

  @override
  String get navHistory => 'ଇତିହାସ';

  @override
  String get navStats => 'ପରିସଂଖ୍ୟାନ';

  @override
  String get navSettings => 'ସେଟିଂ';

  @override
  String get splashGreeting => 'ନମସ୍କାର';

  @override
  String splashGreetingWithName(String name) {
    return 'ନମସ୍କାର, $name';
  }

  @override
  String get splashTapToBegin => 'ଆରମ୍ଭ କରିବାକୁ ଟ୍ୟାପ୍ କରନ୍ତୁ';

  @override
  String get welcomeTitle => 'Citta ରେ ଆପଣଙ୍କୁ ସ୍ୱାଗତ';

  @override
  String get welcomeNameHint => 'ଆପଣଙ୍କ ନାମ ଲିଖନ୍ତୁ';

  @override
  String get firstTimeSetupSubtitle =>
      'ଆରମ୍ଭ କରିବା ପୂର୍ବରୁ ଚାଲନ୍ତୁ କିଛି ଜିନିଷ ସେଟ୍ କରିବା।';

  @override
  String get firstTimeSetupThemeSectionTitle => 'ଆପଣଙ୍କ ଥିମ୍ ବାଛନ୍ତୁ';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'ଆପଣଙ୍କ ଚିନ୍ତନ ପାଇଁ ଏନକ୍ରିପସନ୍ ପୂର୍ବରୁ ସକ୍ଷମ କରାଯାଇଛି।';

  @override
  String get firstTimeSetupContinueButton => 'ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get homeBegin => 'ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get homeCountdown => 'କାଉଣ୍ଟଡାଉନ';

  @override
  String get homeStopwatch => 'ଷ୍ଟପୱାଚ';

  @override
  String get homeMin => 'ମିନିଟ';

  @override
  String get historyTitle => 'ଇତିହାସ';

  @override
  String historySelected(int count) {
    return '$countଟି ଚୟନିତ';
  }

  @override
  String get historyDeleteTitle => 'ସ‌ଶନ ଲିଭାନ୍ତୁ';

  @override
  String historyDeleteConfirm(int count) {
    return '$countଟି ସେସନ ବିଲୋପ କରିବେ? ଏହାକୁ ପୁଣି ଫେରାଇ ହେବ ନାହିଁ।';
  }

  @override
  String get historyFilterAll => 'ସବୁ';

  @override
  String get historyEmpty => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ସ‌ଶନ ନାହିଁ';

  @override
  String get historyEmptyHint =>
      'ଆପଣଙ୍କ ପ୍ରଥମ ଧ୍ୟାନ ସେସନ ସମ୍ପୂର୍ଣ୍ଣ କରନ୍ତୁ\nଏହା ଏଠାରେ ଦେଖାଯିବ';

  @override
  String get statsTitle => 'ପରିସଂଖ୍ୟାନ';

  @override
  String get statsToggleCalendar => 'କ୍ୟାଲେଣ୍ଡର ଦୃଶ୍ୟ ବଦଳାନ୍ତୁ';

  @override
  String get statsCurrentStreak => 'ବର୍ତ୍ତମାନ ଧାରା';

  @override
  String get statsLongestStreak => 'ଦୀର୍ଘତମ ଧାରା';

  @override
  String get statsTotalSessions => 'ମୋଟ ସ‌ଶନ';

  @override
  String get statsAverage => 'ହାରାହାରି';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ଦିନ',
      one: 'ଦିନ',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ସେଟିଂସ';

  @override
  String get settingsProfile => 'ପ୍ରୋଫାଇଲ';

  @override
  String get settingsName => 'ନାମ';

  @override
  String get settingsNameNotSet => 'ସେଟ କରାଯାଇନାହିଁ';

  @override
  String get settingsEditName => 'ନାମ ସମ୍ପାଦନ କରନ୍ତୁ';

  @override
  String get settingsAppearance => 'ରୂପ';

  @override
  String get settingsTheme => 'ଥିମ';

  @override
  String get settingsThemeDark => 'ଗାଢ଼';

  @override
  String get settingsThemeLight => 'ହାଲୁକା';

  @override
  String get settingsThemeSystem => 'ସିଷ୍ଟମ';

  @override
  String get settingsLanguage => 'ଭାଷା';

  @override
  String get settingsColorPalette => 'ରଙ୍ଗ ପାଲେଟ୍';

  @override
  String get paletteSage => 'ସେଜ୍ ସବୁଜ';

  @override
  String get paletteOcean => 'ମହାସାଗର';

  @override
  String get paletteLavender => 'ଲାଭେଣ୍ଡର';

  @override
  String get paletteClay => 'ଚିକିଟା ମାଟି';

  @override
  String get paletteSlate => 'ସ୍ଲେଟ୍';

  @override
  String get paletteAmber => 'ଆମ୍ବର';

  @override
  String get paletteForest => 'ଅରଣ୍ୟ';

  @override
  String get paletteHoysala => 'ହୋୟସଳ';

  @override
  String get paletteRangoli => 'ରଙ୍ଗୋଲି';

  @override
  String get paletteIlkal => 'ଇଲକଲ';

  @override
  String get settingsLanguageSystem => 'ସିଷ୍ଟମ ଡିଫଲ୍ଟ';

  @override
  String get settingsTimer => 'ଟାଇମର';

  @override
  String get settingsDefaultMode => 'ଡିଫଲ୍ଟ ମୋଡ';

  @override
  String get settingsDefaultDuration => 'ଡିଫଲ୍ଟ ଅବଧି';

  @override
  String settingsDurationMinutes(int count) {
    return '$count ମିନିଟ';
  }

  @override
  String get settingsCountdown => 'କାଉଣ୍ଟଡାଉନ';

  @override
  String get settingsCountdownDesc => 'ଅବଧି ସ୍ଥିର କରନ୍ତୁ, ଟାଇମର ଓଲଟା ଗଣିବ';

  @override
  String get settingsStopwatch => 'ଷ୍ଟପୱାଚ';

  @override
  String get settingsStopwatchDesc => 'ସମୟ ସୀମା ବିନା, ନିଜେ ବନ୍ଦ କରନ୍ତୁ';

  @override
  String get settingsBellSounds => 'ଘଣ୍ଟି ଶବ୍ଦ';

  @override
  String get settingsStartBell => 'ଆରମ୍ଭ ଘଣ୍ଟି';

  @override
  String get settingsEndBell => 'ସମାପ୍ତି ଘଣ୍ଟି';

  @override
  String get settingsIntervalBell => 'ବିରତି ଘଣ୍ଟି';

  @override
  String get settingsBellNone => 'କିଛି ନାହିଁ';

  @override
  String get settingsBellCustomFile => 'ନିଜ ଫାଇଲ';

  @override
  String get settingsAudioFileMissing => 'ଫାଇଲ ମିଳୁନାହିଁ';

  @override
  String get bellSoundBellMeditation => 'ଧ୍ୟାନ ଘଣ୍ଟି';

  @override
  String get bellSoundBrightTibetanBell => 'ଉଜ୍ଜ୍ୱଳ ତିବ୍ବତୀ ଘଣ୍ଟି';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'ଚେପ୍ଟା ତିବ୍ବତୀ ଗାୟନ ପାତ୍ର';

  @override
  String get bellSoundIndianTempleBell => 'ଭାରତୀୟ ମନ୍ଦିର ଘଣ୍ଟି';

  @override
  String get bellSoundSingingBell => 'ଗାୟନ ଘଣ୍ଟି';

  @override
  String get bellSoundTempleBells => 'ମନ୍ଦିର ଘଣ୍ଟି ସମୂହ';

  @override
  String get bellSoundWindChime => 'ପବନ ଘଣ୍ଟି';

  @override
  String get bellSoundShivaBells => 'ଶିବ ଘଣ୍ଟି';

  @override
  String get bellSoundHinduTempleBells => 'ହିନ୍ଦୁ ମନ୍ଦିର ଘଣ୍ଟି ସମୂହ';

  @override
  String get bellSoundGhanta => 'ଘଣ୍ଟା (ପୂଜା ଘଣ୍ଟି)';

  @override
  String get bellSoundBrassBell => 'ପିତଳ ଘଣ୍ଟି';

  @override
  String get settingsPickFromDevice => 'ଡିଭାଇସରୁ ବାଛନ୍ତୁ...';

  @override
  String get settingsEnableInterval => 'ବିରତି ଘଣ୍ଟି ସକ୍ରିୟ କରନ୍ତୁ';

  @override
  String settingsIntervalEvery(int count) {
    return 'ପ୍ରତି $count ମିନିଟରେ';
  }

  @override
  String get settingsOff => 'ବନ୍ଦ';

  @override
  String get settingsIntervalDuration => 'ବିରତି ଅବଧି';

  @override
  String get settingsIntervalSound => 'ବିରତି ଶବ୍ଦ';

  @override
  String get settingsBgMusic => 'ପୃଷ୍ଠଭୂମି ସଙ୍ଗୀତ';

  @override
  String get settingsMusicFile => 'ସଙ୍ଗୀତ ଫାଇଲ';

  @override
  String get settingsMusicSelected => 'ଚୟନିତ';

  @override
  String get settingsMusicNone => 'କିଛି ନାହିଁ';

  @override
  String get settingsRemoveMusic => 'ପୃଷ୍ଠଭୂମି ସଙ୍ଗୀତ ହଟାନ୍ତୁ';

  @override
  String get settingsTags => 'ଟ୍ୟାଗ';

  @override
  String get settingsAddTag => '+ ଯୋଡନ୍ତୁ';

  @override
  String get settingsAddTagTitle => 'ଟ୍ୟାଗ ଯୋଡନ୍ତୁ';

  @override
  String get settingsAddTagHint => 'ଯେପରି, ଏକାଗ୍ର';

  @override
  String get settingsQuotes => 'ଉଦ୍ଧୃତି';

  @override
  String get settingsAddCustomQuote => 'ନିଜ ଉଦ୍ଧୃତି ଯୋଡନ୍ତୁ';

  @override
  String settingsUserQuotes(int count) {
    return '$countଟି ନିଜ ଉଦ୍ଧୃତି';
  }

  @override
  String get settingsData => 'ଡାଟା';

  @override
  String get settingsExport => 'ଡାଟା ରପ୍ତାନି';

  @override
  String get settingsExportDesc =>
      'ଆପଣଙ୍କ ସେସନ ଓ ସେଟିଂସ JSON ଭାବରେ ସେଭ କରନ୍ତୁ କିମ୍ବା ସେୟାର କରନ୍ତୁ';

  @override
  String get settingsImport => 'ଡାଟା ଆମଦାନି';

  @override
  String get settingsImportDesc => 'Citta JSON ରପ୍ତାନି ଫାଇଲରୁ ଲୋଡ କରନ୍ତୁ';

  @override
  String get settingsImportReplaceMsg =>
      'ସମସ୍ତ ବିଦ୍ୟମାନ ଡାଟା ବଦଳାଇବେ, ନା ବର୍ତ୍ତମାନ ଡାଟା ସହ ମିଶାଇବେ?';

  @override
  String get settingsMerge => 'ମିଶାନ୍ତୁ';

  @override
  String get settingsReplaceAll => 'ସବୁ ବଦଳାନ୍ତୁ';

  @override
  String get settingsImportSuccess => 'ଡାଟା ସଫଳତାର ସହ ଆମଦାନି ହେଲା';

  @override
  String get settingsImportError => 'ଅବୈଧ ଆମଦାନି ଫାଇଲ';

  @override
  String settingsExportFailed(String error) {
    return 'ରପ୍ତାନି ବିଫଳ: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ଡାଟା ରପ୍ତାନି କରନ୍ତୁ';

  @override
  String get settingsExportChooseMsg =>
      'ସାଧାରଣ JSON ଭାବରେ ରପ୍ତାନି କରିବେ, ନା ଏନକ୍ରିପ୍ଟେଡ୍?';

  @override
  String get settingsExportChoosePlain => 'ସାଧାରଣ JSON';

  @override
  String get settingsExportChooseEncrypted => 'ଏନକ୍ରିପ୍ଟେଡ୍';

  @override
  String get settingsExportDestMsg =>
      'ଏକ୍ସପୋର୍ଟକୁ ଏହି ଡିଭାଇସର ଏକ ଫାଇଲରେ ସେଭ କରିବେ, ନା ଅନ୍ୟ ଏକ ଆପ ସହ ସେୟାର କରିବେ?';

  @override
  String get settingsExportSaveToFile => 'ଫାଇଲରେ ସେଭ କରନ୍ତୁ';

  @override
  String get settingsExportShare => 'ସେୟାର କରନ୍ତୁ';

  @override
  String get settingsExportSaved => 'ଏକ୍ସପୋର୍ଟ ସେଭ ହେଲା';

  @override
  String get settingsImportEncryptedTitle => 'ଏନକ୍ରିପ୍ଟେଡ୍ ରପ୍ତାନି';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ଏହି ରପ୍ତାନିକୁ ଏନକ୍ରିପ୍ଟ କରିବାକୁ ବ୍ୟବହୃତ ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ ପ୍ରବେଶ କରନ୍ତୁ।';

  @override
  String get settingsImportEncryptedInputLabel => 'ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ';

  @override
  String get settingsImportEncryptedSubmitButton => 'ଅନଲକ୍ କରନ୍ତୁ';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ ପ୍ରବେଶ କରନ୍ତୁ';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ଭୁଲ ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get notesTitle => 'ସେସନ ଟିପ୍ପଣୀ';

  @override
  String get notesPrompt => 'ଆପଣଙ୍କ ଅଭ୍ୟାସ କିପରି ଥିଲା?';

  @override
  String get notesHint =>
      'ଆପଣଙ୍କ ଅନୁଭୂତି ବିଷୟରେ ଲେଖନ୍ତୁ... (ସାଧାରଣ ପାଠ୍ୟ କିମ୍ବା Markdown)';

  @override
  String notesWordCount(int count) {
    return '$count / 500 ଶବ୍ଦ';
  }

  @override
  String get notesTags => 'ଟ୍ୟାଗ';

  @override
  String get notesDiscardMessage =>
      'ଆପଣଙ୍କ ଟିପ୍ପଣୀ ଓ ଟ୍ୟାଗ ବାଦ ଦେବେ କି? ସେସନଟି ନିଜେ ସଞ୍ଚିତ ହୋଇ ରହିବ।';

  @override
  String get notesDiscardConfirm => 'ବାଦ ଦିଅନ୍ତୁ';

  @override
  String get notesKeepEditing => 'ସମ୍ପାଦନା ଜାରି ରଖନ୍ତୁ';

  @override
  String get sessionComplete => 'ସ‌ଶନ ସ‌ମ୍ପୂର୍ଣ';

  @override
  String get sessionTitle => 'ସ‌ଶନ';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'କାଉଣ୍ଟଡାଉନ';

  @override
  String get sessionStopwatch => 'ଷ୍ଟପୱାଚ';

  @override
  String get sessionCompleted => 'ସ‌ମ୍ପୂର୍ଣ';

  @override
  String get sessionNotes => 'ଟିପ୍ପଣୀ';

  @override
  String get sessionNoNotes => 'ଏହି ସେସନ ପାଇଁ କୌଣସି ଟିପ୍ପଣୀ ନାହିଁ';

  @override
  String get addQuoteTitle => 'ଉଦ୍ଧୃତି ଯୋଡନ୍ତୁ';

  @override
  String get addQuoteOriginalText => 'ମୂଳ ପାଠ୍ୟ *';

  @override
  String get addQuoteOriginalHint => 'ଉଦ୍ଧୃତିଟି ମୂଳ ଲିପିରେ ଲେଖନ୍ତୁ...';

  @override
  String get addQuoteLanguage => 'ଭାଷା';

  @override
  String get addQuoteTranslation => 'ଇଂରାଜୀ ଅନୁବାଦ *';

  @override
  String get addQuoteTranslationHint => 'ଇଂରାଜୀ ଅନୁବାଦ ଲେଖନ୍ତୁ...';

  @override
  String get addQuoteSource => 'ଉତ୍ସ';

  @override
  String get addQuoteSourceHint => 'ଯେପରି, ଭଗବଦ୍ ଗୀତା';

  @override
  String get addQuoteReference => 'ସନ୍ଦର୍ଭ';

  @override
  String get addQuoteReferenceHint => 'ଯେପରି, ଅଧ୍ୟାୟ 2, ଶ୍ଳୋକ 47';

  @override
  String get addQuoteSave => 'ଉଦ୍ଧୃତି ସେଭ କରନ୍ତୁ';

  @override
  String get addQuoteAdded => 'ଉଦ୍ଧୃତି ଯୋଡାଗଲା';

  @override
  String get langEnglish => 'ଇଂରାଜୀ';

  @override
  String get langHindi => 'ହିନ୍ଦୀ';

  @override
  String get langKannada => 'କନ୍ନଡ';

  @override
  String get langSanskrit => 'ସଂସ୍କୃତ';

  @override
  String get langTelugu => 'ତେଲୁଗୁ';

  @override
  String get langTamil => 'ତାମିଲ';

  @override
  String get langMalayalam => 'ମଲୟାଳମ';

  @override
  String get langFrench => 'ଫ୍ରେଞ୍ଚ';

  @override
  String get langGerman => 'ଜର୍ମାନ';

  @override
  String get langJapanese => 'ଜାପାନୀ';

  @override
  String get langHebrew => 'ହିବ୍ରୁ';

  @override
  String get langChinese => 'ଚୀନୀ';

  @override
  String get langMarathi => 'ମରାଠୀ';

  @override
  String get langGujarati => 'ଗୁଜୁରାଟୀ';

  @override
  String get langOdia => 'ଓଡ଼ିଆ';

  @override
  String get langBengali => 'ବଙ୍ଗାଳୀ';

  @override
  String get langTulu => 'ତୁଳୁ';

  @override
  String get langKonkani => 'କୋଙ୍କଣୀ';

  @override
  String get langUrdu => 'ଉର୍ଦ୍ଦୁ';

  @override
  String get langItalian => 'ଇଟାଲୀୟ';

  @override
  String get langSpanish => 'ସ୍ପ୍ୟାନିଶ';

  @override
  String get langArabic => 'ଆରବୀ';

  @override
  String get langRussian => 'ରଷ୍ୟ';

  @override
  String get langPortuguese => 'ପୋର୍ଚୁଗୀଜ';

  @override
  String get langMaithili => 'ମୈଥିଳୀ';

  @override
  String get langAssamese => 'ଅସମୀୟା';

  @override
  String get langPunjabi => 'ପଞ୍ଜାବୀ';

  @override
  String get langOther => 'ଅନ୍ୟ';

  @override
  String get preSessionSetup => 'ସ‌ଶନ ସେଟଅପ';

  @override
  String get timerPaused => 'ବିରତ';

  @override
  String get encryptionToggleTitle => 'ମୋର ଚିନ୍ତନ ଏନକ୍ରିପ୍ଟ କରନ୍ତୁ';

  @override
  String get encryptionToggleSubtitle =>
      'ଏହି ଡିଭାଇସରେ ଆପଣଙ୍କ ସେସନଗୁଡ଼ିକୁ ପାସୱାର୍ଡ ସହିତ ସୁରକ୍ଷିତ କରନ୍ତୁ';

  @override
  String get encryptionPasswordLabel => 'ପାସୱାର୍ଡ';

  @override
  String get encryptionConfirmPasswordLabel => 'ପାସୱାର୍ଡ ନିଶ୍ଚିତ କରନ୍ତୁ';

  @override
  String get encryptionEnableButton => 'ଏନକ୍ରିପସନ୍ ସକ୍ଷମ କରନ୍ତୁ';

  @override
  String get encryptionErrorEmpty => 'ଏକ ପାସୱାର୍ଡ ପ୍ରବେଶ କରନ୍ତୁ';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'ପାସୱାର୍ଡ ଅତି କମରେ $minLength ଅକ୍ଷରର ହେବା ଆବଶ୍ୟକ';
  }

  @override
  String get encryptionErrorMismatch => 'ପାସୱାର୍ଡଗୁଡ଼ିକ ମେଳ ଖାଉନାହିଁ';

  @override
  String get encryptionErrorGeneric =>
      'ଏନକ୍ରିପସନ୍ ସକ୍ଷମ କରାଯାଇପାରିଲା ନାହିଁ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get recoveryKeyScreenTitle => 'ଆପଣଙ୍କ ରିକଭରୀ କୀ ସେଭ୍ କରନ୍ତୁ';

  @override
  String get recoveryKeyWarning =>
      'ଆପଣ ପାସୱାର୍ଡ ଭୁଲିଗଲେ ଆପଣଙ୍କ ଡାଟା ପୁନରୁଦ୍ଧାର କରିବାର ଏହା ହିଁ ଏକମାତ୍ର ଉପାୟ। ଉଭୟ ହରାଇଲେ, ଆପଣଙ୍କ ଡାଟା ସ୍ଥାୟୀ ଭାବରେ ଅପ୍ରାପ୍ୟ ହୋଇଯିବ।';

  @override
  String get recoveryKeyCopyButton => 'କପି କରନ୍ତୁ';

  @override
  String get recoveryKeyShareButton => 'ସେୟାର୍ କରନ୍ତୁ';

  @override
  String get recoveryKeyAckLabel =>
      'ମୁଁ ମୋର ରିକଭରୀ କୀ ଏକ ସୁରକ୍ଷିତ ସ୍ଥାନରେ ସେଭ୍ କରିଛି';

  @override
  String get recoveryKeyContinueButton => 'ଜାରି ରଖନ୍ତୁ';

  @override
  String get recoveryKeyErrorGeneric =>
      'ରିକଭରୀ କୀ ସୃଷ୍ଟି କରାଯାଇପାରିଲା ନାହିଁ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get unlockTitle => 'Citta ଅନଲକ୍ କରନ୍ତୁ';

  @override
  String get unlockSubtitle =>
      'ଆପଣଙ୍କ ଚିନ୍ତନ ଦେଖିବାକୁ ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ ପ୍ରବେଶ କରନ୍ତୁ।';

  @override
  String get unlockInputLabel => 'ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ';

  @override
  String get unlockSubmitButton => 'ଅନଲକ୍ କରନ୍ତୁ';

  @override
  String get unlockErrorEmpty =>
      'ଆପଣଙ୍କ ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ ପ୍ରବେଶ କରନ୍ତୁ';

  @override
  String get unlockErrorGeneric =>
      'ଭୁଲ ପାସୱାର୍ଡ କିମ୍ବା ରିକଭରୀ କୀ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get unlockErrorCorrupted =>
      'ଆପଣଙ୍କ ଏନକ୍ରିପ୍ଟେଡ୍ ଡାଟା ପଢ଼ାଯାଇପାରିଲା ନାହିଁ। ଏହା କ୍ଷତିଗ୍ରସ୍ତ ହୋଇଥାଇପାରେ।';

  @override
  String get settingsEncryptionTitle => 'ଏନକ୍ରିପସନ୍';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'ଆପଣଙ୍କ ସେସନଗୁଡ଼ିକ ଏହି ଡିଭାଇସରେ ଏନକ୍ରିପ୍ଟେଡ୍ ଅଛି';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'ପାସୱାର୍ଡ ସହିତ ଆପଣଙ୍କ ସେସନଗୁଡ଼ିକୁ ସୁରକ୍ଷିତ କରନ୍ତୁ';

  @override
  String get enableEncryptionScreenTitle => 'ଏନକ୍ରିପସନ୍ ସକ୍ଷମ କରନ୍ତୁ';

  @override
  String get settingsEncryptionDisableConfirmTitle => 'ଏନକ୍ରିପସନ୍ ଅକ୍ଷମ କରିବେ?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'ଆପଣଙ୍କ ସେସନଗୁଡ଼ିକ ଏହି ଡିଭାଇସରେ ପୁନର୍ବାର ସାଧାରଣ ଟେକ୍ସଟ୍ ଭାବରେ ସଂରକ୍ଷିତ ହେବ।';

  @override
  String get settingsEncryptionDisableConfirmButton => 'ଅକ୍ଷମ କରନ୍ତୁ';

  @override
  String get settingsEncryptionDisableError =>
      'ଏନକ୍ରିପସନ୍ ଅକ୍ଷମ କରାଯାଇପାରିଲା ନାହିଁ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get settingsChangePasswordTitle => 'ପାସୱାର୍ଡ ପରିବର୍ତ୍ତନ କରନ୍ତୁ';

  @override
  String get settingsChangePasswordSubtitle =>
      'ଆପଣଙ୍କ ସେସନକୁ ସୁରକ୍ଷା ଦେଉଥିବା ପାସୱାର୍ଡ ଅପଡେଟ୍ କରନ୍ତୁ';

  @override
  String get changePasswordScreenTitle => 'ପାସୱାର୍ଡ ପରିବର୍ତ୍ତନ କରନ୍ତୁ';

  @override
  String get changePasswordCurrentLabel => 'ବର୍ତ୍ତମାନ ପାସୱାର୍ଡ';

  @override
  String get changePasswordNewLabel => 'ନୂତନ ପାସୱାର୍ଡ';

  @override
  String get changePasswordConfirmLabel => 'ନୂତନ ପାସୱାର୍ଡ ନିଶ୍ଚିତ କରନ୍ତୁ';

  @override
  String get changePasswordSubmitButton => 'ପାସୱାର୍ଡ ପରିବର୍ତ୍ତନ କରନ୍ତୁ';

  @override
  String get changePasswordErrorEmpty =>
      'ଆପଣଙ୍କ ବର୍ତ୍ତମାନ ଏବଂ ନୂତନ ପାସୱାର୍ଡ ପ୍ରବେଶ କରନ୍ତୁ';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'ନୂତନ ପାସୱାର୍ଡ ଅତି କମରେ $minLength ଅକ୍ଷରର ହେବା ଆବଶ୍ୟକ';
  }

  @override
  String get changePasswordErrorMismatch => 'ନୂତନ ପାସୱାର୍ଡଗୁଡ଼ିକ ମେଳ ଖାଉନାହିଁ';

  @override
  String get changePasswordErrorWrongCurrent => 'ବର୍ତ୍ତମାନ ପାସୱାର୍ଡ ଭୁଲ ଅଛି';

  @override
  String get changePasswordErrorGeneric =>
      'ପାସୱାର୍ଡ ପରିବର୍ତ୍ତନ କରାଯାଇପାରିଲା ନାହିଁ। ଦୟାକରି ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।';

  @override
  String get changePasswordSuccess => 'ପାସୱାର୍ଡ ସଫଳତାର ସହିତ ପରିବର୍ତ୍ତିତ ହେଲା';
}
