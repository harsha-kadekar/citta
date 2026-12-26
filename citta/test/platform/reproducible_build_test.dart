import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'fdroid_metadata_test.dart'
    show fdroidMetadataPath, releaseApkUrl, splitAbis, topValue, universalRecipe;
import 'flutter_version_pin_test.dart' show newestVersionEntries, recipeValue;
import 'nonfree_dependencies_test.dart' show workflowJob, workflowStep;

// Issue #111: F-Droid ships the developer's signature only when the APK it
// builds from source matches the one on the GitHub release (`Binaries:`),
// apart from the signature. A clean build of a commit is byte-identical when
// it runs at the same paths, but the APK embeds the build directory (in
// libapp.so) and the Android SDK path (in libdartjni.so's build ID). So the
// release job builds the published APK with scripts/fdroid-repro-build.sh at
// F-Droid's own paths (/home/vagrant/build/com.hkadekar.citta, the Flutter
// srclib under /home/vagrant/build/srclib/flutter, ANDROID_HOME
// /opt/android-sdk), builds it again unsigned from a fresh clone, and
// refuses to publish unless `apksigcopier compare` matches them. The real
// builds are checked manually and recorded in the PR (docs/fdroid-build.md);
// these tests keep the workflow, the script and the metadata in line, and run
// the script offline against a fake Flutter.

// `flutter test` runs with citta/ as the working directory.
// The release job's steps; ci.yml's release and release-dry-run jobs call
// it (issue #178).
const _pipelinePath = '../.github/workflows/release-pipeline.yml';
const _verifyKeyScript = '../scripts/verify-release-key.sh';
const _fdroidDocPath = '../docs/fdroid-build.md';
const _releasingPath = '../docs/RELEASING.md';
final _scriptPath = File('../scripts/fdroid-repro-build.sh').absolute.path;

const _appId = 'com.hkadekar.citta';
const _buildRoot = '/home/vagrant/build';
const _appDir = '$_buildRoot/$_appId';
const _sdkPath = '/opt/android-sdk';

/// `bash` from the test runner's PATH, as in flutter_version_pin_test.dart.
final String? _bash = () {
  if (Platform.isWindows) return null;
  final found = Process.runSync('sh', ['-c', 'command -v bash']);
  final path = (found.stdout as String).trim();
  return found.exitCode == 0 && path.isNotEmpty ? path : null;
}();

ProcessResult _git(String dir, List<String> args) {
  final run = Process.runSync('git', [
    '-c', 'user.name=t', '-c', 'user.email=t@localhost', //
    '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null',
    '-c', 'init.defaultBranch=main', '-c', 'protocol.file.allow=always',
    ...args,
  ], workingDirectory: dir);
  if (run.exitCode != 0) throw StateError('git $args: ${run.stderr}');
  return run;
}

void _writeExecutable(String path, String body) {
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(body);
  final chmod = Process.runSync('chmod', ['+x', path]);
  if (chmod.exitCode != 0) throw StateError('chmod: ${chmod.stderr}');
}

