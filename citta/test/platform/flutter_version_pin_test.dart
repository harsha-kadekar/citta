import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #153: CI pins Flutter in .github/workflows/ci.yml, and citta/mise.toml
// pins it for local runs and agents. These tests keep the two in sync, and
// check that scripts/flutter-pinned.sh (which the flutter-test,
// flutter-analyze and flutter-build skills use) refuses to run any other
// Flutter version.

// `flutter test` runs with citta/ as the working directory; scripts/,
// .github/ and .claude/ live at the repo root.
const _miseTomlPath = 'mise.toml';
const _workflowsDir = '../.github/workflows';
final _scriptPath = File('../scripts/flutter-pinned.sh').absolute.path;
const _skillPaths = [
  '../.claude/skills/flutter-test/SKILL.md',
  '../.claude/skills/flutter-analyze/SKILL.md',
  '../.claude/skills/flutter-build/SKILL.md',
];

final _tomlTable = RegExp(r'^\s*\[([^\]]*)\]');
final _miseFlutterLine = RegExp(r'^\s*flutter\s*=\s*"([^"]+)"');
final _yamlListItem = RegExp(r'^\s*- ');
final _ciFlutterAction =
    RegExp(r'''^\s*-?\s*uses:\s*["']?subosito/flutter-action@''');
final _ciFlutterVersion =
    RegExp(r'''^\s*flutter-version:\s*["']?([^"'\s#]+)''', multiLine: true);

/// The Flutter version the `[tools]` table of `citta/mise.toml` pins, without
/// mise's optional `-stable` channel suffix, or null if it pins none. Mirrors
/// the parsing in scripts/flutter-pinned.sh.
String? miseFlutterPin(String miseToml) {
  String? table;
  for (final line in miseToml.split('\n')) {
    final header = _tomlTable.firstMatch(line);
    if (header != null) {
      table = header.group(1)!.trim();
      continue;
    }
    final pin = _miseFlutterLine.firstMatch(line)?.group(1);
    if (table == 'tools' && pin != null) {
      return pin.endsWith('-stable')
          ? pin.substring(0, pin.length - '-stable'.length)
          : pin;
    }
  }
  return null;
}

/// The `flutter-version` of each subosito/flutter-action step in a GitHub
/// Actions workflow, in order, or null for a step that sets none. Each
/// version is read from its own step, so a `flutter-version` input on some
/// other action can't stand in for an unpinned Flutter step.
List<String?> ciFlutterActionVersions(String workflow) {
  final steps = <List<String>>[];
  int? stepIndent; // indentation of the open step's `- `, if any
  for (final line in workflow.split('\n')) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    final indent = line.length - line.trimLeft().length;
    // A line at or left of the step's dash ends it; deeper lines (with:
    // inputs, nested lists, run: scripts) belong to it.
    if (stepIndent != null && indent <= stepIndent) stepIndent = null;
    if (stepIndent == null) {
      if (!_yamlListItem.hasMatch(line)) continue;
      stepIndent = indent;
      steps.add([]);
    }
    steps.last.add(line);
  }
  return [
    for (final step in steps)
      if (step.any(_ciFlutterAction.hasMatch))
        _ciFlutterVersion.firstMatch(step.join('\n'))?.group(1),
  ];
}

/// CI versions that differ from [pin], with null for an unpinned step.
List<String?> mismatches(String pin, List<String?> ciVersions) =>
    ciVersions.where((v) => v != pin).toList();

/// `bash` from the test runner's PATH, so the wrapper runs under the same
/// shell a developer's would even where /bin/bash doesn't exist.
final String? _bash = () {
  if (Platform.isWindows) return null;
  final found = Process.runSync('sh', ['-c', 'command -v bash']);
  final path = (found.stdout as String).trim();
  return found.exitCode == 0 && path.isNotEmpty ? path : null;
}();

/// A throwaway repo laid out like Citta's, holding a copy of the wrapper
/// script, a fake `mise` and a fake `flutter`.
class _Repo {
  _Repo() : dir = Directory.systemTemp.createTempSync('citta_flutter_pin_') {
    Directory('${dir.path}/scripts').createSync();
    Directory(appDir).createSync();
    Directory(bin).createSync();
    File(_scriptPath).copySync(script);
  }

