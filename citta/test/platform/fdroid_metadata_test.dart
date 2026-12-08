import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'flutter_version_pin_test.dart'
    show newestBuildEntry, recipeList, recipeValue;

// Issue #116: fdroid/metadata/com.hkadekar.citta.yml is the fdroiddata
// metadata file for Citta, and scripts/fdroid-local-build.sh runs it through
// fdroidserver (readmeta, lint, build) before it goes to fdroiddata. These
// tests keep the file consistent with the repo and check the script's
// offline behavior. The build itself needs the network and an Android SDK,
// so it is a manual step (docs/fdroid-build.md).

// `flutter test` runs with citta/ as the working directory; fdroid/,
// scripts/, fastlane/ and docs/ live at the repo root.
const fdroidMetadataPath = '../fdroid/metadata/com.hkadekar.citta.yml';
const _fdroidDocPath = '../docs/fdroid-build.md';
const _licensePath = '../LICENSE';
const _enUsTitlePath = '../fastlane/metadata/android/en-US/title.txt';
const _pubspecPath = 'pubspec.yaml';
const _appGradlePath = 'android/app/build.gradle.kts';
final _scriptPath = File('../scripts/fdroid-local-build.sh').absolute.path;
final _repoRoot = Directory('..').absolute.uri.normalizePath().toFilePath();

/// `bash` from the test runner's PATH, as in flutter_version_pin_test.dart.
final String? _bash = () {
  if (Platform.isWindows) return null;
  final found = Process.runSync('sh', ['-c', 'command -v bash']);
  final path = (found.stdout as String).trim();
  return found.exitCode == 0 && path.isNotEmpty ? path : null;
}();

/// The value of the top-level `key:` of the metadata file, or null.
String? topValue(String metadata, String key) =>
    RegExp('^$key:[ \\t]*(\\S.*?)\\s*\$', multiLine: true)
        .firstMatch(metadata)
        ?.group(1);

/// The values of every `key:` line inside the `Builds:` list, in order.
List<String> buildValues(String metadata, String key) => [
      for (final m
          in RegExp('^\\s+-?\\s*$key:[ \\t]*(\\S.*?)\\s*\$', multiLine: true)
              .allMatches(metadata))
        m.group(1)!,
    ];

/// A YAML single-quoted scalar's value.
String _unquote(String yaml) {
  expect(yaml, matches(RegExp(r"^'.*'$")), reason: 'Repo must be quoted');
  return yaml.substring(1, yaml.length - 1).replaceAll("''", "'");
}

/// Environment that makes a run fail fast instead of cloning fdroiddata or
/// building, should a guard under test ever stop refusing.
const _offline = {
  'CITTA_FDROIDDATA_URL': 'file:///nonexistent/fdroiddata',
  'FDROID': 'false',
};

ProcessResult _runScript(List<String> args) =>
    Process.runSync(_bash!, [_scriptPath, ...args], environment: _offline);

ProcessResult _git(String dir, List<String> args) {
  final run = Process.runSync('git', [
    '-c', 'user.name=t', '-c', 'user.email=t@localhost', //
    '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null',
    ...args,
  ], workingDirectory: dir);
  if (run.exitCode != 0) throw StateError('git $args: ${run.stderr}');
  return run;
}

/// A throwaway git repo laid out like Citta's, holding a copy of the script,
/// a `citta/pubspec.yaml` at version 1.2.3+7 (unless [pubspec] is false) and
/// [metadata] as the committed metadata file.
Directory _fakeRepo(String metadata,
    {String prefix = 'citta_fdroid_local_', bool pubspec = true}) {
  final dir = Directory.systemTemp.createTempSync(prefix);
  Directory('${dir.path}/scripts').createSync();
  File(_scriptPath).copySync('${dir.path}/scripts/fdroid-local-build.sh');
  if (pubspec) {
    File('${dir.path}/citta/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: citta\nversion: 1.2.3+7\n');
  }
  File('${dir.path}/fdroid/metadata/com.hkadekar.citta.yml')
    ..createSync(recursive: true)
    ..writeAsStringSync(metadata);
  _git(dir.path, ['init', '-q']);
  _git(dir.path, ['add', '.']);
  _git(dir.path, ['commit', '-q', '-m', 'init']);
  return dir;
}

