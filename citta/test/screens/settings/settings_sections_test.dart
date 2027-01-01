import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' hide AudioSource;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/l10n/fallback_localizations_delegate.dart';
import 'package:citta/models/app_language.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/models/app_theme_mode.dart';
import 'package:citta/models/audio_source.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/screens/settings/profile_section.dart';
import 'package:citta/screens/settings/appearance_section.dart';
import 'package:citta/screens/settings/language_picker.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:citta/screens/settings/timer_section.dart';
import 'package:citta/screens/settings/bells_section.dart';
import 'package:citta/screens/settings/bg_music_section.dart';
import 'package:citta/screens/settings/tags_section.dart';
import 'package:citta/screens/settings/data_section.dart';
import 'package:citta/screens/settings/palette_picker.dart';
import 'package:citta/screens/settings/settings_widgets.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/crypto_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/theme/app_theme.dart';

// ---------------------------------------------------------------------------
// Test doubles
// ---------------------------------------------------------------------------

class _FakeAudioPlayer implements AudioPlayerBase {
  @override
  Future<void> setAsset(String path) async {}
  @override
  Future<void> setFilePath(String path) async {}
  @override
  Future<void> setLoopMode(LoopMode mode) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

class _FakeAudioSession implements AudioSessionBase {
  @override
  Future<void> configure(AudioSessionConfiguration _) async {}
  @override
  Stream<AudioInterruptionEvent> get interruptionEventStream =>
      const Stream.empty();
}

// Stubs FilePicker.platform so tests can simulate a user picking a file
// without touching the real OS file picker.
class _FakeFilePicker extends FilePicker with MockPlatformInterfaceMixin {
  _FakeFilePicker(this._resultPath,
      {this.saveResult = '/storage/emulated/0/Download/export.json',
      this.saveThrows = false});
  final String? _resultPath;
  int clearTemporaryFilesCalls = 0;

  /// What [saveFile] returns: the system save dialog's result, or null when
  /// the user cancels it.
  final String? saveResult;
  final bool saveThrows;
  int saveFileCalls = 0;
  String? savedFileName;
  Uint8List? savedBytes;

  @override
  Future<String?> saveFile({
    String? dialogTitle,
    String? fileName,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Uint8List? bytes,
    bool lockParentWindow = false,
  }) async {
    saveFileCalls++;
    savedFileName = fileName;
    savedBytes = bytes;
    if (saveThrows) {
      throw PlatformException(code: 'boom', message: 'save failed');
    }
    return saveResult;
  }

  @override
  Future<bool?> clearTemporaryFiles() async {
    clearTemporaryFilesCalls++;
    return true;
  }

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (_resultPath == null) return null;
    return FilePickerResult([
      PlatformFile(path: _resultPath, name: 'music.mp3', size: 0),
    ]);
  }
}

// Points getTemporaryDirectory() at a test folder (the app's cache on
// Android).
class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this._tempPath);
  final String _tempPath;

  @override
  Future<String?> getTemporaryPath() async => _tempPath;
}

const _shareChannel = MethodChannel('dev.fluttercommunity.plus/share');

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

// IMPORTANT: call only from setUp(), never inside testWidgets() — real async
// I/O does not complete under fakeAsync.
Future<AppState> _makeAndInit(String basePath,
    {ConfigModel? initialConfig, CryptoService? cryptoService}) async {
  final storage =
      StorageService.withBasePath(basePath, cryptoService: cryptoService);
  if (initialConfig != null) await storage.saveConfig(initialConfig);
  final appState = AppState(
    storageService: storage,
    quoteService: QuoteService(storage),
    audioService: AudioService.withPlayers(
      bellPlayer: _FakeAudioPlayer(),
      musicPlayer: _FakeAudioPlayer(),
      sessionFactory: () async => _FakeAudioSession(),
    ),
    statsService: const StatsService(),
  );
  await appState.initialize();
  return appState;
}

// Gives real disk I/O that a tap starts without awaiting (a file pick, copy
// and config save) real time to finish, polling so a slow runner doesn't
// flake.
Future<void> _waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 250 && !done(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
  }
}

Widget _wrap(AppState appState, Widget child) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: [child])),
      ),
    );

// Like `_wrap`, but puts [child] in the first tab of an IndexedStack, the way
// MainShell keeps the Settings tab alive, with buttons to switch tabs.
Widget _tabsWrap(AppState appState, Widget child) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: _TabsHarness(child: child),
      ),
    );

class _TabsHarness extends StatefulWidget {
  const _TabsHarness({required this.child});
  final Widget child;

  @override
  State<_TabsHarness> createState() => _TabsHarnessState();
}

class _TabsHarnessState extends State<_TabsHarness> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            ListView(children: [widget.child]),
            const Text('Other tab'),
          ],
        ),
        bottomNavigationBar: Row(
          children: [
            TextButton(
                onPressed: () => setState(() => _index = 0),
                child: const Text('Go to section tab')),
            TextButton(
                onPressed: () => setState(() => _index = 1),
                child: const Text('Go to other tab')),
          ],
        ),
      );
}

