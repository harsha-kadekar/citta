// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get actionCancel => 'റദ്ദാക്കുക';

  @override
  String get actionSave => 'സംരക്ഷിക്കുക';

  @override
  String get actionSkip => 'ഒഴിവാക്കുക';

  @override
  String get actionContinue => 'തുടരുക';

  @override
  String get actionDelete => 'ഇല്ലാതാക്കുക';

  @override
  String get actionAdd => 'ചേർക്കുക';

  @override
  String get actionBegin => 'ആരംഭിക്കുക';

  @override
  String get navDhyana => 'ധ്യാനം';

  @override
  String get navHistory => 'ചരിത്രം';

  @override
  String get navStats => 'സ്ഥിതിവിവരം';

  @override
  String get navSettings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get splashGreeting => 'നമസ്കാരം';

  @override
  String splashGreetingWithName(String name) {
    return 'നമസ്കാരം, $name';
  }

  @override
  String get splashTapToBegin => 'ആരംഭിക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get welcomeTitle => 'ചിത്തത്തിലേക്ക് സ്വാഗതം';

  @override
  String get welcomeNameHint => 'നിങ്ങളുടെ പേര് നൽകുക';

  @override
  String get firstTimeSetupSubtitle =>
      'തുടങ്ങുന്നതിന് മുമ്പ് കുറച്ച് കാര്യങ്ങൾ സജ്ജമാക്കാം.';

  @override
  String get firstTimeSetupThemeSectionTitle => 'നിങ്ങളുടെ തീം തിരഞ്ഞെടുക്കുക';

  @override
  String get firstTimeSetupEncryptionAlreadyEnabledNotice =>
      'നിങ്ങളുടെ ചിന്തനങ്ങൾക്കായി എൻക്രിപ്ഷൻ ഇതിനകം സജീവമാക്കിയിട്ടുണ്ട്.';

  @override
  String get firstTimeSetupContinueButton => 'ആരംഭിക്കുക';

  @override
  String get homeBegin => 'ആരംഭം';

  @override
  String get homeCountdown => 'കൗണ്ട്ഡൗൺ';

  @override
  String get homeStopwatch => 'സ്റ്റോപ്‌വാച്ച്';

  @override
  String get homeMin => 'മി';

  @override
  String get historyTitle => 'ചരിത്രം';

  @override
  String historySelected(int count) {
    return '$count തിരഞ്ഞെടുത്തു';
  }

  @override
  String get historyDeleteTitle => 'സെഷനുകൾ ഇല്ലാതാക്കുക';

  @override
  String historyDeleteConfirm(int count) {
    return '$count സെഷനുകൾ ഇല്ലാതാക്കണോ? ഇത് പഴയപടിയാക്കാൻ കഴിയില്ല.';
  }

  @override
  String get historyFilterAll => 'എല്ലാം';

  @override
  String get historyEmpty => 'ഇതുവരെ സെഷനുകൾ ഇല്ല';

  @override
  String get historyEmptyHint =>
      'നിങ്ങളുടെ ആദ്യ ധ്യാന സെഷൻ പൂർത്തിയാക്കുക\nഇവിടെ കാണാൻ';

  @override
  String get statsTitle => 'സ്ഥിതിവിവരം';

  @override
  String get statsToggleCalendar => 'കലണ്ടർ കാഴ്ച മാറ്റുക';

  @override
  String get statsCurrentStreak => 'നിലവിലെ സ്ട്രീക്ക്';

  @override
  String get statsLongestStreak => 'ഏറ്റവും ദൈർഘ്യമേറിയ സ്ട്രീക്ക്';

  @override
  String get statsTotalSessions => 'ആകെ സെഷനുകൾ';

  @override
  String get statsAverage => 'ശരാശരി';

  @override
  String statsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ദിവസങ്ങൾ',
      one: 'ദിവസം',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'ക്രമീകരണങ്ങൾ';

  @override
  String get settingsProfile => 'പ്രൊഫൈൽ';

  @override
  String get settingsName => 'പേര്';

  @override
  String get settingsNameNotSet => 'സജ്ജീകരിച്ചിട്ടില്ല';

  @override
  String get settingsEditName => 'പേര് തിരുത്തുക';

  @override
  String get settingsAppearance => 'രൂപം';

  @override
  String get settingsTheme => 'തീം';

  @override
  String get settingsThemeDark => 'ഇരുണ്ട';

  @override
  String get settingsThemeLight => 'പ്രകാശം';

  @override
  String get settingsThemeSystem => 'സിസ്റ്റം';

  @override
  String get settingsLanguage => 'ഭാഷ';

  @override
  String get settingsColorPalette => 'കളർ പാലറ്റ്';

  @override
  String get paletteSage => 'സേജ് പച്ച';

  @override
  String get paletteOcean => 'സമുദ്രം';

  @override
  String get paletteLavender => 'ലാവെൻഡർ';

  @override
  String get paletteClay => 'കളിമണ്ണ്';

  @override
  String get paletteSlate => 'സ്ലേറ്റ്';

  @override
  String get paletteAmber => 'ആംബർ';

  @override
  String get paletteForest => 'കാട്';

  @override
  String get paletteHoysala => 'ഹൊയ്സള';

  @override
  String get paletteRangoli => 'രംഗോലി';

  @override
  String get paletteIlkal => 'ഇൽക്കൽ';

  @override
  String get settingsLanguageSystem => 'സിസ്റ്റം ഡിഫോൾട്ട്';

  @override
  String get settingsTimer => 'ടൈമർ';

  @override
  String get settingsDefaultMode => 'ഡിഫോൾട്ട് മോഡ്';

  @override
  String get settingsDefaultDuration => 'ഡിഫോൾട്ട് ദൈർഘ്യം';

  @override
  String settingsDurationMinutes(int count) {
    return '$count മിനിറ്റ്';
  }

  @override
  String get settingsCountdown => 'കൗണ്ട്ഡൗൺ';

  @override
  String get settingsCountdownDesc => 'ദൈർഘ്യം സജ്ജീകരിക്കുക, ടൈമർ കുറഞ്ഞുവരും';

  @override
  String get settingsStopwatch => 'സ്റ്റോപ്‌വാച്ച്';

  @override
  String get settingsStopwatchDesc => 'തുറന്ന-അവസാനം, ഒരു കൈകൊണ്ട് നിർത്തുക';

  @override
  String get settingsBellSounds => 'മണി ശബ്ദങ്ങൾ';

  @override
  String get settingsStartBell => 'ആരംഭ മണി';

  @override
  String get settingsEndBell => 'അവസാന മണി';

  @override
  String get settingsIntervalBell => 'ഇടവേള മണി';

  @override
  String get settingsBellNone => 'ഒന്നുമില്ല';

  @override
  String get settingsBellCustomFile => 'സ്വന്തം ഫയൽ';

  @override
  String get settingsAudioFileMissing => 'ഫയൽ കാണുന്നില്ല';

  @override
  String get bellSoundBellMeditation => 'ധ്യാന മണി';

  @override
  String get bellSoundBrightTibetanBell => 'തിളക്കമുള്ള ടിബറ്റൻ മണി';

  @override
  String get bellSoundFlatTibetanSingingBowl => 'പരന്ന ടിബറ്റൻ പാടുന്ന പാത്രം';

  @override
  String get bellSoundIndianTempleBell => 'ഇന്ത്യൻ ക്ഷേത്ര മണി';

  @override
  String get bellSoundSingingBell => 'പാടുന്ന മണി';

  @override
  String get bellSoundTempleBells => 'ക്ഷേത്ര മണികൾ';

  @override
  String get bellSoundWindChime => 'കാറ്റാടി മണി';

  @override
  String get bellSoundShivaBells => 'ശിവ മണികൾ';

  @override
  String get bellSoundHinduTempleBells => 'ഹിന്ദു ക്ഷേത്ര മണികൾ';

  @override
  String get bellSoundGhanta => 'ഘണ്ട (പൂജാ മണി)';

  @override
  String get bellSoundBrassBell => 'പിച്ചള മണി';

  @override
  String get settingsPickFromDevice => 'ഉപകരണത്തിൽ നിന്ന് തിരഞ്ഞെടുക്കുക...';

  @override
  String get settingsEnableInterval => 'ഇടവേള മണി പ്രവർത്തനക്ഷമമാക്കുക';

  @override
  String settingsIntervalEvery(int count) {
    return 'ഓരോ $count മി';
  }

  @override
  String get settingsOff => 'ഓഫ്';

  @override
  String get settingsIntervalDuration => 'ഇടവേള ദൈർഘ്യം';

  @override
  String get settingsIntervalSound => 'ഇടവേള ശബ്ദം';

  @override
  String get settingsBgMusic => 'പശ്ചാത്തല സംഗീതം';

  @override
  String get settingsMusicFile => 'സംഗീത ഫയൽ';

  @override
  String get settingsMusicSelected => 'തിരഞ്ഞെടുത്തു';

  @override
  String get settingsMusicNone => 'ഒന്നുമില്ല';

  @override
  String get settingsRemoveMusic => 'പശ്ചാത്തല സംഗീതം നീക്കം ചെയ്യുക';

  @override
  String get settingsTags => 'ടാഗുകൾ';

  @override
  String get settingsAddTag => '+ ചേർക്കുക';

  @override
  String get settingsAddTagTitle => 'ടാഗ് ചേർക്കുക';

  @override
  String get settingsAddTagHint => 'ഉദാ., ശ്രദ്ധ';

  @override
  String get settingsQuotes => 'ഉദ്ധരണികൾ';

  @override
  String get settingsAddCustomQuote => 'ഇഷ്ടാനുസൃത ഉദ്ധരണി ചേർക്കുക';

  @override
  String settingsUserQuotes(int count) {
    return '$count ഉപയോക്തൃ ഉദ്ധരണികൾ';
  }

  @override
  String get settingsData => 'ഡേറ്റ';

  @override
  String get settingsExport => 'ഡേറ്റ കയറ്റുമതി';

  @override
  String get settingsExportDesc =>
      'നിങ്ങളുടെ സെഷനുകൾ JSON ആയി സംരക്ഷിക്കുക അല്ലെങ്കിൽ പങ്കിടുക';

  @override
  String get settingsImport => 'ഡേറ്റ ഇറക്കുമതി';

  @override
  String get settingsImportDesc => 'ചിത്ത JSON ഫയലിൽ നിന്ന് ലോഡ് ചെയ്യുക';

  @override
  String get settingsImportReplaceMsg =>
      'എല്ലാ നിലവിലുള്ള ഡേറ്റയും മാറ്റുക, അല്ലെങ്കിൽ നിലവിലെ ഡേറ്റയുമായി ലയിപ്പിക്കുക?';

  @override
  String get settingsMerge => 'ലയിപ്പിക്കുക';

  @override
  String get settingsReplaceAll => 'എല്ലാം മാറ്റുക';

  @override
  String get settingsImportSuccess => 'ഡേറ്റ വിജയകരമായി ഇറക്കുമതി ചെയ്തു';

  @override
  String get settingsImportError => 'അസാധുവായ ഇറക്കുമതി ഫയൽ';

  @override
  String settingsExportFailed(String error) {
    return 'കയറ്റുമതി പരാജയപ്പെട്ടു: $error';
  }

  @override
  String get settingsExportChooseTitle => 'ഡേറ്റ കയറ്റുമതി ചെയ്യുക';

  @override
  String get settingsExportChooseMsg =>
      'സാധാരണ JSON ആയി കയറ്റുമതി ചെയ്യണോ, അതോ എൻക്രിപ്റ്റ് ചെയ്തതോ?';

  @override
  String get settingsExportChoosePlain => 'സാധാരണ JSON';

  @override
  String get settingsExportChooseEncrypted => 'എൻക്രിപ്റ്റ് ചെയ്തത്';

  @override
  String get settingsExportDestMsg =>
      'എക്‌സ്‌പോർട്ട് ഈ ഉപകരണത്തിലെ ഒരു ഫയലിൽ സംരക്ഷിക്കണോ, അതോ മറ്റൊരു ആപ്പുമായി പങ്കിടണോ?';

  @override
  String get settingsExportSaveToFile => 'ഫയലിലേക്ക് സംരക്ഷിക്കുക';

  @override
  String get settingsExportShare => 'പങ്കിടുക';

  @override
  String get settingsExportSaved => 'എക്‌സ്‌പോർട്ട് സംരക്ഷിച്ചു';

  @override
  String get settingsImportEncryptedTitle => 'എൻക്രിപ്റ്റ് ചെയ്ത കയറ്റുമതി';

  @override
  String get settingsImportEncryptedSubtitle =>
      'ഈ കയറ്റുമതി എൻക്രിപ്റ്റ് ചെയ്യാൻ ഉപയോഗിച്ച പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ നൽകുക.';

  @override
  String get settingsImportEncryptedInputLabel =>
      'പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ';

  @override
  String get settingsImportEncryptedSubmitButton => 'അൺലോക്ക് ചെയ്യുക';

  @override
  String get settingsImportEncryptedErrorEmpty =>
      'പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ നൽകുക';

  @override
  String get settingsImportEncryptedErrorWrong =>
      'തെറ്റായ പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get notesTitle => 'സെഷൻ കുറിപ്പുകൾ';

  @override
  String get notesPrompt => 'നിങ്ങളുടെ അഭ്യാസം എങ്ങനെയായിരുന്നു?';

  @override
  String get notesHint => 'നിങ്ങളുടെ അനുഭവത്തെ കുറിച്ച് എഴുതുക...';

  @override
  String notesWordCount(int count) {
    return '$count / 500 വാക്കുകൾ';
  }

  @override
  String get notesTags => 'ടാഗുകൾ';

  @override
  String get notesDiscardMessage =>
      'നിങ്ങളുടെ കുറിപ്പും ടാഗുകളും ഉപേക്ഷിക്കണോ? സെഷൻ തന്നെ സംരക്ഷിച്ചിരിക്കും.';

  @override
  String get notesDiscardConfirm => 'ഉപേക്ഷിക്കുക';

  @override
  String get notesKeepEditing => 'എഡിറ്റ് ചെയ്യുന്നത് തുടരുക';

  @override
  String get sessionComplete => 'സെഷൻ പൂർത്തിയായി';

  @override
  String get sessionTitle => 'സെഷൻ';

  @override
  String sessionDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get sessionCountdown => 'കൗണ്ട്ഡൗൺ';

  @override
  String get sessionStopwatch => 'സ്റ്റോപ്‌വാച്ച്';

  @override
  String get sessionCompleted => 'പൂർത്തിയായി';

  @override
  String get sessionNotes => 'കുറിപ്പുകൾ';

  @override
  String get sessionNoNotes => 'ഈ സെഷനിൽ കുറിപ്പുകൾ ഇല്ല';

  @override
  String get addQuoteTitle => 'ഉദ്ധരണി ചേർക്കുക';

  @override
  String get addQuoteOriginalText => 'യഥാർത്ഥ ഉള്ളടക്കം *';

  @override
  String get addQuoteOriginalHint => 'യഥാർത്ഥ ലിപിയിൽ ഉദ്ധരണി നൽകുക...';

  @override
  String get addQuoteLanguage => 'ഭാഷ';

  @override
  String get addQuoteTranslation => 'ഇംഗ്ലീഷ് വിവർത്തനം *';

  @override
  String get addQuoteTranslationHint => 'ഇംഗ്ലീഷ് വിവർത്തനം നൽകുക...';

  @override
  String get addQuoteSource => 'ഉറവിടം';

  @override
  String get addQuoteSourceHint => 'ഉദാ., ഭഗവദ്ഗീത';

  @override
  String get addQuoteReference => 'റഫറൻസ്';

  @override
  String get addQuoteReferenceHint => 'ഉദാ., അദ്ധ്യായം 2, ശ്ലോകം 47';

  @override
  String get addQuoteSave => 'ഉദ്ധരണി സംരക്ഷിക്കുക';

  @override
  String get addQuoteAdded => 'ഉദ്ധരണി ചേർത്തു';

  @override
  String get langEnglish => 'ഇംഗ്ലീഷ്';

  @override
  String get langHindi => 'ഹിന്ദി';

  @override
  String get langKannada => 'കന്നഡ';

  @override
  String get langSanskrit => 'സംസ്കൃതം';

  @override
  String get langTelugu => 'തെലുഗു';

  @override
  String get langTamil => 'തമിഴ്';

  @override
  String get langMalayalam => 'മലയാളം';

  @override
  String get langFrench => 'ഫ്രഞ്ച്';

  @override
  String get langGerman => 'ജർമ്മൻ';

  @override
  String get langJapanese => 'ജാപ്പനീസ്';

  @override
  String get langHebrew => 'ഹീബ്രു';

  @override
  String get langChinese => 'ചൈനീസ്';

  @override
  String get langMarathi => 'മറാത്തി';

  @override
  String get langGujarati => 'ഗുജറാത്തി';

  @override
  String get langOdia => 'ഒഡിയ';

  @override
  String get langBengali => 'ബംഗാളി';

  @override
  String get langTulu => 'തുളു';

  @override
  String get langKonkani => 'കൊങ്കണി';

  @override
  String get langUrdu => 'ഉർദ്ദു';

  @override
  String get langItalian => 'ഇറ്റാലിയൻ';

  @override
  String get langSpanish => 'സ്പാനിഷ്';

  @override
  String get langArabic => 'അറബിക്';

  @override
  String get langRussian => 'റഷ്യൻ';

  @override
  String get langPortuguese => 'പോർട്ടുഗീസ്';

  @override
  String get langMaithili => 'മൈഥിലി';

  @override
  String get langAssamese => 'അസമീസ്';

  @override
  String get langPunjabi => 'പഞ്ചാബി';

  @override
  String get langOther => 'മറ്റുള്ളവ';

  @override
  String get preSessionSetup => 'സെഷൻ സജ്ജീകരണം';

  @override
  String get timerPaused => 'നിർത്തിവച്ചു';

  @override
  String get encryptionToggleTitle => 'എന്റെ ചിന്തനങ്ങൾ എൻക്രിപ്റ്റ് ചെയ്യുക';

  @override
  String get encryptionToggleSubtitle =>
      'ഈ ഉപകരണത്തിൽ നിങ്ങളുടെ സെഷനുകൾ പാസ്‌വേഡ് ഉപയോഗിച്ച് സംരക്ഷിക്കുക';

  @override
  String get encryptionPasswordLabel => 'പാസ്‌വേഡ്';

  @override
  String get encryptionConfirmPasswordLabel => 'പാസ്‌വേഡ് സ്ഥിരീകരിക്കുക';

  @override
  String get encryptionEnableButton => 'എൻക്രിപ്ഷൻ സജീവമാക്കുക';

  @override
  String get encryptionErrorEmpty => 'ഒരു പാസ്‌വേഡ് നൽകുക';

  @override
  String encryptionErrorTooShort(int minLength) {
    return 'പാസ്‌വേഡ് കുറഞ്ഞത് $minLength അക്ഷരങ്ങൾ ഉണ്ടായിരിക്കണം';
  }

  @override
  String get encryptionErrorMismatch => 'പാസ്‌വേഡുകൾ പൊരുത്തപ്പെടുന്നില്ല';

  @override
  String get encryptionErrorGeneric =>
      'എൻക്രിപ്ഷൻ സജീവമാക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get recoveryKeyScreenTitle => 'നിങ്ങളുടെ റിക്കവറി കീ സേവ് ചെയ്യുക';

  @override
  String get recoveryKeyWarning =>
      'നിങ്ങൾ പാസ്‌വേഡ് മറന്നാൽ നിങ്ങളുടെ ഡേറ്റ വീണ്ടെടുക്കാനുള്ള ഏക മാർഗ്ഗം ഇതാണ്. രണ്ടും നഷ്ടപ്പെട്ടാൽ, നിങ്ങളുടെ ഡേറ്റ ശാശ്വതമായി വീണ്ടെടുക്കാൻ കഴിയാതെ വരും.';

  @override
  String get recoveryKeyCopyButton => 'പകർത്തുക';

  @override
  String get recoveryKeyShareButton => 'പങ്കിടുക';

  @override
  String get recoveryKeyAckLabel =>
      'ഞാൻ എന്റെ റിക്കവറി കീ സുരക്ഷിതമായ സ്ഥലത്ത് സേവ് ചെയ്തിട്ടുണ്ട്';

  @override
  String get recoveryKeyContinueButton => 'തുടരുക';

  @override
  String get recoveryKeyErrorGeneric =>
      'റിക്കവറി കീ സൃഷ്ടിക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get unlockTitle => 'Citta അൺലോക്ക് ചെയ്യുക';

  @override
  String get unlockSubtitle =>
      'നിങ്ങളുടെ ചിന്തനങ്ങൾ ആക്‌സസ് ചെയ്യാൻ പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ നൽകുക.';

  @override
  String get unlockInputLabel => 'പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ';

  @override
  String get unlockSubmitButton => 'അൺലോക്ക് ചെയ്യുക';

  @override
  String get unlockErrorEmpty =>
      'നിങ്ങളുടെ പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ നൽകുക';

  @override
  String get unlockErrorGeneric =>
      'തെറ്റായ പാസ്‌വേഡ് അല്ലെങ്കിൽ റിക്കവറി കീ. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get unlockErrorCorrupted =>
      'നിങ്ങളുടെ എൻക്രിപ്റ്റ് ചെയ്ത ഡേറ്റ വായിക്കാൻ കഴിഞ്ഞില്ല. അത് കേടായിരിക്കാം.';

  @override
  String get settingsEncryptionTitle => 'എൻക്രിപ്ഷൻ';

  @override
  String get settingsEncryptionSubtitleEnabled =>
      'നിങ്ങളുടെ സെഷനുകൾ ഈ ഉപകരണത്തിൽ എൻക്രിപ്റ്റ് ചെയ്തിരിക്കുന്നു';

  @override
  String get settingsEncryptionSubtitleDisabled =>
      'പാസ്‌വേഡ് ഉപയോഗിച്ച് നിങ്ങളുടെ സെഷനുകൾ സംരക്ഷിക്കുക';

  @override
  String get enableEncryptionScreenTitle => 'എൻക്രിപ്ഷൻ സജീവമാക്കുക';

  @override
  String get settingsEncryptionDisableConfirmTitle =>
      'എൻക്രിപ്ഷൻ പ്രവർത്തനരഹിതമാക്കണോ?';

  @override
  String get settingsEncryptionDisableConfirmMessage =>
      'നിങ്ങളുടെ സെഷനുകൾ ഈ ഉപകരണത്തിൽ വീണ്ടും പ്ലെയിൻ ടെക്സ്റ്റായി സൂക്ഷിക്കപ്പെടും.';

  @override
  String get settingsEncryptionDisableConfirmButton => 'പ്രവർത്തനരഹിതമാക്കുക';

  @override
  String get settingsEncryptionDisableError =>
      'എൻക്രിപ്ഷൻ പ്രവർത്തനരഹിതമാക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get settingsChangePasswordTitle => 'പാസ്‌വേഡ് മാറ്റുക';

  @override
  String get settingsChangePasswordSubtitle =>
      'നിങ്ങളുടെ സെഷനുകളെ സംരക്ഷിക്കുന്ന പാസ്‌വേഡ് അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get changePasswordScreenTitle => 'പാസ്‌വേഡ് മാറ്റുക';

  @override
  String get changePasswordCurrentLabel => 'നിലവിലെ പാസ്‌വേഡ്';

  @override
  String get changePasswordNewLabel => 'പുതിയ പാസ്‌വേഡ്';

  @override
  String get changePasswordConfirmLabel => 'പുതിയ പാസ്‌വേഡ് സ്ഥിരീകരിക്കുക';

  @override
  String get changePasswordSubmitButton => 'പാസ്‌വേഡ് മാറ്റുക';

  @override
  String get changePasswordErrorEmpty =>
      'നിങ്ങളുടെ നിലവിലെയും പുതിയതുമായ പാസ്‌വേഡ് നൽകുക';

  @override
  String changePasswordErrorTooShort(int minLength) {
    return 'പുതിയ പാസ്‌വേഡ് കുറഞ്ഞത് $minLength അക്ഷരങ്ങൾ ഉണ്ടായിരിക്കണം';
  }

  @override
  String get changePasswordErrorMismatch =>
      'പുതിയ പാസ്‌വേഡുകൾ പൊരുത്തപ്പെടുന്നില്ല';

  @override
  String get changePasswordErrorWrongCurrent => 'നിലവിലെ പാസ്‌വേഡ് തെറ്റാണ്';

  @override
  String get changePasswordErrorGeneric =>
      'പാസ്‌വേഡ് മാറ്റാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get changePasswordSuccess => 'പാസ്‌വേഡ് വിജയകരമായി മാറ്റി';
}