void _writeExecutable(String path, String body) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(body);
  final chmod = Process.runSync('chmod', ['+x', path]);
  if (chmod.exitCode != 0) throw StateError('chmod: ${chmod.stderr}');
}

/// Runs the script's whole build flow offline, in [repo], against a local
/// fake fdroiddata, a fake Android SDK and a fake `fdroid` that logs each
/// call, and the metadata file it sees, to `<sandbox>/fdroid.log`. The fake
/// `fdroid build` leaves an APK only when [buildMakesApk] is true. mise is
/// kept off PATH, so the Java on PATH is used.
({ProcessResult run, String log}) _buildIn(Directory repo, Directory sandbox,
    {bool buildMakesApk = true}) {
  final data = Directory('${sandbox.path}/fdroiddata-src')..createSync();
  File('${data.path}/config/categories.yml')
    ..createSync(recursive: true)
    ..writeAsStringSync('Meditation:\n  name: Meditation\n');
  File('${data.path}/srclibs/flutter.yml')
    ..createSync(recursive: true)
    ..writeAsStringSync('RepoType: git\n');
  _git(data.path, ['init', '-q']);
  _git(data.path, ['add', '.']);
  _git(data.path, ['commit', '-q', '-m', 'data']);

  final sdk = '${sandbox.path}/sdk';
  _writeExecutable('$sdk/build-tools/35.0.0/apksigner', '#!/bin/sh\n');
  _writeExecutable('$sdk/build-tools/35.0.0/zipalign', '#!/bin/sh\n');
  // A newer, partial build-tools without aapt2 or zipalign must be passed
  // over, or the script would only fail after the long build.
  _writeExecutable('$sdk/build-tools/36.0.0/apksigner', '#!/bin/sh\n');
  _writeExecutable('$sdk/build-tools/35.0.0/aapt2',
      "#!/bin/sh\necho \"package: name='com.hkadekar.citta'\"\n");

  final log = '${sandbox.path}/fdroid.log';
  final fake = '${sandbox.path}/bin/fdroid';
  _writeExecutable(
      fake,
      '#!/bin/sh\n'
      'echo "fdroid \$*" >> "$log"\n'
      "sed 's/^/  | /' metadata/com.hkadekar.citta.yml >> \"$log\"\n"
      'if [ "\$1" = build ] && [ "\$FAKE_FDROID_APK" = 1 ]; then\n'
      "  code=\$(sed -n 's/^CurrentVersionCode: //p' "
      'metadata/com.hkadekar.citta.yml)\n'
      '  mkdir -p unsigned && echo apk > "unsigned/com.hkadekar.citta_\$code.apk"\n'
      'fi\n');

  // PATH holds only the tools the script needs, so a mise installed in
  // /usr/bin can't step in (the fake repo pins no Java).
  final bin = Directory('${sandbox.path}/tools')..createSync();
  for (final tool in [
    'git', 'awk', 'sed', 'head', 'cat', 'mkdir', 'rm', 'cp', 'cut', //
    'sort', 'tail', 'dirname', 'mktemp', 'chmod', 'sh', 'env',
  ]) {
    final found = Process.runSync('sh', ['-c', 'command -v $tool']);
    final path = (found.stdout as String).trim();
    if (found.exitCode == 0 && path.startsWith('/')) {
      Link('${bin.path}/$tool').createSync(path);
    }
  }

  final run = Process.runSync(
    _bash!,
    [
      '${repo.path}/scripts/fdroid-local-build.sh',
      '--workdir',
      '${sandbox.path}/work',
    ],
    environment: {
      'PATH': bin.path,
      'HOME': sandbox.path,
      'ANDROID_HOME': sdk,
      'FDROID': fake,
      'CITTA_FDROIDDATA_URL': 'file://${data.path}',
      'FAKE_FDROID_APK': buildMakesApk ? '1' : '0',
      'GIT_CONFIG_GLOBAL': '/dev/null',
    },
    includeParentEnvironment: false,
  );
  final logFile = File(log);
  return (
    run: run,
    log: logFile.existsSync() ? logFile.readAsStringSync() : '',
  );
}