/// A sandbox holding a fake Citta repo (a copy of the script, [metadata] as
/// its committed metadata file, a `citta/mise.toml` pinning Flutter 9.8.7)
/// and a fake Flutter git repo whose `9.8.7` tag has a `bin/flutter` that
/// logs each call (with its directory and a few environment variables) and,
/// for `build apk`, writes an APK naming the commit it was built from.
class _Sandbox {
  _Sandbox(String metadata) : dir = Directory.systemTemp.createTempSync('citta_repro_') {
    final repo = Directory('${dir.path}/repo')..createSync();
    Directory('${repo.path}/scripts').createSync();
    File(_scriptPath).copySync('${repo.path}/scripts/fdroid-repro-build.sh');
    File('${repo.path}/citta/mise.toml')
      ..createSync(recursive: true)
      ..writeAsStringSync('[tools]\nflutter = "9.8.7"\n');
    File('${repo.path}/citta/version.txt').writeAsStringSync('committed\n');
    File('${repo.path}/citta/android/.keep').createSync(recursive: true);
    File('${repo.path}/fdroid/metadata/$_appId.yml')
      ..createSync(recursive: true)
      ..writeAsStringSync(metadata);
    _git(repo.path, ['init', '-q']);
    _git(repo.path, ['add', '.']);
    _git(repo.path, ['commit', '-q', '-m', 'init']);

    final flutter = Directory('${dir.path}/flutter-src')..createSync();
    _writeExecutable(
        '${flutter.path}/bin/flutter',
        '#!/bin/bash\n'
        'echo "flutter \$* | pwd=\$PWD | PUB_CACHE=\${PUB_CACHE:-} | '
        'UNSIGNED=\${CITTA_ALLOW_UNSIGNED:-} | '
        'SDE=\${SOURCE_DATE_EPOCH:-} | '
        'NDK=\${ANDROID_NDK_HOME:-}\${ANDROID_NDK_ROOT:-}'
        '\${ANDROID_NDK_LATEST_HOME:-}\${ANDROID_NDK:-}\${NDK:-} | '
        'KEY=\$(test -f android/key.properties && cat android/key.properties)"'
        ' >> "$log"\n'
        'if [ "\$1 \$2" = "build apk" ]; then\n'
        '  name=app-release.apk\n'
        '  for a in "\$@"; do case "\$a" in\n'
        '    --target-platform=android-arm) name=app-armeabi-v7a-release.apk ;;\n'
        '    --target-platform=android-arm64) name=app-arm64-v8a-release.apk ;;\n'
        '    --target-platform=android-x64) name=app-x86_64-release.apk ;;\n'
        '  esac; done\n'
        '  mkdir -p build/app/outputs/flutter-apk\n'
        '  cat version.txt > "build/app/outputs/flutter-apk/\$name"\n'
        '  echo "\$name" >> "$log.apks"\n'
        'fi\n');
    _git(flutter.path, ['init', '-q']);
    _git(flutter.path, ['add', '.']);
    _git(flutter.path, ['commit', '-q', '-m', 'flutter']);
    _git(flutter.path, ['tag', '9.8.7']);
  }

  final Directory dir;
  String get repo => '${dir.path}/repo';
  String get root => '${dir.path}/build';
  String get log => '${dir.path}/flutter.log';
  String get flutterGit => '${dir.path}/flutter-src';
  String get script => '$repo/scripts/fdroid-repro-build.sh';

  List<String> get calls =>
      File(log).existsSync() ? File(log).readAsLinesSync() : const [];

  ProcessResult run(List<String> args, {Map<String, String> env = const {}}) =>
      Process.runSync(_bash!, [script, ...args],
          workingDirectory: repo,
          environment: {
            'CITTA_BUILD_ROOT': root,
            'CITTA_FLUTTER_GIT': flutterGit,
            'GIT_CONFIG_GLOBAL': '/dev/null',
            'GIT_CONFIG_NOSYSTEM': '1',
            ...env,
          });

  void delete() => dir.deleteSync(recursive: true);
}

String _reason(ProcessResult run) => '${run.stdout}\n${run.stderr}';

