import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/audio_source.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/services/custom_audio_store.dart';

// Issue #220: a custom bell or background music used to be played from
// file_picker's copy in the app's cache, so clearing the cache silenced it.
void main() {
  late Directory tmpDir;
  late Directory pickedDir;
  late CustomAudioStore store;

  setUp(() {
    tmpDir = Directory.systemTemp.createTempSync('citta_custom_audio_test_');
    pickedDir = Directory('${tmpDir.path}/cache/file_picker')
      ..createSync(recursive: true);
    store = CustomAudioStore(() async => '${tmpDir.path}/files');
  });

  tearDown(() => tmpDir.deleteSync(recursive: true));

  File picked(String name, [List<int> bytes = const [1, 2, 3]]) =>
      File('${pickedDir.path}/$name')..writeAsBytesSync(bytes);

  List<String> storedFiles() {
    final dir = Directory('${tmpDir.path}/files/custom_audio');
    if (!dir.existsSync()) return [];
    return dir.listSync().map((e) => e.path).toList()..sort();
  }

  group('importPicked', () {
    test('copies the picked file into the app files dir', () async {
      final source = picked('bell.mp3', [9, 8, 7]);

      final result = await store.importPicked(source.path);

      expect(result.isCustom, isTrue);
      expect(result.path, isNot(source.path));
      expect(result.path, startsWith('${tmpDir.path}/files/custom_audio/'));
      expect(File(result.path!).readAsBytesSync(), [9, 8, 7]);
    });

    test('the copy survives deleting the picked file (cache cleared)',
        () async {
      final source = picked('bell.mp3');
      final result = await store.importPicked(source.path);

      pickedDir.deleteSync(recursive: true);

      expect(File(result.path!).existsSync(), isTrue);
      expect(isCustomAudioMissing(result), isFalse);
    });

    test('two picks of files with the same name get separate copies',
        () async {
      final a = await store.importPicked(picked('bell.mp3', [1]).path);
      final b = await store.importPicked(picked('bell.mp3', [2]).path);

      expect(a.path, isNot(b.path));
      expect(File(a.path!).readAsBytesSync(), [1]);
      expect(File(b.path!).readAsBytesSync(), [2]);
    });

    test('a very long file name still imports, kept under 255 bytes',
        () async {
      final source = picked('${'x' * 240}.mp3');

      final result = await store.importPicked(source.path);

      final name = result.path!.split('/').last;
      expect(name.length, lessThanOrEqualTo(255));
      expect(name, endsWith('.mp3'));
      expect(File(result.path!).existsSync(), isTrue);
    });

    test('works after an earlier lookup of the folder failed', () async {
      var calls = 0;
      final flaky = CustomAudioStore(() async {
        if (calls++ == 0) throw const FileSystemException('lookup failed');
        return '${tmpDir.path}/files';
      });
      final source = picked('bell.mp3');

      await expectLater(flaky.importPicked(source.path), throwsException);
      final result = await flaky.importPicked(source.path);

      expect(File(result.path!).existsSync(), isTrue);
    });

    test('throws when the picked file is gone', () async {
      await expectLater(
        store.importPicked('${pickedDir.path}/missing.mp3'),
        throwsA(isA<FileSystemException>()),
      );
      expect(storedFiles(), isEmpty);
    });
  });

  group('prune', () {
    test('picking another file removes the old copy', () async {
      final first = await store.importPicked(picked('a.mp3').path);
      await store.prune(ConfigModel(bellEnd: first));
      final second = await store.importPicked(picked('b.mp3').path);

      await store.prune(ConfigModel(bellEnd: second));

      expect(storedFiles(), [second.path]);
    });

    test('choosing a built-in bell or None removes the copy', () async {
      final copy = await store.importPicked(picked('a.mp3').path);
      await store.prune(ConfigModel(bellStart: copy));

      await store.prune(ConfigModel(bellStart: AudioSource.none));

      expect(storedFiles(), isEmpty);
    });

    test('a copy used by two bells is kept until neither uses it', () async {
      final copy = await store.importPicked(picked('a.mp3').path);
      await store.prune(ConfigModel(bellStart: copy, bellEnd: copy));

      await store.prune(ConfigModel(bellEnd: copy));
      expect(storedFiles(), [copy.path]);

      await store.prune(ConfigModel());
      expect(storedFiles(), isEmpty);
    });

    test('removing the background music removes its copy', () async {
      final copy = await store.importPicked(picked('m.mp3').path);
      await store.prune(ConfigModel(backgroundMusic: copy));
      expect(storedFiles(), [copy.path]);

      await store.prune(ConfigModel());

      expect(storedFiles(), isEmpty);
    });

    test('keeps a copy that is not saved in the config yet', () async {
      final copy = await store.importPicked(picked('a.mp3').path);

      // A prune from elsewhere lands between the copy and the config save.
      await store.prune(ConfigModel());

      expect(storedFiles(), [copy.path]);
    });

    test('overlapping prunes keep a copy the newer config uses', () async {
      final copy = await store.importPicked(picked('a.mp3').path);

      // An older prune is still listing the folder when the config that
      // uses the copy is saved and a second prune starts.
      final older = store.prune(ConfigModel());
      final newer = store.prune(ConfigModel(bellEnd: copy));
      await Future.wait([older, newer]);

      expect(storedFiles(), [copy.path]);
    });

    test('a pending copy is pruned once a saved config has replaced it',
        () async {
      final copy = await store.importPicked(picked('a.mp3').path);
      await store.prune(ConfigModel(bellEnd: copy));

      await store.prune(ConfigModel());

      expect(storedFiles(), isEmpty);
    });

    test('a fresh store (next start) prunes orphans', () async {
      await store.importPicked(picked('a.mp3').path);

      await CustomAudioStore(() async => '${tmpDir.path}/files')
          .prune(ConfigModel());

      expect(storedFiles(), isEmpty);
    });

    test('does nothing when the folder does not exist', () async {
      await store.prune(ConfigModel());
      expect(storedFiles(), isEmpty);
    });
  });

  group('adoptExternalFiles (moving 0.4.1 cache paths)', () {
    test('copies a custom file outside the store and rewrites every use',
        () async {
      final legacy = picked('bell.mp3', [4, 5]);
      final config = ConfigModel(
        bellStart: AudioSource.custom(legacy.path),
        bellEnd: AudioSource.custom(legacy.path),
        backgroundMusic: AudioSource.custom(legacy.path),
      );

      final adopted = await store.adoptExternalFiles(config);

      final newPath = adopted.bellStart.path!;
      expect(newPath, startsWith('${tmpDir.path}/files/custom_audio/'));
      expect(adopted.bellEnd.path, newPath);
      expect(adopted.backgroundMusic!.path, newPath);
      expect(File(newPath).readAsBytesSync(), [4, 5]);
      expect(storedFiles(), [newPath]);
    });

    test('leaves a missing legacy file and built-in bells unchanged',
        () async {
      final config = ConfigModel(
        bellStart: AudioSource.custom('${pickedDir.path}/gone.mp3'),
      );

      final adopted = await store.adoptExternalFiles(config);

      expect(adopted, config);
      expect(storedFiles(), isEmpty);
    });

    test('leaves a file already in the store unchanged', () async {
      final copy = await store.importPicked(picked('a.mp3').path);
      final config = ConfigModel(bellInterval: copy);

      expect(await store.adoptExternalFiles(config), config);
      expect(storedFiles(), [copy.path]);
    });
  });

  group('isCustomAudioMissing', () {
    test('is false for built-in bells and None', () {
      expect(isCustomAudioMissing(const AudioSource.bundled('ghanta')), isFalse);
      expect(isCustomAudioMissing(AudioSource.none), isFalse);
    });

    test('is true for a custom file that is gone', () {
      expect(
        isCustomAudioMissing(AudioSource.custom('${pickedDir.path}/gone.mp3')),
        isTrue,
      );
    });

    test('is false for a custom file that exists', () {
      expect(
        isCustomAudioMissing(AudioSource.custom(picked('a.mp3').path)),
        isFalse,
      );
    });
  });
}