/// The metadata the fake `fdroid` saw on each call, keyed by its arguments.
Map<String, String> _fdroidCalls(String log) {
  final calls = <String, String>{};
  String? current;
  for (final line in log.split('\n')) {
    if (line.startsWith('fdroid ')) {
      current = line.substring('fdroid '.length);
      calls[current] = '';
    } else if (current != null && line.startsWith('  | ')) {
      calls[current] = '${calls[current]}${line.substring(4)}\n';
    }
  }
  return calls;
}

ProcessResult _emitIn(Directory repo) => Process.runSync(
    _bash!, ['${repo.path}/scripts/fdroid-local-build.sh', '--emit-metadata']);

void main() {
  late String metadata;
  setUp(() => metadata = File(fdroidMetadataPath).readAsStringSync());

  group('fdroid/metadata/com.hkadekar.citta.yml', () {
    test('has every field fdroiddata expects of a new app', () {
      for (final key in [
        'Categories',
        'License',
        'SourceCode',
        'IssueTracker',
        'RepoType',
        'Repo',
        'Builds',
        'AutoUpdateMode',
        'UpdateCheckMode',
        'UpdateCheckData',
        'CurrentVersion',
        'CurrentVersionCode',
      ]) {
        expect(RegExp('^$key:', multiLine: true).hasMatch(metadata), isTrue,
            reason: 'missing $key');
      }
      expect(recipeList(metadata, 'Categories'), isNotEmpty);
    });

    test('declares the license the repo ships', () {
      expect(File(_licensePath).readAsLinesSync().first.trim(), 'MIT License');
      expect(topValue(metadata, 'License'), 'MIT');
    });

    test('names the app as the en-US store listing does', () {
      expect(topValue(metadata, 'AutoName'),
          File(_enUsTitlePath).readAsStringSync().trim());
    });

    test('points at this repository', () {
      expect(topValue(metadata, 'RepoType'), 'git');
      expect(topValue(metadata, 'Repo'),
          'https://github.com/harsha-kadekar/citta.git');
      expect(topValue(metadata, 'SourceCode'),
          'https://github.com/harsha-kadekar/citta');
      expect(topValue(metadata, 'IssueTracker'),
          'https://github.com/harsha-kadekar/citta/issues');
    });

    test('CurrentVersion is the newest build entry', () {
      final newest = newestBuildEntry(metadata);
      expect(topValue(metadata, 'CurrentVersion'),
          recipeValue(newest, 'versionName'));
      expect(topValue(metadata, 'CurrentVersionCode'),
          recipeValue(newest, 'versionCode'));
    });

    test('builds a release tag, never a branch', () {
      for (final commit in buildValues(metadata, 'commit')) {
        expect(commit, matches(RegExp(r'^v\d+\.\d+\.\d+$')));
      }
    });

    test('builds an unsigned release APK where flutter puts it', () {
      final entry = newestBuildEntry(metadata);
      expect(recipeValue(entry, 'subdir'), 'citta');
      expect(recipeValue(entry, 'output'),
          'build/app/outputs/flutter-apk/app-release.apk');
      final build = recipeList(entry, 'build');
      final apk = build.indexWhere(
          (c) => c.startsWith(r'$$flutter$$/bin/flutter build apk --release'));
      expect(apk, isNonNegative);
      expect(build.indexOf('export CITTA_ALLOW_UNSIGNED=1'),
          allOf(isNonNegative, lessThan(apk)),
          reason: 'without the bypass the Gradle guard (#112) fails the build');
    });

    // fdroidserver deletes the signingConfigs block from build.gradle.kts
    // before it builds (seen in #116's local build). A buildType that still
    // named the release config unconditionally would then fail to configure.
    test('Gradle names the release signing config only with key.properties',
        () {
      final lines =
          File(_appGradlePath).readAsLinesSync().map((l) => l.trim()).toList();
      final uses = [
        for (var i = 0; i < lines.length; i++)
          if (lines[i].contains('signingConfigs.getByName(')) i,
      ];
      expect(uses, isNotEmpty);
      for (final i in uses) {
        expect(lines[i - 1], contains('if (keyPropertiesFile.exists())'),
            reason: 'line ${i + 1} must sit inside the key.properties check');
      }
    });

    test('is the only copy of the recipe', () {
      final doc = File(_fdroidDocPath).readAsStringSync();
      expect(doc, contains('../fdroid/metadata/com.hkadekar.citta.yml'));
      expect(doc, isNot(contains('fdroid-recipe:start')));
      expect(doc, isNot(contains(r'$$flutter$$/bin/flutter build apk')),
          reason: 'a second copy of the recipe drifts from the real one');
    });
  });

  group('scripts/fdroid-local-build.sh', skip: _bash == null, () {
    test('--help prints usage and succeeds', () {
      final run = _runScript(['--help']);
      expect(run.exitCode, 0, reason: run.stderr as String);
      expect(run.stdout as String, contains('Usage:'));
    });

    test('rejects an unknown option', () {
      final run = _runScript(['--bogus']);
      expect(run.exitCode, 2);
      expect(run.stderr as String, contains('--bogus'));
    });

    test('refuses a work dir inside the repository', () {
      for (final dir in [_repoRoot, '${_repoRoot}citta/build/fdroid']) {
        final run = _runScript(['--workdir', dir]);
        expect(run.exitCode, 2, reason: dir);
        expect(run.stderr as String, contains('outside the repository'),
            reason: dir);
      }
    });

    test('from a linked worktree, refuses a work dir in the main checkout',
        () {
      final main = _fakeRepo(metadata);
      final linked = '${main.path}-linked';
      addTearDown(() {
        main.deleteSync(recursive: true);
        final dir = Directory(linked);
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      _git(main.path, ['worktree', 'add', '-q', linked]);

      final run = Process.runSync(_bash!, [
        '$linked/scripts/fdroid-local-build.sh',
        '--workdir',
        '${main.path}/fdroid-work',
      ], environment: _offline);
      expect(run.exitCode, 2, reason: run.stderr as String);
      expect(run.stderr as String, contains('outside the repository'));
    });

    test('refuses a commit no branch or tag contains', () {
      final repo = _fakeRepo(metadata);
      addTearDown(() {
        repo.deleteSync(recursive: true);
        final work = Directory('${repo.path}-work');
        if (work.existsSync()) work.deleteSync(recursive: true);
      });
      _git(repo.path, ['commit', '-q', '--allow-empty', '-m', 'dangling']);
      final dangling =
          (_git(repo.path, ['rev-parse', 'HEAD']).stdout as String).trim();
      _git(repo.path, ['reset', '-q', '--hard', 'HEAD~1']);

      // Unreachable, then held only by a remote-tracking branch: a clone of
      // the checkout gets neither.
      for (final remoteOnly in [false, true]) {
        if (remoteOnly) {
          _git(repo.path, ['update-ref', 'refs/remotes/origin/x', dangling]);
        }
        final run = Process.runSync(_bash!, [
          '${repo.path}/scripts/fdroid-local-build.sh',
          '--ref',
          dangling,
          '--workdir',
          '${repo.path}-work',
        ], environment: _offline);
        expect(run.exitCode, 2, reason: '$remoteOnly: ${run.stderr}');
        expect(run.stderr as String, contains('on no branch or tag'));
      }
    });

    test('never touches the real signing key', () {
      final script = File(_scriptPath).readAsStringSync();
      expect(script, isNot(contains('key.properties')));
      expect(script, isNot(contains('KEYSTORE_PASSWORD')));
    });

    group('build flow (fake fdroid, offline)', () {
      late Directory repo;
      late Directory sandbox;
      setUp(() {
        repo = _fakeRepo(metadata);
        sandbox = Directory.systemTemp.createTempSync('citta_fdroid_sandbox_');
      });
      tearDown(() {
        repo.deleteSync(recursive: true);
        sandbox.deleteSync(recursive: true);
      });

      test('lints the committed file, then builds it pointed at the ref', () {
        final result = _buildIn(repo, sandbox);
        expect(result.run.exitCode, 0,
            reason: '${result.run.stdout}\n${result.run.stderr}');

        final calls = _fdroidCalls(result.log);
        expect(calls.keys, [
          'readmeta',
          'lint com.hkadekar.citta',
          'build -v -l --no-tarball com.hkadekar.citta',
        ]);
        expect(calls['lint com.hkadekar.citta']!.trim(), metadata.trim(),
            reason: 'lint must see the file exactly as committed');
        final head =
            (_git(repo.path, ['rev-parse', 'HEAD']).stdout as String).trim();
        expect(
            buildValues(
                calls['build -v -l --no-tarball com.hkadekar.citta']!, 'commit'),
            [head]);
        expect(result.run.stdout as String,
            contains('unsigned/com.hkadekar.citta_7.apk'));
      });

      test("fails rather than report an earlier run's APK", () {
        File('${sandbox.path}/work/env/unsigned/com.hkadekar.citta_7.apk')
          ..createSync(recursive: true)
          ..writeAsStringSync('stale');

        final result = _buildIn(repo, sandbox, buildMakesApk: false);
        expect(result.run.exitCode, 1,
            reason: '${result.run.stdout}\n${result.run.stderr}');
        expect(result.run.stderr as String, contains('left no'));
      });
    });

    group('--emit-metadata', () {
      late String pubspecVersion;
      late String head;
      setUp(() {
        // The script reads the ref's committed pubspec, not the working
        // tree's (which may hold an uncommitted version bump).
        final committed = Process.runSync(
            'git', ['show', 'HEAD:citta/$_pubspecPath']).stdout as String;
        pubspecVersion = RegExp(r'^version:\s*(\S+)', multiLine: true)
            .firstMatch(committed)!
            .group(1)!;
        head = (Process.runSync('git', ['rev-parse', 'HEAD']).stdout as String)
            .trim();
      });

      test('builds the given commit from the local checkout', () {
        final run = _runScript(['--emit-metadata', '--ref', 'HEAD']);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;

        final repo = _unquote(topValue(out, 'Repo')!);
        expect(Directory(repo).resolveSymbolicLinksSync(),
            Directory(_repoRoot).resolveSymbolicLinksSync());
        expect(buildValues(out, 'commit'), [head]);
      });

      test('takes the version from the commit\'s pubspec.yaml', () {
        final run = _runScript(['--emit-metadata', '--ref', 'HEAD']);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;
        final [name, code] = pubspecVersion.split('+');

        expect(buildValues(out, 'versionName'), [name]);
        expect(buildValues(out, 'versionCode'), [code]);
        expect(topValue(out, 'CurrentVersion'), name);
        expect(topValue(out, 'CurrentVersionCode'), code);
      });

      test('keeps the recipe itself unchanged', () {
        final run = _runScript(['--emit-metadata']);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;
        for (final key in ['srclibs', 'prebuild', 'scandelete', 'build']) {
          expect(recipeList(out, key), recipeList(metadata, key), reason: key);
        }
        expect(recipeValue(out, 'subdir'), recipeValue(metadata, 'subdir'));
        expect(recipeValue(out, 'output'), recipeValue(metadata, 'output'));
      });

      // Issue #111: with Binaries set, `fdroid build` downloads the release
      // APK of that version and fails unless its own build matches it. A
      // local build runs at other paths (and often at an unreleased ref), so
      // it can never match: the local metadata leaves Binaries out.
      test('leaves out Binaries, which a local build cannot match', () {
        final repo = _fakeRepo(metadata);
        addTearDown(() => repo.deleteSync(recursive: true));
        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;
        expect(topValue(metadata, 'Binaries'), isNotNull);
        expect(topValue(out, 'Binaries'), isNull);
        expect(topValue(out, 'AllowedAPKSigningKeys'),
            topValue(metadata, 'AllowedAPKSigningKeys'));
      });

      test('uses the recipe committed at the ref, not the working tree', () {
        final repo = _fakeRepo(metadata);
        addTearDown(() => repo.deleteSync(recursive: true));
        File('${repo.path}/fdroid/metadata/com.hkadekar.citta.yml')
            .writeAsStringSync(metadata.replaceFirst(
                'export CITTA_ALLOW_UNSIGNED=1', 'echo uncommitted'));

        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        expect(recipeList(run.stdout as String, 'build'),
            recipeList(metadata, 'build'));
      });

      test('points only the newest build entry at the ref', () {
        const older = '  - versionName: 0.4.0\n'
            '    versionCode: 5\n'
            '    commit: v0.4.0\n'
            '    subdir: citta\n';
        final twoEntries = metadata.replaceFirst('Builds:\n', 'Builds:\n$older');
        final repo = _fakeRepo(twoEntries);
        addTearDown(() => repo.deleteSync(recursive: true));

        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;
        final head = (_git(repo.path, ['rev-parse', 'HEAD']).stdout as String)
            .trim();
        expect(buildValues(out, 'versionName'), ['0.4.0', '1.2.3']);
        expect(buildValues(out, 'versionCode'), ['5', '7']);
        expect(buildValues(out, 'commit'), ['v0.4.0', head]);
      });

      test('keeps a checkout path with " #" or ": " in it whole', () {
        final repo = _fakeRepo(metadata, prefix: "citta #1: it's_");
        addTearDown(() => repo.deleteSync(recursive: true));

        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final repoLine = RegExp(r'^Repo: (.*)$', multiLine: true)
            .firstMatch(run.stdout as String)!
            .group(1)!;
        expect(Directory(_unquote(repoLine)).resolveSymbolicLinksSync(),
            repo.resolveSymbolicLinksSync());
      });

      test('skips a disabled newest entry, as fdroid build -l does', () {
        const disabled = '  - versionName: 9.9.9\n'
            '    versionCode: 99\n'
            '    commit: v9.9.9\n'
            '    disable: broken\n';
        final withDisabled = metadata.replaceFirst(
            '\nAutoUpdateMode:', '$disabled\nAutoUpdateMode:');
        final repo = _fakeRepo(withDisabled);
        addTearDown(() => repo.deleteSync(recursive: true));

        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final out = run.stdout as String;
        final head = (_git(repo.path, ['rev-parse', 'HEAD']).stdout as String)
            .trim();
        expect(buildValues(out, 'versionName'), ['1.2.3', '9.9.9']);
        expect(buildValues(out, 'versionCode'), ['7', '99']);
        expect(buildValues(out, 'commit'), [head, 'v9.9.9']);
      });

      test('keeps backslashes in the checkout path', () {
        final repo = _fakeRepo(metadata, prefix: r'citta\new\t_');
        addTearDown(() => repo.deleteSync(recursive: true));

        final run = _emitIn(repo);
        expect(run.exitCode, 0, reason: run.stderr as String);
        final repoLine = RegExp(r'^Repo: (.*)$', multiLine: true)
            .firstMatch(run.stdout as String)!
            .group(1)!;
        expect(Directory(_unquote(repoLine)).resolveSymbolicLinksSync(),
            repo.resolveSymbolicLinksSync());
      });

      test('fails with its own message on a ref without a pubspec', () {
        final repo = _fakeRepo(metadata, pubspec: false);
        addTearDown(() => repo.deleteSync(recursive: true));

        final run = _emitIn(repo);
        expect(run.exitCode, 1);
        expect(run.stderr as String, contains('has no citta/pubspec.yaml'));
      });

      test('fails on a ref that is not a commit', () {
        final run =
            _runScript(['--emit-metadata', '--ref', 'no-such-ref-116']);
        expect(run.exitCode, 2);
        expect(run.stderr as String, contains('no-such-ref-116'));
      });
    });
  });
}