  final Directory dir;

  String get script => '${dir.path}/scripts/flutter-pinned.sh';
  String get appDir => '${dir.path}/citta';
  String get bin => '${dir.path}/bin';
  String get miseLog => '${dir.path}/mise.log';
  String get flutterLog => '${dir.path}/flutter.log';
  String get flutterEnv => '${dir.path}/flutter.env';

  void writeMiseToml(String contents) =>
      File('$appDir/mise.toml').writeAsStringSync(contents);

  void _writeExecutable(String path, String contents) {
    File(path).writeAsStringSync(contents);
    Process.runSync('chmod', ['+x', path]);
  }

  /// Installs a fake `mise` on [bin] whose `mise which flutter` logs its
  /// working directory and points at a fake `flutter`, or fails when
  /// [whichFails], printing a warning on stderr first when [warns]. The fake `flutter` answers `--version --machine` with
  /// [reportedVersion]; any other call is logged (with the working
  /// directory) and exits with [exitCode].
  void installFakeMise({
    required String reportedVersion,
    int exitCode = 0,
    bool whichFails = false,
    bool warns = false,
    bool versionFails = false,
    bool javaMissing = false,
  }) {
    final flutter = '${dir.path}/fake-sdk/flutter';
    Directory('${dir.path}/fake-sdk').createSync();
    _writeExecutable('$bin/mise', '''#!/bin/sh
echo "\$PWD|\$*" >> "$miseLog"
${warns ? 'echo "mise WARN a notice on stderr" >&2' : ''}
if [ "\$*" = "which flutter" ]; then
  ${whichFails ? 'echo "mise ERROR flutter@x is not installed" >&2; exit 1' : 'echo "$flutter"'}
  exit 0
fi
if [ "\$*" = "which java" ]; then
  ${javaMissing ? 'echo "mise ERROR java@17 is not installed" >&2; exit 1' : 'echo /fake/java'}
  exit 0
fi
if [ "\$*" = "env -s bash" ]; then
  echo "export CITTA_FAKE_ENV='from mise'"
  exit 0
fi
exit 99
''');
    _writeExecutable(flutter, '''#!/bin/sh
if [ "\$*" = "--version --machine" ]; then
  ${versionFails ? 'echo "flutter: broken SDK cache" >&2; exit 1' : ''}
  printf '{\\n  "frameworkVersion": "$reportedVersion",\\n  "channel": "stable"\\n}\\n'
  exit 0
fi
echo "\$PWD|\$*" >> "$flutterLog"
echo "\${CITTA_FAKE_ENV:-}" > "$flutterEnv"
exit $exitCode
''');
  }

  /// Runs the wrapper from [cwd] (the repo root by default) with only [bin]
  /// on PATH, so no real mise is found.
  ProcessResult run(List<String> args,
          {String? cwd,
          String? scriptPath,
          Map<String, String> env = const {}}) =>
      Process.runSync(
        _bash!,
        [scriptPath ?? script, ...args],
        workingDirectory: cwd ?? dir.path,
        environment: {'PATH': bin, 'HOME': dir.path, ...env},
        includeParentEnvironment: false,
      );

  static String _read(String path) =>
      File(path).existsSync() ? File(path).readAsStringSync().trim() : '';

  String get miseCalls => _read(miseLog);
  String get flutterCalls => _read(flutterLog);

  /// What `mise env` exported, as the fake `flutter` saw it.
  String get flutterSawEnv => _read(flutterEnv);

  /// [path] with symlinks resolved, to compare against a logged `$PWD`.
  static String real(String path) => Directory(path).resolveSymbolicLinksSync();

  void delete() => dir.deleteSync(recursive: true);
}