void main() {
  late String metadata;
  setUp(() => metadata = File(fdroidMetadataPath).readAsStringSync());

  group('F-Droid metadata', () {
    test('verifies each of F-Droid\'s builds against its GitHub release APK',
        () {
      final entries = newestVersionEntries(metadata);
      expect(entries, hasLength(splitAbis.length));
      for (final e in entries) {
        expect(recipeValue(e, 'binary'),
            releaseApkUrl(RegExp(r'app-([\w-]+)-release\.apk$')
                .firstMatch(recipeValue(e, 'output')!)!
                .group(1)!));
      }
    });

    test('allows only the release signing key', () {
      final script = File(_verifyKeyScript).readAsStringSync();
      final pinned = RegExp(r'^RELEASE_CERT_SHA256="([0-9a-f]{64})"',
              multiLine: true)
          .firstMatch(script)!
          .group(1);
      expect(topValue(metadata, 'AllowedAPKSigningKeys'), pinned);
    });
  });

  group('release CI job', () {
    late String job;
    late String publishJob;
    setUpAll(() {
      final pipeline = File(_pipelinePath).readAsStringSync();
      job = workflowJob(pipeline, 'release');
      publishJob = workflowJob(pipeline, 'publish');
    });

    int indexOf(Pattern p, [int start = 0]) {
      final i = job.indexOf(p, start);
      expect(i, isNonNegative, reason: 'release job has no "$p"');
      return i;
    }

    /// The two scripts/fdroid-repro-build.sh steps, signed then unsigned.
    List<String> buildSteps() {
      final steps = [
        for (final m in RegExp('scripts/fdroid-repro-build\\.sh').allMatches(job))
          workflowStep(job, m.start),
      ];
      expect(steps, hasLength(2),
          reason: 'one signed and one unsigned build of the tag');
      return steps;
    }

    // Issue #214: one leg per ABI, each building, checking and comparing
    // only its own APK, as F-Droid builds each ABI's entry on its own.
    test('runs one leg per ABI the metadata builds', () {
      final matrix = RegExp(r'^\s+matrix:\s*\n\s+abi:\s*\[([^\]]*)\]',
              multiLine: true)
          .firstMatch(job);
      expect(matrix, isNotNull, reason: 'no matrix.abi list');
      expect(matrix!.group(1)!.split(',').map((a) => a.trim()).toList(),
          splitAbis.keys.toList());
      expect(job, matches(RegExp(r'^\s+fail-fast:\s*true\s*$', multiLine: true)),
          reason: 'one failed ABI must stop the release');
      expect(job,
          matches(RegExp(r'^\s+ABI:\s*\$\{\{\s*matrix\.abi\s*\}\}\s*$',
              multiLine: true)));
      for (final step in buildSteps()) {
        expect(step, contains('--abi "\$ABI"'));
      }
    });

    test('builds the published APK only with fdroid-repro-build.sh', () {
      expect(job, isNot(contains('flutter build apk --release')),
          reason: 'a workspace build is not at F-Droid\'s path');
      expect(job, isNot(contains('CITTA_BUILD_ROOT')),
          reason: 'only the default root is the path F-Droid builds in');
      buildSteps();
    });

    test('builds at F-Droid\'s paths', () {
      final setup = workflowStep(job, indexOf(_buildRoot));
      expect(setup, contains('sudo'), reason: '/home/vagrant is not ours');
      expect(setup, contains('[ ! -e $_sdkPath ] || [ -L $_sdkPath ]'),
          reason: 'never link into an SDK the image already has there');
      expect(setup, contains("pkill -f '[G]radleDaemon'"),
          reason: 'the signed build starts cold too');
      expect(job, matches(RegExp('ln -s[^\\n]*$_sdkPath')),
          reason: 'point $_sdkPath at the runner\'s SDK');
      for (final step in buildSteps()) {
        expect(step, matches(RegExp('ANDROID_HOME:\\s*$_sdkPath\\s*\$',
            multiLine: true)));
      }
    });

    test('signs only the first build, with key.properties outside the checkout',
        () {
      final [signed, unsigned] = buildSteps();
      expect(signed, contains('--key-properties'));
      expect(unsigned, isNot(contains('--key-properties')));
      expect(job, isNot(matches(RegExp(r'>\s*"?citta/android/key\.properties'))),
          reason: 'never write key.properties into the checkout');
      expect(
          workflowStep(job, indexOf('keyPassword=')), contains(r'$RUNNER_TEMP'));
    });

    test('rebuilds from a fresh clone, then compares before publishing', () {
      final signed = indexOf('--key-properties');
      final wipe = indexOf('rm -rf $_appDir', signed);
      final unsigned = indexOf('scripts/fdroid-repro-build.sh', wipe);
      final compare = indexOf('apksigcopier compare', unsigned);
      // The leg hands its APK to the publish job only after comparing it.
      final keep = indexOf('name: publish-', compare);
      expect([signed, wipe, unsigned, compare, keep], orderedEquals([
        signed, wipe, unsigned, compare, keep,
      ]..sort()));
      expect(publishJob, contains('action-gh-release'));
      expect(job, matches(RegExp(r'apksigcopier==\d+\.\d+\.\d+')),
          reason: 'pin the comparison tool');
    });

    test('checks and publishes the APK it compared', () {
      final signedOut = RegExp(r'--out\s+"?([^"\s]+)"?')
          .firstMatch(buildSteps().first)!
          .group(1)!;
      expect(signedOut, r'release-apk/app-$ABI-release.apk',
          reason: 'each entry\'s binary: names app-<abi>-release.apk');
      final compare = workflowStep(job, indexOf('apksigcopier compare'));
      expect(compare, contains('compare "$signedOut" --unsigned'));
      expect(workflowStep(job, indexOf('scripts/verify-release-key.sh')),
          contains('scripts/verify-release-key.sh "$signedOut"'));

      // The leg hands the APK it checked to the publish job, and only that.
      final keep = workflowStep(job, indexOf('name: publish-'));
      expect(keep, contains('actions/upload-artifact'));
      expect(keep,
          contains(r'release-apk/app-${{ matrix.abi }}-release.apk'));
      expect(keep, isNot(contains('release-check/')));

      final publish = workflowStep(publishJob, publishJob.indexOf('action-gh-release'));
      for (final abi in splitAbis.keys) {
        expect(publish, contains('dist/app-$abi-release.apk'));
      }
      expect(publish, contains('dist/app-debug.apk'));
      expect(publish, isNot(contains('app-release.apk')),
          reason: 'no universal APK (issue #214)');
      expect(publish,
          matches(RegExp(r'fail_on_unmatched_files:\s*true')),
          reason: 'a missing ABI must fail the release');
    });

    test('publishes only after every leg passed', () {
      expect(publishJob, matches(RegExp(r'^    needs:\s*release\s*$', multiLine: true)));
      final download = workflowStep(publishJob, publishJob.indexOf('actions/download-artifact'));
      expect(download, matches(RegExp(r'pattern:\s*publish-\*')));
      expect(download, matches(RegExp(r'merge-multiple:\s*true')));
      expect(download, matches(RegExp(r'path:\s*dist\s*$', multiLine: true)));
      expect(publishJob, isNot(contains('secrets.')));
    });

    test('starts the second build cold, without the signing key', () {
      final wipe = workflowStep(job, indexOf('rm -rf $_appDir'));
      expect(wipe, contains('$_buildRoot/srclib'),
          reason: 'F-Droid clones Flutter afresh');
      expect(wipe, contains("pkill -f '[G]radleDaemon'"), reason: 'stop the Gradle daemons');
      expect(wipe, contains("pkill -f '[K]otlinCompileDaemon'"),
          reason: 'and the Kotlin compile daemon');
      expect(wipe, contains(r'$HOME/citta-release.jks'));
      expect(wipe, contains(r'$RUNNER_TEMP/key.properties'));
      final cleanup = workflowStep(job, job.lastIndexOf('citta-release.jks'));
      expect(cleanup, contains('if: always()'),
          reason: 'remove the key even when a step fails');
      expect(cleanup, contains(r'$RUNNER_TEMP/key.properties'));
      expect(cleanup, contains('$_appDir/citta/android/key.properties'),
          reason: 'the script\'s copy, should it be killed before its trap');
    });

    // Both CI builds use the same runner SDK, so a symlink that some tool
    // resolved would leave them equal to each other and different from
    // F-Droid's. The unstripped native libraries name the NDK headers they
    // were compiled with; they must name /opt/android-sdk, not the real path.
    test('checks the native code was built against $_sdkPath', () {
      final check = indexOf('readelf --debug-dump=line');
      final step = workflowStep(job, check);
      expect(step, contains('readlink -f $_sdkPath'));
      expect(step, contains('android-sdk/ndk/'));
      expect(step, contains('$_appDir/citta/build'));
      expect(check, greaterThan(indexOf('--key-properties')));
      expect(check, lessThan(indexOf('rm -rf $_appDir')));
    });

    test('checks the signed build\'s manifest before it is removed', () {
      final privacy = indexOf('test/platform/privacy_policy_test.dart');
      expect(workflowStep(job, privacy),
          contains('working-directory: $_appDir/citta'));
      expect(
          workflowStep(job, privacy),
          matches(RegExp(r'^\s*CITTA_REQUIRE_RELEASE_MANIFEST:\s*"1"\s*$',
              multiLine: true)),
          reason: 'fail, don\'t skip, if the merged manifest is missing');
      expect(privacy, greaterThan(indexOf('--key-properties')));
      expect(privacy, lessThan(indexOf('rm -rf $_appDir')));
    });
  });

  group('docs', () {
    test('fdroid-build.md explains the reproducible build', () {
      final doc = File(_fdroidDocPath).readAsStringSync();
      for (final s in [
        'scripts/fdroid-repro-build.sh',
        _appDir,
        '$_buildRoot/srclib/flutter',
        _sdkPath,
        'apksigcopier compare',
        'android-signing-key.md',
      ]) {
        expect(doc, contains(s));
      }
    });

    test('RELEASING.md says the release asset is what F-Droid checks', () {
      final doc = File(_releasingPath).readAsStringSync();
      expect(doc, contains('apksigcopier'));
      for (final abi in splitAbis.keys) {
        expect(doc, contains('app-$abi-release.apk'));
      }
    });
  });

  group('scripts/fdroid-repro-build.sh', skip: _bash == null, () {
    late _Sandbox box;
    setUp(() => box = _Sandbox(metadata));
    tearDown(() => box.delete());

    test('--help prints usage with F-Droid\'s paths', () {
      final run = box.run(['--help']);
      expect(run.exitCode, 0, reason: _reason(run));
      expect(run.stdout as String, contains('Usage:'));
      expect(run.stdout as String, contains(_buildRoot));
    });

    test('rejects bad usage', () {
      for (final args in [
        <String>[],
        ['--bogus'],
        ['--out'],
        ['--out', '${box.dir.path}/o.apk', '--key-properties'],
      ]) {
        final run = box.run(args);
        expect(run.exitCode, 2, reason: '$args: ${_reason(run)}');
      }
    });

    test('rejects a ref that is not a commit', () {
      final run = box.run(['--ref', 'nope', '--out', '${box.dir.path}/o.apk']);
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains('nope'));
    });

    test('refuses to build over an earlier build', () {
      final old = File('${box.root}/$_appId/marker')
        ..createSync(recursive: true);
      final run = box.run(['--abi', 'arm64-v8a', '--out', '${box.dir.path}/o.apk']);
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains('already exists'));
      expect(old.existsSync(), isTrue, reason: 'it must not delete it');
      expect(box.calls, isEmpty);
    });

    test('runs the recipe at the ref, at the build root, unsigned', () {
      // An uncommitted change must not be built.
      File('${box.repo}/citta/version.txt').writeAsStringSync('dirty\n');
      final out = '${box.dir.path}/out/app-arm64-v8a-release.apk';
      // A GitHub runner points these at its own NDK; fdroidserver's server
      // doesn't, so none of them may reach the build.
      final run = box.run(['--abi', 'arm64-v8a', '--out', out], env: {
        'ANDROID_NDK_HOME': '/runner/ndk',
        'ANDROID_NDK_ROOT': '/runner/ndk',
        'ANDROID_NDK_LATEST_HOME': '/runner/ndk',
        'ANDROID_NDK': '/runner/ndk',
        'NDK': '/runner/ndk',
      });
      expect(run.exitCode, 0, reason: _reason(run));

      expect(File(out).readAsStringSync(), 'committed\n');
      final app = '${box.root}/$_appId/citta';
      final epoch = (_git(box.repo, ['log', '-1', '--pretty=%ct']).stdout
              as String)
          .trim();
      expect(box.calls, [
        'flutter config --no-analytics | pwd=$app | PUB_CACHE= | UNSIGNED= '
            '| SDE=$epoch | NDK= | KEY=',
        'flutter pub get --enforce-lockfile | pwd=$app '
            '| PUB_CACHE=$app/.pub-cache | UNSIGNED= | SDE=$epoch | NDK= | KEY=',
        'flutter pub get --enforce-lockfile | pwd=$app '
            '| PUB_CACHE=$app/.pub-cache | UNSIGNED=1 | SDE=$epoch | NDK= | KEY=',
        'flutter build apk --release --split-per-abi '
            '--target-platform=android-arm64 | pwd=$app '
            '| PUB_CACHE=$app/.pub-cache | UNSIGNED=1 | SDE=$epoch | NDK= | KEY=',
      ]);
      // Flutter is the srclib F-Droid uses, at the tag mise.toml pins.
      final flutter = '${box.root}/srclib/flutter';
      expect(
          (_git(flutter, ['describe', '--tags']).stdout as String).trim(),
          '9.8.7');
    });

    test('signs with --key-properties and removes the copy afterwards', () {
      final props = File('${box.dir.path}/key.props')
        ..writeAsStringSync('storeFile=/nonexistent/throwaway.jks\n');
      final run = box.run([
        '--key-properties', props.path, //
        '--abi', 'arm64-v8a', '--out', '${box.dir.path}/o.apk',
      ]);
      expect(run.exitCode, 0, reason: _reason(run));
      expect(box.calls.last, contains('KEY=storeFile=/nonexistent/throwaway.jks'));
      expect(File('${box.root}/$_appId/citta/android/key.properties').existsSync(),
          isFalse);
      expect(props.existsSync(), isTrue, reason: 'the caller\'s file stays');
    });

    test('stops at the first failing recipe command, as fdroidserver does', () {
      final broken = metadata.replaceAll(
          r'      - $$flutter$$/bin/flutter config --no-analytics',
          '      - false\n'
          r'      - $$flutter$$/bin/flutter config --no-analytics');
      expect(broken, isNot(metadata));
      final b = _Sandbox(broken);
      addTearDown(b.delete);
      final run = b.run(['--abi', 'arm64-v8a', '--out', '${b.dir.path}/o.apk']);
      expect(run.exitCode, 1, reason: _reason(run));
      expect(b.calls, isEmpty);
      expect(File('${b.dir.path}/o.apk').existsSync(), isFalse);
    });

    test('refuses fdroidserver placeholders it does not fill in', () {
      final other = metadata.replaceAll(
          r'      - $$flutter$$/bin/flutter build apk --release',
          r'      - $$flutter$$/bin/flutter build apk --release $$NDK$$');
      expect(other, isNot(metadata));
      final b = _Sandbox(other);
      addTearDown(b.delete);
      final run = b.run(['--abi', 'arm64-v8a', '--out', '${b.dir.path}/o.apk']);
      expect(run.exitCode, 1, reason: _reason(run));
      expect(run.stderr as String, contains(r'$$NDK$$'));
    });

    test('builds the newest enabled build entry', () {
      final disabled = metadata.replaceFirst(
          RegExp(r'^AutoUpdateMode:', multiLine: true),
          '  - versionName: 9.9.9\n'
          '    versionCode: 99\n'
          '    commit: v9.9.9\n'
          '    disable: not yet\n'
          '    subdir: elsewhere\n'
          '    build:\n'
          '      - exit 3\n'
          '\n'
          'AutoUpdateMode:');
      final b = _Sandbox(disabled);
      addTearDown(b.delete);
      final run = b.run(['--abi', 'arm64-v8a', '--out', '${b.dir.path}/o.apk']);
      expect(run.exitCode, 0, reason: _reason(run));
      expect(File('${b.dir.path}/o.apk').readAsStringSync(), 'committed\n');
    });

    // Issue #214: the newest version has one build entry per ABI.
    test('--abi builds that ABI\'s newest entry, and only that APK', () {
      for (final MapEntry(key: abi, value: (:platform, digit: _))
          in splitAbis.entries) {
        final b = _Sandbox(metadata);
        addTearDown(b.delete);
        final out = '${b.dir.path}/o.apk';
        final run = b.run(['--abi', abi, '--out', out]);
        expect(run.exitCode, 0, reason: '$abi: ${_reason(run)}');
        expect(b.calls.last,
            startsWith('flutter build apk --release --split-per-abi '
                '--target-platform=$platform |'),
            reason: abi);
        expect(File('${b.log}.apks').readAsLinesSync(), ['app-$abi-release.apk']);
        expect(File(out).readAsStringSync(), 'committed\n');
      }
    });

    test('refuses an ABI the recipe has no entry for', () {
      final run = box.run(['--abi', 'mips', '--out', '${box.dir.path}/o.apk']);
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains('mips'));
      expect(box.calls, isEmpty);
    });

    test('never falls back to an older version\'s entry for the ABI', () {
      // The newest version drops x86_64; an older one still has it.
      final entries = newestVersionEntries(metadata);
      final x86 = entries.last;
      expect(x86, contains('app-x86_64-release.apk'));
      final older = x86
          .replaceFirst(RegExp(r'versionName: \S+'), 'versionName: 0.0.1')
          .replaceFirst(RegExp(r'versionCode: \d+'), 'versionCode: 3');
      final dropped = metadata
          .replaceFirst(x86, '')
          .replaceFirst('Builds:\n', 'Builds:\n$older');
      final b = _Sandbox(dropped);
      addTearDown(b.delete);
      final run = b.run(['--abi', 'x86_64', '--out', '${b.dir.path}/o.apk']);
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains('x86_64'));
      expect(b.calls, isEmpty);
    });

    test('asks for --abi when the newest version has several entries', () {
      final run = box.run(['--out', '${box.dir.path}/o.apk']);
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains('--abi'));
      expect(box.calls, isEmpty);
    });

    test('builds a recipe with a single universal entry without --abi', () {
      final universal = universalRecipe(metadata);
      final b = _Sandbox(universal);
      addTearDown(b.delete);
      final run = b.run(['--out', '${b.dir.path}/o.apk']);
      expect(run.exitCode, 0, reason: _reason(run));
      expect(b.calls.last, startsWith('flutter build apk --release |'));
      expect(File('${b.dir.path}/o.apk').readAsStringSync(), 'committed\n');
    });

    test('refuses F-Droid\'s build root without F-Droid\'s SDK path', () {
      final run = box.run(['--abi', 'arm64-v8a', '--out', '${box.dir.path}/o.apk'],
          env: {'CITTA_BUILD_ROOT': '', 'ANDROID_HOME': '/elsewhere/sdk'});
      expect(run.exitCode, 2, reason: _reason(run));
      expect(run.stderr as String, contains(_sdkPath));
      expect(box.calls, isEmpty);
    });

    test('refuses a build root the unquoted recipe would split', () {
      for (final name in ['a&b', 'a b', r'a$b']) {
        final run = box.run(['--abi', 'arm64-v8a', '--out', '${box.dir.path}/o.apk'],
            env: {'CITTA_BUILD_ROOT': '${box.dir.path}/$name'});
        expect(run.exitCode, 2, reason: '$name: ${_reason(run)}');
        expect(run.stderr as String, contains('CITTA_BUILD_ROOT'));
      }
      expect(box.calls, isEmpty);
    });

    test('fetches a reused Flutter srclib from CITTA_FLUTTER_GIT, cleaned', () {
      final flutter = '${box.root}/srclib/flutter';
      Directory('${box.root}/srclib').createSync(recursive: true);
      _git(box.dir.path, ['clone', '-q', box.flutterGit, flutter]);
      _git(flutter, ['remote', 'set-url', 'origin', '/nonexistent/flutter']);
      // Left over from an earlier build; fdroidserver cleans a srclib.
      final stale = File('$flutter/bin/cache/stale')
        ..createSync(recursive: true);
      final run = box.run(['--abi', 'arm64-v8a', '--out', '${box.dir.path}/o.apk']);
      expect(run.exitCode, 0, reason: _reason(run));
      expect(run.stderr as String, isNot(contains('could not fetch')));
      expect(
          (_git(flutter, ['remote', 'get-url', 'origin']).stdout as String)
              .trim(),
          box.flutterGit);
      expect(stale.existsSync(), isFalse);
    });

    test('never names the real keystore or its secrets', () {
      final script = File(_scriptPath).readAsStringSync();
      expect(script, isNot(contains('citta-release.jks')));
      expect(script, isNot(contains('ANDROID_KEY')));
    });
  });
}