// Like `_wrap`, but forces [locale] and uses the same localization delegates
// as the real app (main.dart), so every supported locale resolves.
Widget _localeWrap(AppState appState, Widget child, Locale locale) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          GlobalWidgetsLocalizations.delegate,
          FallbackCupertinoLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: [child])),
      ),
    );

// Wraps with the app's real light/dark themes (unlike `_wrap`, which relies
// on Flutter's default MaterialApp theme) so tests can assert on the actual
// resolved AppColors/DarkAppColors value behind Theme.of(context).
Widget _themedWrap(AppState appState, Widget child, {required bool dark}) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: [child])),
      ),
    );

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  // ---------------------------------------------------------------------------
  // ProfileSection
  // ---------------------------------------------------------------------------

  group('ProfileSection – no user name', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows "not set" when userName is null', (tester) async {
      await tester.pumpWidget(_wrap(appState, const ProfileSection()));
      await tester.pump();
      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('tapping name tile opens edit dialog', (tester) async {
      await tester.pumpWidget(_wrap(appState, const ProfileSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('ProfileSection – with user name', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(userName: 'Arjuna'));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows userName when set', (tester) async {
      await tester.pumpWidget(_wrap(appState, const ProfileSection()));
      await tester.pump();
      expect(find.text('Arjuna'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // AppearanceSection
  // ---------------------------------------------------------------------------

  group('AppearanceSection – light theme', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(themeMode: AppThemeMode.light));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows current theme name', (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      expect(find.textContaining('Light', findRichText: true), findsOneWidget);
    });
  });

  group('AppearanceSection – default', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('tapping theme tile opens picker dialog', (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      expect(find.byType(SimpleDialog), findsOneWidget);
    });

    testWidgets('tapping language tile opens picker dialog', (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).at(1));
      await tester.pump();
      expect(find.byType(SimpleDialog), findsOneWidget);
    });

    testWidgets('shows current palette name', (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      expect(
          find.textContaining('Hoysala', findRichText: true), findsOneWidget);
    });

    testWidgets('tapping color palette tile opens picker dialog',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).at(2));
      await tester.pump();
      expect(find.byType(SimpleDialog), findsOneWidget);
    });

    testWidgets('palette picker lists every palette with swatch previews',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).at(2));
      await tester.pump();

      final en = lookupAppLocalizations(const Locale('en'));
      for (final palette in AppPalette.values) {
        expect(
            find.descendant(
                of: find.byType(SimpleDialog),
                matching: find.text(localizedPaletteName(en, palette))),
            findsOneWidget);
      }
      // Each option previews 3 representative swatch colors.
      expect(find.byType(CircleAvatar),
          findsNWidgets(AppPalette.values.length * 3));
    });

    testWidgets('selecting a palette persists the choice and closes the dialog',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const AppearanceSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).at(2));
      await tester.pump();

      await tester.runAsync(() => tester.tap(find.text('Ocean')));
      // Wait for the save itself, not a fixed delay (issue #244).
      await _waitFor(tester, () => appState.config.colorPalette == 'ocean');
      await tester.pump();

      expect(appState.config.colorPalette, 'ocean');
      expect(find.byType(SimpleDialog), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // TimerSection
  // ---------------------------------------------------------------------------

  group('TimerSection – countdown mode', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              timerMode: TimerMode.countdown, countdownDuration: 900));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows Countdown label', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TimerSection()));
      await tester.pump();
      expect(
          find.textContaining('Countdown', findRichText: true), findsOneWidget);
    });

    testWidgets('shows duration tile (15 min)', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TimerSection()));
      await tester.pump();
      expect(find.textContaining('15', findRichText: true), findsOneWidget);
    });

    testWidgets('tapping mode tile opens picker dialog', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TimerSection()));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      expect(find.byType(SimpleDialog), findsOneWidget);
    });
  });

  group('TimerSection – stopwatch mode', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(timerMode: TimerMode.stopwatch));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('hides duration tile in stopwatch mode', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TimerSection()));
      await tester.pump();
      // Only the mode tile — no duration tile
      expect(find.byType(SettingsTile), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // BellsSection
  // ---------------------------------------------------------------------------

  group('BellsSection – interval disabled', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(intervalEnabled: false));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('renders start and end bell tiles and the interval switch',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const BellsSection()));
      await tester.pump();
      expect(find.byType(ListTile), findsWidgets);
      expect(find.byType(SwitchListTile), findsOneWidget);
    });

    testWidgets('interval sub-tiles are hidden', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BellsSection()));
      await tester.pump();
      // start bell + end bell = 2 SettingsTiles; no interval duration/sound
      expect(find.byType(SettingsTile), findsNWidgets(2));
    });
  });

  group('BellsSection – interval enabled', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(intervalEnabled: true));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('interval sub-tiles are visible', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BellsSection()));
      await tester.pump();
      // start bell + end bell + interval duration + interval sound = 4
      expect(find.byType(SettingsTile), findsNWidgets(4));
    });
  });

  // ---------------------------------------------------------------------------
  // TagsSection
  // ---------------------------------------------------------------------------

  group('TagsSection – two tags', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(tags: ['calm', 'deep']));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('renders existing tags as chips', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TagsSection()));
      await tester.pump();
      expect(find.widgetWithText(Chip, 'calm'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'deep'), findsOneWidget);
    });
  });

  group('TagsSection – default', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows add-tag ActionChip', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TagsSection()));
      await tester.pump();
      expect(find.byType(ActionChip), findsOneWidget);
    });

    testWidgets('tapping add-tag chip opens dialog', (tester) async {
      await tester.pumpWidget(_wrap(appState, const TagsSection()));
      await tester.pump();
      await tester.tap(find.byType(ActionChip));
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // DataSection
  // ---------------------------------------------------------------------------

  group('DataSection', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('shows export and import tiles', (tester) async {
      await tester.pumpWidget(_wrap(appState, const DataSection()));
      await tester.pump();
      expect(find.byType(SettingsTile), findsNWidgets(2));
    });
  });

  // Issue #222: with encryption on, plain exports and imported files must not
  // stay readable in the app's cache, on success and on failure.
  group('DataSection – cache cleanup (issue #222)', () {
    late Directory tmpDir;
    late Directory cacheDir;
    late AppState appState;
    late PathProviderPlatform originalPathProvider;
    late String importPath;
    String? sharedPath;
    bool sharedFileExisted = false;
    bool shareThrows = false;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      cacheDir = Directory('${tmpDir.path}/cache')..createSync();
      Directory('${tmpDir.path}/data').createSync();
      originalPathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(cacheDir.path);
      appState = await _makeAndInit(
        '${tmpDir.path}/data',
        cryptoService: CryptoService(
          argon2Parallelism: 1,
          argon2MemoryKiB: 8,
          argon2Iterations: 1,
        ),
      );
      await appState.storageService
          .enableEncryption(password: 'pw-for-cache-test');

      // A plain export picked through file_picker, which copies it to
      // <cache>/file_picker/<millis>/ on Android.
      final picked = File('${cacheDir.path}/file_picker/1700000000000/b.json');
      await picked.parent.create(recursive: true);
      await picked.writeAsString(await appState.storageService.exportAllData());
      importPath = picked.path;

      sharedPath = null;
      sharedFileExisted = false;
      shareThrows = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_shareChannel, (call) async {
        final paths = (call.arguments as Map)['paths'] as List;
        sharedPath = paths.single as String;
        sharedFileExisted = File(sharedPath!).existsSync();
        if (shareThrows) {
          throw PlatformException(code: 'boom', message: 'share failed');
        }
        return 'dev.fluttercommunity.plus/share/unavailable';
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_shareChannel, null);
      PathProviderPlatform.instance = originalPathProvider;
      tmpDir.deleteSync(recursive: true);
    });

    List<String> exportFilesInCache() => cacheDir
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.path)
        .where((p) => p.contains('citta_export_'))
        .toList();

    // Lets real I/O started by a tap finish, then rebuilds.
    Future<void> settle(WidgetTester tester, bool Function() done) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      await tester.pump();
    }

    Future<void> exportPlain(WidgetTester tester) async {
      await tester.pumpWidget(_wrap(appState, const DataSection()));
      await tester.pump();
      await tester.tap(find.text('Export Data'));
      await settle(tester,
          () => find.byKey(const Key('exportDestShareButton')).evaluate().isNotEmpty);
      await tester.tap(find.byKey(const Key('exportDestShareButton')));
      await settle(tester,
          () => find.byKey(const Key('exportChoosePlainButton')).evaluate().isNotEmpty);
      await tester.tap(find.byKey(const Key('exportChoosePlainButton')));
    }

    testWidgets('a shared plain export leaves no copy in the cache',
        (tester) async {
      await exportPlain(tester);
      await settle(tester,
          () => sharedPath != null && exportFilesInCache().isEmpty);

      expect(sharedPath, isNotNull);
      expect(sharedFileExisted, isTrue,
          reason: 'the file must still exist while it is being shared');
      expect(exportFilesInCache(), isEmpty);
    });

    testWidgets('a failed share still removes the export file',
        (tester) async {
      shareThrows = true;
      await exportPlain(tester);
      await settle(tester,
          () => find.textContaining('Export failed').evaluate().isNotEmpty);

      expect(sharedPath, isNotNull);
      expect(find.textContaining('Export failed'), findsOneWidget);
      await settle(tester, () => exportFilesInCache().isEmpty);
      expect(exportFilesInCache(), isEmpty);
    });

    Future<void> pickImport(WidgetTester tester) async {
      FilePicker.platform = _FakeFilePicker(importPath);
      await tester.pumpWidget(_wrap(appState, const DataSection()));
      await tester.pump();
      await tester.tap(find.text('Import Data'));
      await settle(tester, () => find.text('Merge').evaluate().isNotEmpty);
    }

    testWidgets('an imported file is removed from the cache after import',
        (tester) async {
      await pickImport(tester);
      await tester.tap(find.text('Merge'));
      await settle(tester,
          () => find.text('Data imported successfully').evaluate().isNotEmpty);

      expect(find.text('Data imported successfully'), findsOneWidget);
      expect(File(importPath).existsSync(), isFalse);
    });

    testWidgets('a picked file is removed from the cache when the import is '
        'cancelled', (tester) async {
      await pickImport(tester);
      expect(File(importPath).existsSync(), isFalse);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(File(importPath).existsSync(), isFalse);
    });
  });

  // Issue #223: export can save to a file the user picks, without any other
  // app, for plain and encrypted exports, and sharing still works.
  group('DataSection – Save to file (issue #223)', () {
    late Directory tmpDir;
    late Directory cacheDir;
    late PathProviderPlatform originalPathProvider;
    late FilePicker originalFilePicker;
    int shareCalls = 0;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      cacheDir = Directory('${tmpDir.path}/cache')..createSync();
      Directory('${tmpDir.path}/data').createSync();
      originalPathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(cacheDir.path);
      originalFilePicker = FilePicker.platform;
      shareCalls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_shareChannel, (call) async {
        shareCalls++;
        return 'dev.fluttercommunity.plus/share/unavailable';
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_shareChannel, null);
      PathProviderPlatform.instance = originalPathProvider;
      FilePicker.platform = originalFilePicker;
      tmpDir.deleteSync(recursive: true);
    });

    Future<AppState> makeState({bool encrypted = false}) async {
      final appState = await _makeAndInit(
        '${tmpDir.path}/data',
        cryptoService: CryptoService(
          argon2Parallelism: 1,
          argon2MemoryKiB: 8,
          argon2Iterations: 1,
        ),
      );
      if (encrypted) {
        await appState.storageService.enableEncryption(password: 'pw-223');
      }
      return appState;
    }

    Future<void> settle(WidgetTester tester, bool Function() done) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      await tester.pump();
    }

    bool shown(Key key) => find.byKey(key).evaluate().isNotEmpty;

    Future<void> openDestinationDialog(
        WidgetTester tester, AppState appState) async {
      await tester.pumpWidget(_wrap(appState, const DataSection()));
      await tester.pump();
      await tester.tap(find.text('Export Data'));
      await settle(tester, () => shown(const Key('exportDestSaveButton')));
    }

    List<File> cacheFiles() =>
        cacheDir.listSync(recursive: true).whereType<File>().toList();

    testWidgets('Export offers Save to file and Share', (tester) async {
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      expect(find.text('Save to file'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    });

    testWidgets('Save to file writes the plain export through the system '
        'save dialog, without sharing or a cache file', (tester) async {
      final picker = _FakeFilePicker(null);
      FilePicker.platform = picker;
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestSaveButton')));
      await settle(
          tester, () => find.text('Export saved').evaluate().isNotEmpty);

      expect(picker.saveFileCalls, 1);
      expect(picker.savedFileName,
          matches(RegExp(r'^citta_export_\d{4}-\d{2}-\d{2}\.json$')));
      final content = utf8.decode(picker.savedBytes!);
      expect(appState.storageService.isEncryptedExport(content), isFalse);
      expect(jsonDecode(content), containsPair('version', 1));
      expect(find.text('Export saved'), findsOneWidget);
      expect(shareCalls, 0);
      expect(cacheFiles(), isEmpty);
    });

    testWidgets('Save to file with encryption on saves the encrypted bundle',
        (tester) async {
      final picker = _FakeFilePicker(null);
      FilePicker.platform = picker;
      final appState =
          (await tester.runAsync(() => makeState(encrypted: true)))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestSaveButton')));
      await settle(tester, () => shown(const Key('exportChooseEncryptedButton')));
      await tester.tap(find.byKey(const Key('exportChooseEncryptedButton')));
      await settle(
          tester, () => find.text('Export saved').evaluate().isNotEmpty);

      expect(picker.savedFileName, endsWith('_encrypted.json'));
      final content = utf8.decode(picker.savedBytes!);
      expect(appState.storageService.isEncryptedExport(content), isTrue);
      final decrypted = await tester.runAsync(() =>
          appState.storageService.decryptExportContent(content, 'pw-223'));
      expect(decrypted, isNotNull);
      expect(cacheFiles(), isEmpty);
    });

    testWidgets('Save to file with encryption on can still save plain JSON',
        (tester) async {
      final picker = _FakeFilePicker(null);
      FilePicker.platform = picker;
      final appState =
          (await tester.runAsync(() => makeState(encrypted: true)))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestSaveButton')));
      await settle(tester, () => shown(const Key('exportChoosePlainButton')));
      await tester.tap(find.byKey(const Key('exportChoosePlainButton')));
      await settle(
          tester, () => find.text('Export saved').evaluate().isNotEmpty);

      final content = utf8.decode(picker.savedBytes!);
      expect(appState.storageService.isEncryptedExport(content), isFalse);
      expect(cacheFiles(), isEmpty);
    });

    testWidgets('cancelling the system save dialog shows no message',
        (tester) async {
      final picker = _FakeFilePicker(null, saveResult: null);
      FilePicker.platform = picker;
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestSaveButton')));
      await settle(tester, () => picker.saveFileCalls > 0);
      await settle(tester, () => false);

      expect(picker.saveFileCalls, 1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a failed save shows the export-failed message',
        (tester) async {
      FilePicker.platform = _FakeFilePicker(null, saveThrows: true);
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestSaveButton')));
      await settle(tester,
          () => find.textContaining('Export failed').evaluate().isNotEmpty);

      expect(find.textContaining('Export failed'), findsOneWidget);
    });

    testWidgets('Share still shares the export', (tester) async {
      final picker = _FakeFilePicker(null);
      FilePicker.platform = picker;
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.byKey(const Key('exportDestShareButton')));
      await settle(tester, () => shareCalls > 0);

      expect(shareCalls, 1);
      expect(picker.saveFileCalls, 0);
    });

    testWidgets('cancelling the destination dialog exports nothing',
        (tester) async {
      final picker = _FakeFilePicker(null);
      FilePicker.platform = picker;
      final appState = (await tester.runAsync(makeState))!;
      await openDestinationDialog(tester, appState);
      await tester.tap(find.text('Cancel'));
      await settle(tester, () => false);

      expect(find.byType(AlertDialog), findsNothing);
      expect(picker.saveFileCalls, 0);
      expect(shareCalls, 0);
    });
  });

  // ---------------------------------------------------------------------------
  // BgMusicSection
  // ---------------------------------------------------------------------------

  group('BgMusicSection – picking a file', () {
    late Directory tmpDir;
    late AppState appState;
    late _FakeFilePicker picker;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
      final picked = File('${tmpDir.path}/cache/file_picker/track.mp3')
        ..createSync(recursive: true)
        ..writeAsBytesSync([5, 6]);
      FilePicker.platform = picker = _FakeFilePicker(picked.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('stores a copy of the picked file outside the cache (#220)',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const BgMusicSection()));
      await tester.pump();
      // The tap triggers a fire-and-forget async chain (file pick and copy,
      // then a real-disk read+write via AppState.mutateConfig) that
      // testWidgets' onTap dispatch does not await. Tap inside
      // tester.runAsync() and poll with real delays so that chain gets
      // genuine wall-clock time to finish before we assert on its result.
      await tester.runAsync(() => tester.tap(find.byType(SettingsTile)));
      await _waitFor(tester, () => appState.config.backgroundMusic != null);
      await tester.pump();
      final stored = appState.config.backgroundMusic!;
      expect(stored.isCustom, isTrue);
      expect(stored.path, startsWith('${tmpDir.path}/custom_audio/'));
      expect(File(stored.path!).readAsBytesSync(), [5, 6]);
      // Another setting may still use a file in file_picker's cache.
      expect(picker.clearTemporaryFilesCalls, 0);
    });
  });

  group('BgMusicSection – cancelling the file picker', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
      FilePicker.platform = _FakeFilePicker(null);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('leaves backgroundMusic unset when the picker returns null',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const BgMusicSection()));
      await tester.pump();
      await tester.runAsync(() => tester.tap(find.byType(SettingsTile)));
      await tester.pump();
      expect(appState.config.backgroundMusic, isNull);
    });
  });

  group('BgMusicSection – legacy raw-path config', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      // Represents the parsed form of a pre-`custom:`-prefix legacy config
      // (the string-parsing itself is covered by ConfigModel.fromJson tests).
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              backgroundMusic: const AudioSource.custom('/legacy/music.mp3')));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('renders as selected and can be removed', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BgMusicSection()));
      await tester.pump();
      expect(find.byIcon(Icons.clear), findsOneWidget);

      await tester.runAsync(() => tester.tap(find.byIcon(Icons.clear)));
      // Wait for the save itself, not a fixed delay (issue #244), then for
      // the remove's prune: prune calls run one after another, so this one
      // finishes after it, before tearDown deletes the directory.
      await _waitFor(tester, () => appState.config.backgroundMusic == null);
      await tester.runAsync(
          () => appState.customAudioStore.prune(appState.config));
      await tester.pump();
      expect(appState.config.backgroundMusic, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Custom audio outside the cache (issue #220)
  // ---------------------------------------------------------------------------

  group('BgMusicSection – music file gone (issue #220)', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              backgroundMusic:
                  AudioSource.custom('${tmpDir.path}/custom_audio/gone.mp3')));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('says the file is missing', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BgMusicSection()));
      await tester.pump();
      expect(find.text('File missing'), findsOneWidget);
      expect(find.text('Selected'), findsNothing);
    });
  });

  group('BgMusicSection – removing music deletes its copy (issue #220)', () {
    late Directory tmpDir;
    late AppState appState;
    late File copy;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      copy = File('${tmpDir.path}/custom_audio/music.mp3')
        ..createSync(recursive: true);
      appState = await _makeAndInit(tmpDir.path,
          initialConfig:
              ConfigModel(backgroundMusic: AudioSource.custom(copy.path)));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('remove deletes the stored file', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BgMusicSection()));
      await tester.pump();
      expect(find.text('Selected'), findsOneWidget);

      await tester.runAsync(() => tester.tap(find.byIcon(Icons.clear)));
      await _waitFor(tester, () => !copy.existsSync());
      await tester.pump();

      expect(appState.config.backgroundMusic, isNull);
      expect(copy.existsSync(), isFalse);
    });
  });

  group('BellsSection – custom bell file (issue #220)', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              bellEnd:
                  AudioSource.custom('${tmpDir.path}/custom_audio/gone.mp3')));
      final picked = File('${tmpDir.path}/cache/file_picker/bell.mp3')
        ..createSync(recursive: true)
        ..writeAsBytesSync([3, 1]);
      FilePicker.platform = _FakeFilePicker(picked.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    Future<void> openEndBellPicker(WidgetTester tester) async {
      await tester.tap(find.text('End Bell'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // dialog opens
    }

    testWidgets('a missing file shows "File missing"', (tester) async {
      await tester.pumpWidget(_wrap(appState, const BellsSection()));
      await tester.pump();
      expect(find.text('File missing'), findsOneWidget);
      expect(find.text('Custom file'), findsNothing);
    });

    testWidgets(
        'picking a file stores a copy; choosing a built-in bell deletes it',
        (tester) async {
      await tester.pumpWidget(_wrap(appState, const BellsSection()));
      await tester.pump();

      await openEndBellPicker(tester);
      await tester.ensureVisible(find.text('Pick from device...'));
      await tester.pump();
      final gone = appState.config.bellEnd;
      await tester.runAsync(() => tester.tap(find.text('Pick from device...')));
      await _waitFor(tester, () => appState.config.bellEnd != gone);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // dialog closes

      final stored = appState.config.bellEnd;
      expect(stored.path, startsWith('${tmpDir.path}/custom_audio/'));
      expect(File(stored.path!).readAsBytesSync(), [3, 1]);
      expect(find.text('Custom file'), findsOneWidget);

      await openEndBellPicker(tester);
      await tester.ensureVisible(find.text('Ghanta (Puja Bell)'));
      await tester.pump();
      await tester.runAsync(() => tester.tap(find.text('Ghanta (Puja Bell)')));
      await _waitFor(tester, () => !File(stored.path!).existsSync());
      await tester.pump();

      expect(appState.config.bellEnd, const AudioSource.bundled('ghanta'));
      expect(File(stored.path!).existsSync(), isFalse);
    });
  });

  // ---------------------------------------------------------------------------
  // A custom file deleted while the app runs (issue #241)
  // ---------------------------------------------------------------------------

  group('custom file deleted after the section was built (issue #241)', () {
    late Directory tmpDir;
    late AppState appState;
    late File bell;
    late File music;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      bell = File('${tmpDir.path}/custom_audio/bell.mp3')
        ..createSync(recursive: true);
      music = File('${tmpDir.path}/custom_audio/music.mp3')
        ..createSync(recursive: true);
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              bellStart: AudioSource.custom(bell.path),
              backgroundMusic: AudioSource.custom(music.path)));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    Future<void> switchTabAwayAndBack(WidgetTester tester) async {
      await tester.tap(find.text('Go to other tab'));
      await tester.pump();
      await tester.tap(find.text('Go to section tab'));
      await tester.pump();
    }

    Future<void> backgroundAndResume(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
    }

    testWidgets('bell: shows "File missing" after a tab switch',
        (tester) async {
      await tester.pumpWidget(_tabsWrap(appState, const BellsSection()));
      await tester.pump();
      expect(find.text('Custom file'), findsOneWidget);

      bell.deleteSync();
      await switchTabAwayAndBack(tester);

      expect(find.text('File missing'), findsOneWidget);
      expect(find.text('Custom file'), findsNothing);
    });

    testWidgets('music: shows "File missing" after a tab switch',
        (tester) async {
      await tester.pumpWidget(_tabsWrap(appState, const BgMusicSection()));
      await tester.pump();
      expect(find.text('Selected'), findsOneWidget);

      music.deleteSync();
      await switchTabAwayAndBack(tester);

      expect(find.text('File missing'), findsOneWidget);
      expect(find.text('Selected'), findsNothing);
    });

    testWidgets('bell and music: show "File missing" after the app resumes',
        (tester) async {
      await tester.pumpWidget(_tabsWrap(
          appState,
          const Column(children: [BellsSection(), BgMusicSection()])));
      await tester.pump();
      expect(find.text('Custom file'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);

      bell.deleteSync();
      music.deleteSync();
      await backgroundAndResume(tester);

      expect(find.text('File missing'), findsNWidgets(2));
      expect(find.text('Custom file'), findsNothing);
      expect(find.text('Selected'), findsNothing);
    });

    testWidgets('files still there: labels stay after tab switch and resume',
        (tester) async {
      await tester.pumpWidget(_tabsWrap(
          appState,
          const Column(children: [BellsSection(), BgMusicSection()])));
      await tester.pump();

      await switchTabAwayAndBack(tester);
      await backgroundAndResume(tester);

      expect(find.text('Custom file'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);
      expect(find.text('File missing'), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // Theme.of(context) migration (issue #62)
  // ---------------------------------------------------------------------------

  group('SettingsTile — default trailing chevron color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    const tile = SettingsTile(title: 'Foo', subtitle: 'Bar');

    testWidgets('uses the light theme hint color in light mode',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, tile, dark: false));
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_right));
      expect(icon.color, AppColors.textHint,
          reason:
              'default chevron must come from context.adaptiveColors.textHint, not a stray hardcoded literal');
    });

    testWidgets('adapts to the dark theme hint color in dark mode',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, tile, dark: true));
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_right));
      expect(icon.color, DarkAppColors.textHint);
      expect(icon.color, isNot(AppColors.textHint),
          reason:
              'must not stay pinned to the light-theme literal under dark theme');
    });
  });

  group('SectionHeader — title color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path);
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    const header = SectionHeader(title: 'foo');

    testWidgets('uses the light theme hint color in light mode',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, header, dark: false));
      await tester.pump();
      final text = tester.widget<Text>(find.text('FOO'));
      expect(text.style?.color, AppColors.textHint);
    });

    testWidgets('adapts to the dark theme hint color in dark mode',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, header, dark: true));
      await tester.pump();
      final text = tester.widget<Text>(find.text('FOO'));
      expect(text.style?.color, DarkAppColors.textHint);
      expect(text.style?.color, isNot(AppColors.textHint));
    });
  });

  group('BgMusicSection — remove-music icon color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(
              backgroundMusic: const AudioSource.custom('/legacy/music.mp3')));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('uses the light theme error color in light mode',
        (tester) async {
      await tester.pumpWidget(
          _themedWrap(appState, const BgMusicSection(), dark: false));
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.clear));
      expect(icon.color, AppColors.error,
          reason:
              'must come from colorScheme.error, not a stray hardcoded literal');
    });

    testWidgets('adapts to the dark theme error color in dark mode',
        (tester) async {
      await tester.pumpWidget(
          _themedWrap(appState, const BgMusicSection(), dark: true));
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.clear));
      expect(icon.color, DarkAppColors.error);
      expect(icon.color, isNot(AppColors.error));
    });
  });

  group('BellsSection — selected picker option color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(bellStart: AudioSource.none));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    Future<void> openStartBellPicker(WidgetTester tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const BellsSection(), dark: false));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
    }

    testWidgets('selected "None" option uses the light theme primary color',
        (tester) async {
      await openStartBellPicker(tester);
      final text = tester.widget<Text>(find.descendant(
          of: find.byType(SimpleDialog), matching: find.text('None')));
      expect(text.style?.color, AppColors.primary);
    });

    testWidgets('selected "None" option adapts to the dark theme primary color',
        (tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const BellsSection(), dark: true));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      final text = tester.widget<Text>(find.descendant(
          of: find.byType(SimpleDialog), matching: find.text('None')));
      expect(text.style?.color, DarkAppColors.primary);
      expect(text.style?.color, isNot(AppColors.primary));
    });
  });

  group('AppearanceSection — localized palette names', () {
    late Directory tmpDir;
    late AppState appState;
    final hi = lookupAppLocalizations(const Locale('hi'));

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(colorPalette: 'ocean'));
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('current-value subtitle shows the translated name',
        (tester) async {
      await tester.pumpWidget(_localeWrap(
          appState, const AppearanceSection(), const Locale('hi')));
      await tester.pump();
      expect(find.text(hi.paletteOcean), findsOneWidget);
      expect(find.text('Ocean'), findsNothing);
    });

    testWidgets('picker lists every palette by its translated name',
        (tester) async {
      await tester.pumpWidget(_localeWrap(
          appState, const AppearanceSection(), const Locale('hi')));
      await tester.pump();
      await tester.tap(find.text(hi.settingsColorPalette));
      await tester.pump();
      final titles = tester
          .widgetList<ListTile>(find.descendant(
              of: find.byType(SimpleDialog), matching: find.byType(ListTile)))
          .map((tile) => (tile.title! as Text).data)
          .toList();
      expect(titles, [
        hi.paletteSage,
        hi.paletteOcean,
        hi.paletteLavender,
        hi.paletteClay,
        hi.paletteSlate,
        hi.paletteAmber,
        hi.paletteForest,
        'होयसल',
        'रंगोली',
        'इलकल',
      ]);
      expect(titles, isNot(contains('Sage')));
    });
  });

  group('BellsSection — localized bell names', () {
    Directory? tmpDir;
    late AppState appState;
    final hi = lookupAppLocalizations(const Locale('hi'));
    final en = lookupAppLocalizations(const Locale('en'));

    Future<void> initWith(ConfigModel Function(String dir) build) async {
      final dir = tmpDir =
          Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(dir.path, initialConfig: build(dir.path));
    }

    Future<void> init(ConfigModel config) => initWith((_) => config);

    tearDown(() {
      tmpDir?.deleteSync(recursive: true);
      tmpDir = null;
    });

    group('bundled start bell', () {
      setUp(() =>
          init(ConfigModel(bellStart: const AudioSource.bundled('ghanta'))));

      testWidgets('current-value subtitle shows the translated name',
          (tester) async {
        await tester.pumpWidget(_localeWrap(
            appState, const BellsSection(), const Locale('hi')));
        await tester.pump();
        expect(find.text(hi.bellSoundGhanta), findsOneWidget);
        expect(find.text('Ghanta (Puja Bell)'), findsNothing);
      });

      testWidgets('picker lists every bundled sound by its translated name',
          (tester) async {
        await tester.pumpWidget(_localeWrap(
            appState, const BellsSection(), const Locale('hi')));
        await tester.pump();
        await tester.tap(find.byType(ListTile).first);
        await tester.pump();
        final dialog = find.byType(SimpleDialog);
        for (final key in AudioService.bundledSounds.keys) {
          expect(
              find.descendant(
                  of: dialog,
                  matching: find.text(localizedBellSoundName(hi, key))),
              findsOneWidget,
              reason: key);
          expect(
              find.descendant(
                  of: dialog,
                  matching: find.text(localizedBellSoundName(en, key))),
              findsNothing,
              reason: key);
        }
      });
    });

    group('no start bell', () {
      setUp(() => init(ConfigModel(bellStart: AudioSource.none)));

      testWidgets('"None" subtitle is translated', (tester) async {
        await tester.pumpWidget(_localeWrap(
            appState, const BellsSection(), const Locale('hi')));
        await tester.pump();
        expect(find.text(hi.settingsBellNone), findsOneWidget);
        expect(find.text('None'), findsNothing);
      });
    });

    group('custom start bell', () {
      setUp(() => initWith((dir) {
            final file = File('$dir/custom_audio/my-bell.mp3')
              ..createSync(recursive: true);
            return ConfigModel(bellStart: AudioSource.custom(file.path));
          }));

      testWidgets('"Custom file" subtitle is translated', (tester) async {
        await tester.pumpWidget(_localeWrap(
            appState, const BellsSection(), const Locale('hi')));
        await tester.pump();
        expect(find.text(hi.settingsBellCustomFile), findsOneWidget);
        expect(find.text('Custom file'), findsNothing);
      });
    });

    group('custom start bell whose file is gone (issue #220)', () {
      setUp(() => initWith((dir) => ConfigModel(
          bellStart: AudioSource.custom('$dir/custom_audio/gone.mp3'))));

      testWidgets('"File missing" subtitle is translated', (tester) async {
        await tester.pumpWidget(_localeWrap(
            appState, const BellsSection(), const Locale('hi')));
        await tester.pump();
        expect(find.text(hi.settingsAudioFileMissing), findsOneWidget);
        expect(find.text(hi.settingsBellCustomFile), findsNothing);
      });
    });
  });

  group('TimerSection — selected picker option icon color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(timerMode: TimerMode.countdown));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('selected mode icon uses the light theme primary color',
        (tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const TimerSection(), dark: false));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.timer));
      expect(icon.color, AppColors.primary);
    });

    testWidgets('selected mode icon adapts to the dark theme primary color',
        (tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const TimerSection(), dark: true));
      await tester.pump();
      await tester.tap(find.byType(ListTile).first);
      await tester.pump();
      final icon = tester.widget<Icon>(find.byIcon(Icons.timer));
      expect(icon.color, DarkAppColors.primary);
      expect(icon.color, isNot(AppColors.primary));
    });
  });

  group('TagsSection — chip delete icon color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(tags: ['calm']));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    testWidgets('uses the light theme hint color in light mode',
        (tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const TagsSection(), dark: false));
      await tester.pump();
      final chip = tester.widget<Chip>(find.widgetWithText(Chip, 'calm'));
      expect(chip.deleteIconColor, AppColors.textHint);
    });

    testWidgets('adapts to the dark theme hint color in dark mode',
        (tester) async {
      await tester
          .pumpWidget(_themedWrap(appState, const TagsSection(), dark: true));
      await tester.pump();
      final chip = tester.widget<Chip>(find.widgetWithText(Chip, 'calm'));
      expect(chip.deleteIconColor, DarkAppColors.textHint);
      expect(chip.deleteIconColor, isNot(AppColors.textHint));
    });
  });

  group('LanguagePickerOptions — selected icon and subtitle color', () {
    late Directory tmpDir;
    late AppState appState;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_settings_test_');
      appState = await _makeAndInit(tmpDir.path,
          initialConfig: ConfigModel(language: AppLanguage.hindi));
    });
    tearDown(() => tmpDir.deleteSync(recursive: true));

    Widget picker() => LanguagePickerOptions(onSelected: (_) {});

    testWidgets(
        'selected language icon and non-Latin subtitle use light theme colors',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, picker(), dark: false));
      await tester.pump();

      final icon = tester.widget<Icon>(find.descendant(
          of: find.widgetWithText(ListTile, 'हिंदी'),
          matching: find.byType(Icon)));
      expect(icon.color, AppColors.primary);

      final subtitle = tester.widget<Text>(find.text('Hindi'));
      expect(subtitle.style?.color, AppColors.textHint);
    });

    testWidgets(
        'selected language icon and non-Latin subtitle adapt to dark theme colors',
        (tester) async {
      await tester.pumpWidget(_themedWrap(appState, picker(), dark: true));
      await tester.pump();

      final icon = tester.widget<Icon>(find.descendant(
          of: find.widgetWithText(ListTile, 'हिंदी'),
          matching: find.byType(Icon)));
      expect(icon.color, DarkAppColors.primary);
      expect(icon.color, isNot(AppColors.primary));

      final subtitle = tester.widget<Text>(find.text('Hindi'));
      expect(subtitle.style?.color, DarkAppColors.textHint);
      expect(subtitle.style?.color, isNot(AppColors.textHint));
    });
  });
}