void main() {
  group('pin parsing', () {
    test('reads the flutter pin from a mise.toml', () {
      expect(miseFlutterPin('[tools]\njava = "17"\nflutter = "3.44.5"\n'),
          '3.44.5');
      expect(miseFlutterPin('[tools]\njava = "17"\n'), isNull);
    });

    test('ignores flutter keys outside the [tools] table', () {
      expect(
          miseFlutterPin(
              '[env]\nflutter = "/opt/x"\n[tools]\nflutter = "3.44.5"\n'),
          '3.44.5');
      expect(miseFlutterPin('[env]\nflutter = "/opt/x"\n'), isNull);
    });

    test('accepts a [tools] header with spaces inside the brackets', () {
      expect(miseFlutterPin('[ tools ]\nflutter = "3.44.5"\n'), '3.44.5');
    });

    test('drops mise\'s -stable channel suffix', () {
      expect(miseFlutterPin('[tools]\nflutter = "3.44.5-stable"\n'), '3.44.5');
    });

    test('reports every CI flutter-version that differs from the pin', () {
      const workflow = '''
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: 3.44.5
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.50.1"
''';
      final versions = ciFlutterActionVersions(workflow);
      expect(versions, ['3.44.5', '3.50.1']);
      expect(mismatches('3.44.5', versions), ['3.50.1']);
    });

    test('reports a flutter-action step with no version as unpinned', () {
      const workflow = '''
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - uses: 'subosito/flutter-action@v2'
      - uses: some/other-action@v1
        with:
          flutter-version: 3.44.5
''';
      expect(ciFlutterActionVersions(workflow), [null, null]);
      expect(mismatches('3.44.5', ciFlutterActionVersions(workflow)),
          [null, null]);
    });

    test('skips comment lines inside a step', () {
      const workflow = '''
      - uses: subosito/flutter-action@v2
# a comment at column 0
        with:
          flutter-version: 3.44.5
''';
      expect(ciFlutterActionVersions(workflow), ['3.44.5']);
    });

    test('keeps nested lists inside a step with that step', () {
      const workflow = '''
on:
  push:
    branches:
      - master
jobs:
  test:
    steps:
      - uses: subosito/flutter-action@v2
        with:
          cache-keys:
            - one
            - two
          flutter-version: 3.44.5
      - run: |
          - not a step
''';
      expect(ciFlutterActionVersions(workflow), ['3.44.5']);
    });
  });

  group('local pin matches CI', () {
    test('citta/mise.toml pins a Flutter version', () {
      expect(miseFlutterPin(File(_miseTomlPath).readAsStringSync()), isNotNull,
          reason: 'add flutter = "<version>" to citta/mise.toml');
    });

    test('every flutter-action step in every workflow pins that version', () {
      final pin = miseFlutterPin(File(_miseTomlPath).readAsStringSync())!;
      final workflows = Directory(_workflowsDir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.yml') || f.path.endsWith('.yaml'))
          .toList();
      final versions = {
        for (final f in workflows)
          f.path: ciFlutterActionVersions(f.readAsStringSync()),
      };
      expect(versions.values.expand((v) => v), isNotEmpty,
          reason: 'CI should install Flutter with subosito/flutter-action');
      for (final MapEntry(key: path, value: found) in versions.entries) {
        expect(mismatches(pin, found), isEmpty,
            reason: 'citta/mise.toml pins Flutter $pin; every '
                'subosito/flutter-action step in $path must set that '
                'flutter-version (null means a step sets none, or uses '
                'flutter-version-file, which this check does not read). Bump '
                'them together');
      }
    });
  });

  group('scripts/flutter-pinned.sh', skip: _bash == null, () {
    late _Repo repo;
    setUp(() => repo = _Repo());
    tearDown(() => repo.delete());

    test('resolves flutter from citta/ and runs it when the version matches',
        () {
      repo.writeMiseToml('[tools]\njava = "17"\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5', exitCode: 3);

      final result = repo.run(['test', '--reporter', 'expanded']);

      expect(result.exitCode, 3, reason: 'flutter\'s exit code is passed on');
      final [miseCwd, miseArgs] = repo.miseCalls.split('\n').first.split('|');
      expect(miseArgs, 'which flutter');
      expect(_Repo.real(miseCwd), _Repo.real(repo.appDir),
          reason: 'mise must resolve flutter where citta/mise.toml applies');
      expect(repo.flutterCalls.split('|').last, 'test --reporter expanded');
    });

    test('runs flutter with the rest of citta/mise.toml\'s environment', () {
      repo.writeMiseToml('[tools]\njava = "17"\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['build', 'apk']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(repo.flutterSawEnv, 'from mise',
          reason: 'java = "17" must reach Gradle through mise\'s env');
      expect(repo.miseCalls.split('\n'),
          contains('${_Repo.real(repo.appDir)}|env -s bash'),
          reason: 'the env must come from citta/, where mise.toml applies');
    });

    test('runs flutter in the caller\'s directory so relative paths work', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['test', 'citta/test/x_test.dart']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final [cwd, args] = repo.flutterCalls.split('|');
      expect(_Repo.real(cwd), _Repo.real(repo.dir.path));
      expect(args, 'test citta/test/x_test.dart');
    });

    test('refuses to run when mise resolves another Flutter version', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.50.1');

      final result = repo.run(['analyze']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('3.44.5'));
      expect(result.stderr, contains('3.50.1'));
      expect(repo.flutterCalls, isEmpty,
          reason: 'flutter analyze must not run on the wrong version');
    });

    test('ignores warnings mise prints on stderr while resolving flutter', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5', warns: true);

      final result = repo.run(['test']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(result.stderr, contains('mise WARN a notice on stderr'),
          reason: 'mise\'s own messages still reach the user');
      expect(repo.flutterCalls, endsWith('|test'));
    });

    test('shows flutter\'s own error when the version check fails', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5', versionFails: true);

      final result = repo.run(['test']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('flutter: broken SDK cache'));
      expect(repo.flutterCalls, isEmpty);
    });

    test('finds its own citta/ even when the caller sets CDPATH', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');
      // A decoy repo whose scripts/../citta pins another version.
      final decoy = Directory('${repo.dir.path}/decoy')..createSync();
      Directory('${decoy.path}/scripts').createSync();
      Directory('${decoy.path}/citta').createSync();
      File('${decoy.path}/citta/mise.toml')
          .writeAsStringSync('[tools]\nflutter = "9.9.9"\n');

      final result = repo.run(['test'],
          scriptPath: 'scripts/flutter-pinned.sh', env: {'CDPATH': decoy.path});

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(repo.flutterCalls, endsWith('|test'));
    });

    test('refuses to run when the pinned Java is not installed', () {
      repo.writeMiseToml('[tools]\njava = "17"\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5', javaMissing: true);

      final result = repo.run(['build', 'apk']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('could not find the Java'));
      expect(repo.flutterCalls, isEmpty);
    });

    test('reads a [ tools ] header with spaces inside the brackets', () {
      repo.writeMiseToml('[ tools ]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['test']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(repo.flutterCalls, endsWith('|test'));
    });

    test('fails clearly when the pinned Flutter is not installed', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5', whichFails: true);

      final result = repo.run(['test']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('mise install'));
      expect(repo.flutterCalls, isEmpty);
    });

    test('fails clearly when citta/mise.toml pins no Flutter version', () {
      repo.writeMiseToml('[tools]\njava = "17"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['test']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('no flutter = '));
      expect(result.stderr, isNot(contains('mise is not installed')));
      expect(repo.flutterCalls, isEmpty);
    });

    test('ignores a flutter key outside the [tools] table', () {
      repo.writeMiseToml(
          '[env]\nflutter = "/opt/x"\n[tools]\nflutter = "3.44.5"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['test']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(repo.flutterCalls, endsWith('|test'));
    });

    test('accepts a pin with mise\'s -stable channel suffix', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5-stable"\n');
      repo.installFakeMise(reportedVersion: '3.44.5');

      final result = repo.run(['test']);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(repo.flutterCalls, endsWith('|test'));
    });

    test('fails clearly when mise is not installed', () {
      repo.writeMiseToml('[tools]\nflutter = "3.44.5"\n');

      final result = repo.run(['test']);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('mise is not installed'));
      expect(result.stderr, isNot(contains('no flutter = ')));
    });
  });

  group('Flutter skills', () {
    for (final path in _skillPaths) {
      test('$path runs Flutter through scripts/flutter-pinned.sh', () {
        final skill = File(path).readAsStringSync();
        expect(skill, contains('scripts/flutter-pinned.sh'));
        expect(skill, isNot(contains('which flutter')));
        expect(skill, isNot(contains(r'$HOME/flutter/flutter/bin/flutter')));
      });
    }
  });
}
