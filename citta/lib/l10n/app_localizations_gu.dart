// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get actionCancel => 'રદ કરો';

  @override
  String get actionSave => 'સાચવો';

  @override
  String get actionSkip => 'છોડો';

  @override
  String get actionContinue => 'ચાલુ રાખો';

  @override
  String get actionDelete => 'કાઢો';

  @override
  String get actionAdd => 'ઉમેરો';

  @override
  String get actionBegin => 'શરૂ કરો';

  @override
  String get navDhyana => 'ધ્યાન';

  @override
  String get navHistory => 'ઇતિહાસ';

  @override
  String get navStats => 'આંકડા';

  @override
  String get navSettings => 'સેટિંગ્સ';

  @override
  String get splashGreeting => 'નમસ્કાર';

  @override
  String splashGreetingWithName(String name) {
    return 'નમસ્કાર, $name';
  }

  @override
  String get splashTapToBegin => 'શરૂ કરવા ટૅપ કરો';

  @override
  String get welcomeTitle => 'Citta માં આપનું સ્વાગત છે';

  @override
  String get welcomeNameHint => 'તમારું નામ દાખલ કરો';

  @override
  String get firstTimeSetupSubtitle =>
      'શરૂ કરતા પહેલા ચાલો થોડી બાબતો સેટ કરીએ.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'તમારી થીમ પસંદ કરો';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'તમારા રિફ્લેક્શન માટે એન્ક્રિપ્શન પહેલેથી જ સક્ષમ છે.';

  @override
  String get firstTimeSetupContinueButton => 'શરૂ કરો';

  @override
  String get homeBegin => 'શરૂ કરો';

  @override
  String get homeCountdown => 'કાઉન્ટડાઉન';

  @override
  String get homeStopwatch => 'સ્ટૉપવૉચ';

  @override
  String get homeMin => 'મિ';

  @override
  String get historyTitle => 'ઇતિહાસ';

  @override
  String historySelected(int count) {
    return '$count પસંદ કર્યા';
  }

  @override
  String get historyDeleteTitle => 'સત્રો કાઢો';

  @override
  String historyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count સત્રો કાઢી નાખવા છે? આ પૂર્વવત્ કરી શકાશે નહીં.',
      one: '$count સત્ર કાઢી નાખવું છે? આ પૂર્વવત્ કરી શકાશે નહીં.',
      zero: '$count સત્રો કાઢી નાખવા છે? આ પૂર્વવત્ કરી શકાશે નહીં.',
    );
    return '$_temp0';
  }

  @override
  String get historyFilterAll => 'બધા';

  @override
  String get historyEmpty => 'હજી કોઈ સત્ર નથી';

  @override
  String get historyEmptyHint =>
      'પ્રથમ ધ્યાન સત્ર પૂર્ણ કરો\nતેને અહીં જોવા માટે';

  @override
  String get statsTitle => 'આંકડા';

  @override
  String get statsToggleCalendar => 'કૅલેન્ડર ટૉગલ';

  @override
  String get statsCurrentStreak => 'વર્તમાન ક્રમ';

  @override
  String get statsLongestStreak => 'સૌથી લાંબો ક્રમ';

  @override
  String get statsTotalSessions => 'કુલ સત્રો';

  @override
  String get statsAverage => 'સરેરાશ';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'દિવસ',
      one: 'દિવસ',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'સેટિંગ્સ';

  @override
  String get settingsProfile => 'પ્રોફાઇલ';

  @override
  String get settingsName => 'નામ';

  @override
  String get settingsNameNotSet => 'સેટ નથી';

  @override
  String get settingsEditName => 'નામ સંપાદિત કરો';

  @override
  String get settingsAppearance => 'દેખાવ';

  @override
  String get settingsTheme => 'થીમ';

  @override
  String get settingsThemeDark => 'ઘેરી';

  @override
  String get settingsThemeLight => 'હળવી';

  @override
  String get settingsThemeSystem => 'સિસ્ટમ';

  @override
  String get settingsLanguage => 'ભાષા';

  @override
  String get settingsColorPalette => 'કલર પેલેટ';

  @override
  String get paletteSage => 'સેજ લીલો';

  @override
  String get paletteOcean => 'મહાસાગર';

  @override
  String get paletteLavender => 'લવંડર';

  @override
  String get paletteClay => 'ચીકણી માટી';

  @override
  String get paletteSlate => 'સ્લેટ';

  @override
  String get paletteAmber => 'એમ્બર';

  @override
  String get paletteForest => 'વન';

  @override
  String get paletteHoysala => 'હોયસલ';

  @override
  String get paletteRangoli => 'રંગોળી';

  @override
  String get paletteIlkal => 'ઇલકલ';

  @override
  String get settingsLanguageSystem => 'સિસ્ટમ ડિફૉલ્ટ';

  @override
  String get settingsTimer => 'ટાઇમર';

  @override
  String get settingsDefaultMode => 'ડિફૉલ્ટ મોડ';

  @override
  String get settingsDefaultDuration => 'ડિફૉલ્ટ સમયગાળો';

  @override
  String settingsDurationMinutes(int count) {
    return '$count મિનિટ';
  }

  @override
  String get settingsCountdown => 'કાઉન્ટડાઉન';

  @override
  String get settingsCountdownDesc =>
      'સમયગાળો નક્કી કરો, ટાઇમર ઊલટી ગણતરી કરશે';

  @override
  String get settingsStopwatch => 'સ્ટૉપવૉચ';

  @override
  String get settingsStopwatchDesc => 'સમય મર્યાદા વિના, જાતે બંધ કરો';

  @override
  String get settingsBellSounds => 'ઘંટ અવાજ';

  @override
  String get settingsStartBell => 'શરૂઆતની ઘંટડી';

  @override
  String get settingsEndBell => 'અંતની ઘંટડી';

  @override
  String get settingsIntervalBell => 'અંતરાલ ઘંટડી';

  @override
  String get settingsBellNone => 'કોઈ નહીં';

  @override
  String get settingsBellCustomFile => 'પોતાની ફાઇલ';

  @override
  String get settingsAudioFileMissing => 'ફાઇલ મળતી નથી';

  @override
  String get bellSoundBellMeditation => 'ધ્યાન ઘંટડી';

  @override
  String get bellSoundBrightTibetanBell => 'તેજસ્વી તિબેટીયન ઘંટડી';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'ચપટું તિબેટીયન ગાયન પાત્ર';

  @override
  String get bellSoundIndianTempleBell => 'ભારતીય મંદિરની ઘંટડી';

  @override
  String get bellSoundSingingBell => 'ગાયન ઘંટડી';

  @override
  String get bellSoundTempleBells => 'મંદિરની ઘંટડીઓ';

  @override
  String get bellSoundWindChime => 'પવન ઘંટડી';

  @override
  String get bellSoundShivaBells => 'શિવ ઘંટડીઓ';

  @override
  String get bellSoundHinduTempleBells => 'હિંદુ મંદિરની ઘંટડીઓ';

  @override
  String get bellSoundGhanta => 'ઘંટ (પૂજાની ઘંટડી)';

  @override
  String get bellSoundBrassBell => 'પિત્તળની ઘંટડી';

  @override
  String get settingsPickFromDevice => 'ડિવાઇસમાંથી પસંદ કરો...';

  @override
  String get settingsEnableInterval => 'અંતરાલ ઘંટડી ચાલુ કરો';

  @override
  String settingsIntervalEvery(int count) {
    return 'દર $count મિનિટે';
  }

  @override
  String get settingsOff => 'બંધ';

  @override
  String get settingsIntervalDuration => 'અંતરાલ સમયગાળો';

  @override
  String get settingsIntervalSound => 'અંતરાલ અવાજ';

  @override
  String get settingsBgMusic => 'પૃષ્ઠભૂમિ સંગીત';

  @override
  String get settingsMusicFile => 'સંગીત ફાઇલ';

  @override
  String get settingsMusicSelected => 'પસંદ કરેલ';

  @override
  String get settingsMusicNone => 'કોઈ નહીં';

  @override
  String get settingsRemoveMusic => 'પૃષ્ઠભૂમિ સંગીત દૂર કરો';

  @override
  String get settingsTags => 'ટૅગ્સ';

  @override
  String get settingsAddTag => '+ ઉમેરો';

  @override
  String get settingsAddTagTitle => 'ટૅગ ઉમેરો';

  @override
  String get settingsAddTagHint => 'દા.ત., એકાગ્ર';

  @override
  String get settingsQuotes => 'અવતરણો';

  @override
  String get settingsAddCustomQuote => 'પોતાનું અવતરણ ઉમેરો';

  @override
  String settingsUserQuotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પોતાના અવતરણો',
      one: '$count પોતાનું અવતરણ',
      zero: '$count પોતાના અવતરણો',
    );
    return '$_temp0';
  }

  @override
  String get settingsData => 'ડેટા';

  @override
  String get settingsExport => 'ડેટા નિકાસ';

  @override
  String get settingsExportDesc =>
      'તમારા સત્રો અને સેટિંગ્સ JSON તરીકે સાચવો અથવા શેર કરો';

  @override
  String get settingsImport => 'ડેટા આયાત';

  @override
  String get settingsImportDesc => 'Citta JSON નિકાસ ફાઇલમાંથી લોડ કરો';

  @override
  String get settingsImportReplaceMsg =>
      'બધો હાલનો ડેટા બદલવો છે, કે વર્તમાન ડેટા સાથે જોડવો છે?';

  @override
  String get settingsMerge => 'ભેળવો';

  @override
  String get settingsReplaceAll => 'બધું બદલો';

  @override
  String get settingsImportSuccess => 'ડેટા સફળતાપૂર્વક આયાત થયો';

  @override
  String get settingsImportError => 'અમાન્ય ફાઇલ';

  @override
  String settingsExportFailed(String error) {
    return 'નિકાસ નિષ્ફળ: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ડેટા નિકાસ કરો';

  @override
  String get settingsExportChooseMsg =>
      'સામાન્ય JSON તરીકે નિકાસ કરવો, કે એન્ક્રિપ્ટેડ?';

  @override
  String get settingsExportChoosePlain => 'સામાન્ય JSON';

  @override
  String get settingsExportChooseEncrypted => 'એન્ક્રિપ્ટેડ';

  @override
  String get settingsExportDestMsg =>
      'એક્સપોર્ટને આ ઉપકરણ પરની ફાઇલમાં સાચવવું છે, કે બીજી ઍપ સાથે શેર કરવું છે?';

  @override
  String get settingsExportSaveToFile => 'ફાઇલમાં સાચવો';

  @override
  String get settingsExportShare => 'શેર કરો';

  @override
  String get settingsExportSaved => 'એક્સપોર્ટ સચવાયું';

  @override
  String get settingsImportEncryptedTitle => 'એન્ક્રિપ્ટેડ નિકાસ';

  @override
  String get settingsImportEncryptedSubtitle =>
      'આ નિકાસને એન્ક્રિપ્ટ કરવા વપરાયેલ પાસવર્ડ અથવા રિકવરી કી દાખલ કરો.';

  @override
  String get settingsImportEncryptedInputLabel => 'પાસવર્ડ અથવા રિકવરી કી';

  @override
  String get settingsImportEncryptedSubmitButton => 'અનલોક કરો';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'પાસવર્ડ અથવા રિકવરી કી દાખલ કરો';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'ખોટો પાસવર્ડ અથવા રિકવરી કી. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get notesTitle => 'સત્ર નોંધ';

  @override
  String get notesPrompt => 'તમારો અભ્યાસ કેવો હતો?';

  @override
  String get notesHint => 'તમારો અનુભવ લખો...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 શબ્દો';
  }

  @override
  String get notesTags => 'ટૅગ્સ';

  @override
  String get notesDiscardMessage =>
      'તમારી નોંધ અને ટૅગ્સ કાઢી નાખવા છે? સત્ર પોતે સાચવેલું જ રહેશે.';

  @override
  String get notesDiscardConfirm => 'કાઢી નાખો';

  @override
  String get notesKeepEditing => 'ફેરફાર ચાલુ રાખો';

  @override
  String get sessionComplete => 'સત્ર પૂર્ણ';

  @override
  String get sessionTitle => 'સત્ર';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'કાઉન્ટડાઉન';

  @override
  String get sessionStopwatch => 'સ્ટૉપવૉચ';

  @override
  String get sessionCompleted => 'પૂર્ણ';

  @override
  String get sessionNotes => 'નોંધ';

  @override
  String get sessionNoNotes => 'આ સત્ર માટે કોઈ નોંધ નથી';

  @override
  String get addQuoteTitle => 'અવતરણ ઉમેરો';

  @override
  String get addQuoteOriginalText => 'મૂળ લખાણ *';

  @override
  String get addQuoteOriginalHint => 'અવતરણ મૂળ લિપિમાં લખો...';

  @override
  String get addQuoteLanguage => 'ભાષા';

  @override
  String get addQuoteTranslation => 'અંગ્રેજી અનુવાદ *';

  @override
  String get addQuoteTranslationHint => 'અંગ્રેજી અનુવાદ લખો...';

  @override
  String get addQuoteSource => 'સ્રોત';

  @override
  String get addQuoteSourceHint => 'દા.ત., ભગવદ્ ગીતા';

  @override
  String get addQuoteReference => 'સંદર્ભ';

  @override
  String get addQuoteReferenceHint => 'દા.ત., અધ્યાય 2, શ્લોક 47';

  @override
  String get addQuoteSave => 'અવતરણ સાચવો';

  @override
  String get addQuoteAdded => 'અવતરણ ઉમેરાયું';

  @override
  String get langEnglish => 'અંગ્રેજી';

  @override
  String get langHindi => 'હિન્દી';

  @override
  String get langKannada => 'કન્નડ';

  @override
  String get langSanskrit => 'સંસ્કૃત';

  @override
  String get langTelugu => 'તેલુગુ';

  @override
  String get langTamil => 'તમિળ';

  @override
  String get langMalayalam => 'મળિયાળમ';

  @override
  String get langFrench => 'ફ્રેંચ';

  @override
  String get langGerman => 'જર્મન';

  @override
  String get langJapanese => 'જાપાની';

  @override
  String get langHebrew => 'હિબ્રુ';

  @override
  String get langChinese => 'ચીની';

  @override
  String get langMarathi => 'મરાઠી';

  @override
  String get langGujarati => 'ગુજરાતી';

  @override
  String get langOdia => 'ઓડિયા';

  @override
  String get langBengali => 'બંગાળી';

  @override
  String get langTulu => 'તુળુ';

  @override
  String get langKonkani => 'કોંકણી';

  @override
  String get langUrdu => 'ઉર્દૂ';

  @override
  String get langItalian => 'ઇટાલિયન';

  @override
  String get langSpanish => 'સ્પૅનિશ';

  @override
  String get langArabic => 'અરબી';

  @override
  String get langRussian => 'રશિયન';

  @override
  String get langPortuguese => 'પોર્ટુગીઝ';

  @override
  String get langMaithili => 'મૈથિળી';

  @override
  String get langAssamese => 'આસામી';

  @override
  String get langPunjabi => 'પંજાબી';

  @override
  String get langOther => 'અન્ય';

  @override
  String get preSessionSetup => 'સત્ર સેટઅપ';

  @override
  String get timerPaused => 'અટકી ગયો';

  @override
  String get encryptionToggleTitle => 'મારા રિફ્લેક્શન એન્ક્રિપ્ટ કરો';

  @override
  String get encryptionToggleSubtitle =>
      'આ ડિવાઇસ પર તમારા સેશન્સને પાસવર્ડથી સુરક્ષિત કરો';

  @override
  String get encryptionPasswordLabel => 'પાસવર્ડ';

  @override
  String get encryptionConfirmPasswordLabel => 'પાસવર્ડની પુષ્ટિ કરો';

  @override
  String get encryptionEnableButton => 'એન્ક્રિપ્શન સક્ષમ કરો';

  @override
  String get encryptionErrorEmpty => 'એક પાસવર્ડ દાખલ કરો';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'પાસવર્ડ ઓછામાં ઓછો $minLength અક્ષરોનો હોવો જોઈએ';
  }

  @override
  String get encryptionErrorMismatch => 'પાસવર્ડ મેળ ખાતા નથી';

  @override
  String get encryptionErrorGeneric =>
      'એન્ક્રિપ્શન સક્ષમ કરી શકાયું નહીં. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get recoveryKeyScreenTitle => 'તમારી રિકવરી કી સાચવો';

  @override
  String get recoveryKeyWarning =>
      'જો તમે તમારો પાસવર્ડ ભૂલી જાઓ તો તમારો ડેટા પાછો મેળવવાનો આ એકમાત્ર રસ્તો છે. જો તમે બંને ગુમાવો, તો તમારો ડેટા કાયમ માટે અપ્રાપ્ય બની જશે.';

  @override
  String get recoveryKeyCopyButton => 'કૉપિ કરો';

  @override
  String get recoveryKeyShareButton => 'શેર કરો';

  @override
  String get recoveryKeyAckLabel =>
      'મેં મારી રિકવરી કી સુરક્ષિત જગ્યાએ સાચવી લીધી છે';

  @override
  String get recoveryKeyContinueButton => 'ચાલુ રાખો';

  @override
  String get recoveryKeyErrorGeneric =>
      'રિકવરી કી બનાવી શકાઈ નહીં. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get unlockTitle => 'Citta અનલોક કરો';

  @override
  String get unlockSubtitle =>
      'તમારા રિફ્લેક્શન સુધી પહોંચવા માટે તમારો પાસવર્ડ અથવા રિકવરી કી દાખલ કરો.';

  @override
  String get unlockInputLabel => 'પાસવર્ડ અથવા રિકવરી કી';

  @override
  String get unlockSubmitButton => 'અનલોક કરો';

  @override
  String get unlockErrorEmpty => 'તમારો પાસવર્ડ અથવા રિકવરી કી દાખલ કરો';

  @override
  String get unlockErrorGeneric =>
      'ખોટો પાસવર્ડ અથવા રિકવરી કી. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get unlockErrorCorrupted =>
      'તમારો એન્ક્રિપ્ટેડ ડેટા વાંચી શકાયો નહીં. તે ખરાબ થયેલો હોઈ શકે છે.';

  @override
  String get settingsEncryptionTitle => 'એન્ક્રિપ્શન';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'તમારા સેશન્સ આ ડિવાઇસ પર એન્ક્રિપ્ટેડ છે';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'તમારા સેશન્સને પાસવર્ડથી સુરક્ષિત કરો';

  @override
  String get enableEncryptionScreenTitle => 'એન્ક્રિપ્શન સક્ષમ કરો';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'એન્ક્રિપ્શન નિષ્ક્રિય કરવું છે?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'તમારા સેશન્સ આ ડિવાઇસ પર ફરીથી પ્લેન ટેક્સ્ટ તરીકે સંગ્રહિત થશે.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'નિષ્ક્રિય કરો';

  @override
  String get settingsEncryptionDisableError =>
      'એન્ક્રિપ્શન નિષ્ક્રિય કરી શકાયું નહીં. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get settingsChangePasswordTitle => 'પાસવર્ડ બદલો';

  @override
  String get settingsChangePasswordSubtitle =>
      'તમારા સેશન્સનું રક્ષણ કરતો પાસવર્ડ અપડેટ કરો';

  @override
  String get changePasswordScreenTitle => 'પાસવર્ડ બદલો';

  @override
  String get changePasswordCurrentLabel => 'હાલનો પાસવર્ડ';

  @override
  String get changePasswordNewLabel => 'નવો પાસવર્ડ';

  @override
  String get changePasswordConfirmLabel => 'નવા પાસવર્ડની પુષ્ટિ કરો';

  @override
  String get changePasswordSubmitButton => 'પાસવર્ડ બદલો';

  @override
  String get changePasswordErrorEmpty => 'તમારો હાલનો અને નવો પાસવર્ડ દાખલ કરો';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'નવો પાસવર્ડ ઓછામાં ઓછો $minLength અક્ષરોનો હોવો જોઈએ';
  }

  @override
  String get changePasswordErrorMismatch => 'નવા પાસવર્ડ મેળ ખાતા નથી';

  @override
  String get changePasswordErrorWrongCurrent => 'હાલનો પાસવર્ડ ખોટો છે';

  @override
  String get changePasswordErrorGeneric =>
      'પાસવર્ડ બદલી શકાયો નહીં. કૃપા કરી ફરી પ્રયાસ કરો.';

  @override
  String get changePasswordSuccess => 'પાસવર્ડ સફળતાપૂર્વક બદલાયો';
}
