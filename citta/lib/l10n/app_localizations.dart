import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_as.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_kok.dart';
import 'app_localizations_mai.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_or.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_tcy.dart';
import 'app_localizations_te.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('as'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('gu'),
    Locale('he'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('kn'),
    Locale('kok'),
    Locale('mai'),
    Locale('ml'),
    Locale('mr'),
    Locale('or'),
    Locale('pa'),
    Locale('pt'),
    Locale('ru'),
    Locale('sa'),
    Locale('ta'),
    Locale('tcy'),
    Locale('te'),
    Locale('ur'),
    Locale('zh')
  ];

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get actionBegin;

  /// No description provided for @navDhyana.
  ///
  /// In en, this message translates to:
  /// **'Dhyana'**
  String get navDhyana;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @splashGreeting.
  ///
  /// In en, this message translates to:
  /// **'Namaskara'**
  String get splashGreeting;

  /// No description provided for @splashGreetingWithName.
  ///
  /// In en, this message translates to:
  /// **'Namaskara, {name}'**
  String splashGreetingWithName(String name);

  /// No description provided for @splashTapToBegin.
  ///
  /// In en, this message translates to:
  /// **'tap to begin'**
  String get splashTapToBegin;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Citta'**
  String get welcomeTitle;

  /// No description provided for @welcomeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get welcomeNameHint;

  /// No description provided for @firstTimeSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set a few things up before you begin.'**
  String get firstTimeSetupSubtitle;

  /// No description provided for @firstTimeSetupThemeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your theme'**
  String get firstTimeSetupThemeSectionTitle;

  /// No description provided for @firstTimeSetupEncryptionAlreadyEnabledNotice.
  ///
  /// In en, this message translates to:
  /// **'Encryption is already enabled for your reflections.'**
  String get firstTimeSetupEncryptionAlreadyEnabledNotice;

  /// No description provided for @firstTimeSetupContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get firstTimeSetupContinueButton;

  /// No description provided for @homeBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get homeBegin;

  /// No description provided for @homeCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get homeCountdown;

  /// No description provided for @homeStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get homeStopwatch;

  /// No description provided for @homeMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get homeMin;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historySelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String historySelected(int count);

  /// No description provided for @historyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Sessions'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} sessions? This cannot be undone.'**
  String historyDeleteConfirm(int count);

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Complete your first dhyana session\nto see it here'**
  String get historyEmptyHint;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @statsToggleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Toggle calendar view'**
  String get statsToggleCalendar;

  /// No description provided for @statsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get statsCurrentStreak;

  /// No description provided for @statsLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak'**
  String get statsLongestStreak;

  /// No description provided for @statsTotalSessions.
  ///
  /// In en, this message translates to:
  /// **'Total Sessions'**
  String get statsTotalSessions;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// No description provided for @statsDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String statsDays(num count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfile;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsNameNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNameNotSet;

  /// No description provided for @settingsEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get settingsEditName;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsColorPalette.
  ///
  /// In en, this message translates to:
  /// **'Color Palette'**
  String get settingsColorPalette;

  /// Display name of a color palette in the palette picker: the grey-green color of the sage herb
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get paletteSage;

  /// Display name of a color palette in the palette picker: the sea, a deep teal
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get paletteOcean;

  /// Display name of a color palette in the palette picker: the violet flower
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get paletteLavender;

  /// Display name of a color palette in the palette picker: the reddish-brown earth
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get paletteClay;

  /// Display name of a color palette in the palette picker: the blue-grey stone
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get paletteSlate;

  /// Display name of a color palette in the palette picker: the golden-brown resin
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get paletteAmber;

  /// Display name of a color palette in the palette picker: the woods, a deep green
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get paletteForest;

  /// Display name of a color palette in the palette picker: the Hoysala dynasty of medieval Karnataka, after the carved soapstone temples it built. A proper name: transliterate it
  ///
  /// In en, this message translates to:
  /// **'Hoysala'**
  String get paletteHoysala;

  /// Display name of a color palette in the palette picker: floor art drawn with white powder on red earth. Use the language's own word for it if it has one
  ///
  /// In en, this message translates to:
  /// **'Rangoli'**
  String get paletteRangoli;

  /// Display name of a color palette in the palette picker: the handloom sari with a crimson border from the town of Ilkal in Karnataka. A proper name: transliterate it
  ///
  /// In en, this message translates to:
  /// **'Ilkal'**
  String get paletteIlkal;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get settingsTimer;

  /// No description provided for @settingsDefaultMode.
  ///
  /// In en, this message translates to:
  /// **'Default Mode'**
  String get settingsDefaultMode;

  /// No description provided for @settingsDefaultDuration.
  ///
  /// In en, this message translates to:
  /// **'Default Duration'**
  String get settingsDefaultDuration;

  /// No description provided for @settingsDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String settingsDurationMinutes(int count);

  /// No description provided for @settingsCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get settingsCountdown;

  /// No description provided for @settingsCountdownDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a duration, timer counts down'**
  String get settingsCountdownDesc;

  /// No description provided for @settingsStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get settingsStopwatch;

  /// No description provided for @settingsStopwatchDesc.
  ///
  /// In en, this message translates to:
  /// **'Open-ended, stop manually'**
  String get settingsStopwatchDesc;

  /// No description provided for @settingsBellSounds.
  ///
  /// In en, this message translates to:
  /// **'Bell Sounds'**
  String get settingsBellSounds;

  /// No description provided for @settingsStartBell.
  ///
  /// In en, this message translates to:
  /// **'Start Bell'**
  String get settingsStartBell;

  /// No description provided for @settingsEndBell.
  ///
  /// In en, this message translates to:
  /// **'End Bell'**
  String get settingsEndBell;

  /// No description provided for @settingsIntervalBell.
  ///
  /// In en, this message translates to:
  /// **'Interval Bell'**
  String get settingsIntervalBell;

  /// No description provided for @settingsBellNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsBellNone;

  /// Shown as the selected bell when the user picked their own audio file from the device
  ///
  /// In en, this message translates to:
  /// **'Custom file'**
  String get settingsBellCustomFile;

  /// Shown instead of the selected bell or background music when the audio file the user picked from the device no longer exists
  ///
  /// In en, this message translates to:
  /// **'File missing'**
  String get settingsAudioFileMissing;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Bell Meditation'**
  String get bellSoundBellMeditation;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Bright Tibetan Bell'**
  String get bellSoundBrightTibetanBell;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Flat Tibetan Singing Bowl'**
  String get bellSoundFlatTibetanSingingBowl;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Indian Temple Bell'**
  String get bellSoundIndianTempleBell;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Singing Bell'**
  String get bellSoundSingingBell;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Temple Bells'**
  String get bellSoundTempleBells;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Wind Chime'**
  String get bellSoundWindChime;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Shiva Bells'**
  String get bellSoundShivaBells;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Hindu Temple Bells'**
  String get bellSoundHinduTempleBells;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Ghanta (Puja Bell)'**
  String get bellSoundGhanta;

  /// Display name of a bundled bell sound in the bell picker
  ///
  /// In en, this message translates to:
  /// **'Brass Bell'**
  String get bellSoundBrassBell;

  /// No description provided for @settingsPickFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Pick from device...'**
  String get settingsPickFromDevice;

  /// No description provided for @settingsEnableInterval.
  ///
  /// In en, this message translates to:
  /// **'Enable Interval Bell'**
  String get settingsEnableInterval;

  /// No description provided for @settingsIntervalEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {count} min'**
  String settingsIntervalEvery(int count);

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @settingsIntervalDuration.
  ///
  /// In en, this message translates to:
  /// **'Interval Duration'**
  String get settingsIntervalDuration;

  /// No description provided for @settingsIntervalSound.
  ///
  /// In en, this message translates to:
  /// **'Interval Sound'**
  String get settingsIntervalSound;

  /// No description provided for @settingsBgMusic.
  ///
  /// In en, this message translates to:
  /// **'Background Music'**
  String get settingsBgMusic;

  /// No description provided for @settingsMusicFile.
  ///
  /// In en, this message translates to:
  /// **'Music File'**
  String get settingsMusicFile;

  /// No description provided for @settingsMusicSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get settingsMusicSelected;

  /// No description provided for @settingsMusicNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsMusicNone;

  /// No description provided for @settingsRemoveMusic.
  ///
  /// In en, this message translates to:
  /// **'Remove Background Music'**
  String get settingsRemoveMusic;

  /// No description provided for @settingsTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get settingsTags;

  /// No description provided for @settingsAddTag.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get settingsAddTag;

  /// No description provided for @settingsAddTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get settingsAddTagTitle;

  /// No description provided for @settingsAddTagHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., focused'**
  String get settingsAddTagHint;

  /// No description provided for @settingsQuotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get settingsQuotes;

  /// No description provided for @settingsAddCustomQuote.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Quote'**
  String get settingsAddCustomQuote;

  /// No description provided for @settingsUserQuotes.
  ///
  /// In en, this message translates to:
  /// **'{count} user quotes'**
  String settingsUserQuotes(int count);

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExport;

  /// No description provided for @settingsExportDesc.
  ///
  /// In en, this message translates to:
  /// **'Save or share your sessions & config as JSON'**
  String get settingsExportDesc;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get settingsImport;

  /// No description provided for @settingsImportDesc.
  ///
  /// In en, this message translates to:
  /// **'Load from a Citta JSON export file'**
  String get settingsImportDesc;

  /// No description provided for @settingsImportReplaceMsg.
  ///
  /// In en, this message translates to:
  /// **'Replace all existing data, or merge with current data?'**
  String get settingsImportReplaceMsg;

  /// No description provided for @settingsMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get settingsMerge;

  /// No description provided for @settingsReplaceAll.
  ///
  /// In en, this message translates to:
  /// **'Replace All'**
  String get settingsReplaceAll;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully'**
  String get settingsImportSuccess;

  /// No description provided for @settingsImportError.
  ///
  /// In en, this message translates to:
  /// **'Invalid import file'**
  String get settingsImportError;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsExportChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExportChooseTitle;

  /// No description provided for @settingsExportChooseMsg.
  ///
  /// In en, this message translates to:
  /// **'Export as plain JSON, or encrypted?'**
  String get settingsExportChooseMsg;

  /// No description provided for @settingsExportChoosePlain.
  ///
  /// In en, this message translates to:
  /// **'Plain JSON'**
  String get settingsExportChoosePlain;

  /// No description provided for @settingsExportChooseEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted'**
  String get settingsExportChooseEncrypted;

  /// No description provided for @settingsExportDestMsg.
  ///
  /// In en, this message translates to:
  /// **'Save the export to a file on this device, or share it with another app?'**
  String get settingsExportDestMsg;

  /// No description provided for @settingsExportSaveToFile.
  ///
  /// In en, this message translates to:
  /// **'Save to file'**
  String get settingsExportSaveToFile;

  /// No description provided for @settingsExportShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get settingsExportShare;

  /// No description provided for @settingsExportSaved.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get settingsExportSaved;

  /// No description provided for @settingsImportEncryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Export'**
  String get settingsImportEncryptedTitle;

  /// No description provided for @settingsImportEncryptedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the password or recovery key used to encrypt this export.'**
  String get settingsImportEncryptedSubtitle;

  /// No description provided for @settingsImportEncryptedInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Password or recovery key'**
  String get settingsImportEncryptedInputLabel;

  /// No description provided for @settingsImportEncryptedSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get settingsImportEncryptedSubmitButton;

  /// No description provided for @settingsImportEncryptedErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the password or recovery key'**
  String get settingsImportEncryptedErrorEmpty;

  /// No description provided for @settingsImportEncryptedErrorWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or recovery key. Please try again.'**
  String get settingsImportEncryptedErrorWrong;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Notes'**
  String get notesTitle;

  /// No description provided for @notesPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your practice?'**
  String get notesPrompt;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Write about your experience... (plain text or markdown)'**
  String get notesHint;

  /// No description provided for @notesWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / 500 words'**
  String notesWordCount(int count);

  /// No description provided for @notesTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get notesTags;

  /// Asked when leaving Session Notes with the Back button while a note is typed or tags are selected. The session is already saved; only the note and tags would be lost.
  ///
  /// In en, this message translates to:
  /// **'Discard your note and tags? The session itself stays saved.'**
  String get notesDiscardMessage;

  /// Button in the discard dialog: leave Session Notes without the typed note and tags.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get notesDiscardConfirm;

  /// Button in the discard dialog: stay on Session Notes.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get notesKeepEditing;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session Complete'**
  String get sessionComplete;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionTitle;

  /// No description provided for @sessionDateAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String sessionDateAt(String date, String time);

  /// No description provided for @sessionCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get sessionCountdown;

  /// No description provided for @sessionStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get sessionStopwatch;

  /// No description provided for @sessionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sessionCompleted;

  /// No description provided for @sessionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sessionNotes;

  /// No description provided for @sessionNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes for this session'**
  String get sessionNoNotes;

  /// No description provided for @addQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Quote'**
  String get addQuoteTitle;

  /// No description provided for @addQuoteOriginalText.
  ///
  /// In en, this message translates to:
  /// **'Original Text *'**
  String get addQuoteOriginalText;

  /// No description provided for @addQuoteOriginalHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the quote in original script...'**
  String get addQuoteOriginalHint;

  /// No description provided for @addQuoteLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get addQuoteLanguage;

  /// No description provided for @addQuoteTranslation.
  ///
  /// In en, this message translates to:
  /// **'English Translation *'**
  String get addQuoteTranslation;

  /// No description provided for @addQuoteTranslationHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the English translation...'**
  String get addQuoteTranslationHint;

  /// No description provided for @addQuoteSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get addQuoteSource;

  /// No description provided for @addQuoteSourceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Bhagavad Gita'**
  String get addQuoteSourceHint;

  /// No description provided for @addQuoteReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get addQuoteReference;

  /// No description provided for @addQuoteReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Chapter 2, Verse 47'**
  String get addQuoteReferenceHint;

  /// No description provided for @addQuoteSave.
  ///
  /// In en, this message translates to:
  /// **'Save Quote'**
  String get addQuoteSave;

  /// No description provided for @addQuoteAdded.
  ///
  /// In en, this message translates to:
  /// **'Quote added'**
  String get addQuoteAdded;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHindi;

  /// No description provided for @langKannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get langKannada;

  /// No description provided for @langSanskrit.
  ///
  /// In en, this message translates to:
  /// **'Sanskrit'**
  String get langSanskrit;

  /// No description provided for @langTelugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get langTelugu;

  /// No description provided for @langTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get langTamil;

  /// No description provided for @langMalayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get langMalayalam;

  /// No description provided for @langFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get langFrench;

  /// No description provided for @langGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get langGerman;

  /// No description provided for @langJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get langJapanese;

  /// No description provided for @langHebrew.
  ///
  /// In en, this message translates to:
  /// **'Hebrew'**
  String get langHebrew;

  /// No description provided for @langChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get langChinese;

  /// No description provided for @langMarathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get langMarathi;

  /// No description provided for @langGujarati.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get langGujarati;

  /// No description provided for @langOdia.
  ///
  /// In en, this message translates to:
  /// **'Odia'**
  String get langOdia;

  /// No description provided for @langBengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get langBengali;

  /// No description provided for @langTulu.
  ///
  /// In en, this message translates to:
  /// **'Tulu'**
  String get langTulu;

  /// No description provided for @langKonkani.
  ///
  /// In en, this message translates to:
  /// **'Konkani'**
  String get langKonkani;

  /// No description provided for @langUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get langUrdu;

  /// No description provided for @langItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get langItalian;

  /// No description provided for @langSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get langSpanish;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get langArabic;

  /// No description provided for @langRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get langRussian;

  /// No description provided for @langPortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get langPortuguese;

  /// No description provided for @langMaithili.
  ///
  /// In en, this message translates to:
  /// **'Maithili'**
  String get langMaithili;

  /// No description provided for @langAssamese.
  ///
  /// In en, this message translates to:
  /// **'Assamese'**
  String get langAssamese;

  /// No description provided for @langPunjabi.
  ///
  /// In en, this message translates to:
  /// **'Punjabi'**
  String get langPunjabi;

  /// No description provided for @langOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get langOther;

  /// No description provided for @preSessionSetup.
  ///
  /// In en, this message translates to:
  /// **'Session Setup'**
  String get preSessionSetup;

  /// No description provided for @timerPaused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get timerPaused;

  /// No description provided for @encryptionToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt my reflections'**
  String get encryptionToggleTitle;

  /// No description provided for @encryptionToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your sessions on this device with a password'**
  String get encryptionToggleSubtitle;

  /// No description provided for @encryptionPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get encryptionPasswordLabel;

  /// No description provided for @encryptionConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get encryptionConfirmPasswordLabel;

  /// No description provided for @encryptionEnableButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Encryption'**
  String get encryptionEnableButton;

  /// No description provided for @encryptionErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get encryptionErrorEmpty;

  /// No description provided for @encryptionErrorTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters'**
  String encryptionErrorTooShort(int minLength);

  /// No description provided for @encryptionErrorMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get encryptionErrorMismatch;

  /// No description provided for @encryptionErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t enable encryption. Please try again.'**
  String get encryptionErrorGeneric;

  /// No description provided for @recoveryKeyScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery key'**
  String get recoveryKeyScreenTitle;

  /// No description provided for @recoveryKeyWarning.
  ///
  /// In en, this message translates to:
  /// **'This is the only way to recover your data if you forget your password. If you lose both, your data is permanently unrecoverable.'**
  String get recoveryKeyWarning;

  /// No description provided for @recoveryKeyCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get recoveryKeyCopyButton;

  /// No description provided for @recoveryKeyShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get recoveryKeyShareButton;

  /// No description provided for @recoveryKeyAckLabel.
  ///
  /// In en, this message translates to:
  /// **'I\'ve saved my recovery key in a safe place'**
  String get recoveryKeyAckLabel;

  /// No description provided for @recoveryKeyContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get recoveryKeyContinueButton;

  /// No description provided for @recoveryKeyErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t generate a recovery key. Please try again.'**
  String get recoveryKeyErrorGeneric;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Citta'**
  String get unlockTitle;

  /// No description provided for @unlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password or recovery key to access your reflections.'**
  String get unlockSubtitle;

  /// No description provided for @unlockInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Password or recovery key'**
  String get unlockInputLabel;

  /// No description provided for @unlockSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockSubmitButton;

  /// No description provided for @unlockErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password or recovery key'**
  String get unlockErrorEmpty;

  /// No description provided for @unlockErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or recovery key. Please try again.'**
  String get unlockErrorGeneric;

  /// No description provided for @unlockErrorCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Your encrypted data couldn\'t be read. It may be damaged.'**
  String get unlockErrorCorrupted;

  /// No description provided for @settingsEncryptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get settingsEncryptionTitle;

  /// No description provided for @settingsEncryptionSubtitleEnabled.
  ///
  /// In en, this message translates to:
  /// **'Your sessions are encrypted on this device'**
  String get settingsEncryptionSubtitleEnabled;

  /// No description provided for @settingsEncryptionSubtitleDisabled.
  ///
  /// In en, this message translates to:
  /// **'Protect your sessions with a password'**
  String get settingsEncryptionSubtitleDisabled;

  /// No description provided for @enableEncryptionScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Encryption'**
  String get enableEncryptionScreenTitle;

  /// No description provided for @settingsEncryptionDisableConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable encryption?'**
  String get settingsEncryptionDisableConfirmTitle;

  /// No description provided for @settingsEncryptionDisableConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your sessions will be stored as plain text on this device again.'**
  String get settingsEncryptionDisableConfirmMessage;

  /// No description provided for @settingsEncryptionDisableConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get settingsEncryptionDisableConfirmButton;

  /// No description provided for @settingsEncryptionDisableError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t disable encryption. Please try again.'**
  String get settingsEncryptionDisableError;

  /// No description provided for @settingsChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsChangePasswordTitle;

  /// No description provided for @settingsChangePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update the password protecting your sessions'**
  String get settingsChangePasswordSubtitle;

  /// No description provided for @changePasswordScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordScreenTitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordSubmitButton;

  /// No description provided for @changePasswordErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your current and new passwords'**
  String get changePasswordErrorEmpty;

  /// No description provided for @changePasswordErrorTooShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least {minLength} characters'**
  String changePasswordErrorTooShort(int minLength);

  /// No description provided for @changePasswordErrorMismatch.
  ///
  /// In en, this message translates to:
  /// **'New passwords don\'t match'**
  String get changePasswordErrorMismatch;

  /// No description provided for @changePasswordErrorWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect'**
  String get changePasswordErrorWrongCurrent;

  /// No description provided for @changePasswordErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change password. Please try again.'**
  String get changePasswordErrorGeneric;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get changePasswordSuccess;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'as',
        'bn',
        'de',
        'en',
        'es',
        'fr',
        'gu',
        'he',
        'hi',
        'it',
        'ja',
        'kn',
        'kok',
        'mai',
        'ml',
        'mr',
        'or',
        'pa',
        'pt',
        'ru',
        'sa',
        'ta',
        'tcy',
        'te',
        'ur',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'as':
      return AppLocalizationsAs();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'gu':
      return AppLocalizationsGu();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'kn':
      return AppLocalizationsKn();
    case 'kok':
      return AppLocalizationsKok();
    case 'mai':
      return AppLocalizationsMai();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'or':
      return AppLocalizationsOr();
    case 'pa':
      return AppLocalizationsPa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sa':
      return AppLocalizationsSa();
    case 'ta':
      return AppLocalizationsTa();
    case 'tcy':
      return AppLocalizationsTcy();
    case 'te':
      return AppLocalizationsTe();
    case 'ur':
      return AppLocalizationsUr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
