import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'fdroid_metadata_test.dart' show splitAbis;
import 'nonfree_dependencies_test.dart' show workflowJob, workflowStep;

// Issue #178: the release steps (signed build at F-Droid's paths, privacy,
// readelf and signing-key checks, unsigned cold rebuild, apksigcopier
// compare) used to run only on a v* tag, so their first real run used up a
// version number. They now live in release-pipeline.yml, a reusable
// workflow with two callers in ci.yml: `release`, on a v* tag push, which
// alone gets the signing secrets and a token that can write, and
// `release-dry-run`, run by hand on any ref with no secrets and a read-only
// token. A dry run signs with a throwaway key made in the job, uploads both
// APKs and the compare output as short-lived artifacts, and never
// publishes. These tests keep the workflows that way and run the pipeline's
// commit-resolution and throwaway-key scripts offline.

// `flutter test` runs with citta/ as the working directory.
const _ciPath = '../.github/workflows/ci.yml';
const _pipelinePath = '../.github/workflows/release-pipeline.yml';
const _pipelineUses = './.github/workflows/release-pipeline.yml';
const _releasingPath = '../docs/RELEASING.md';
final _verifyKeyScript = File('../scripts/verify-release-key.sh').absolute.path;

const _tagPush =
    "github.event_name == 'push' && startsWith(github.ref, 'refs/tags/v')";
const _secrets = [
  'ANDROID_KEYSTORE_BASE64',
  'ANDROID_STORE_PASSWORD',
  'ANDROID_KEY_ALIAS',
  'ANDROID_KEY_PASSWORD',
];

/// `bash` from the test runner's PATH, as in reproducible_build_test.dart.
final String? _bash = () {
  if (Platform.isWindows) return null;
  final found = Process.runSync('sh', ['-c', 'command -v bash']);
  final path = (found.stdout as String).trim();
  return found.exitCode == 0 && path.isNotEmpty ? path : null;
}();

bool _onPath(String tool) =>
    Process.runSync('sh', ['-c', 'command -v $tool']).exitCode == 0;

/// Skip reason when a tool is missing locally; never skip in CI, so losing
/// the coverage can't go unnoticed (as in release_signing_test.dart).
Object? _skipWithout(List<String> tools) {
  if (_bash == null) return 'bash not on PATH';
  if (Platform.environment.containsKey('CI')) return false;
  final missing = tools.where((t) => !_onPath(t)).toList();
  return missing.isEmpty ? false : '${missing.join(', ')} not on PATH';
}

/// The workflow's top-level `on:` block, up to the next top-level key.
String _triggers(String workflow) {
  final m = RegExp(r'^on:\s*\n((?:[ \t]+.*\n|[ \t]*\n)*)', multiLine: true)
      .firstMatch(workflow);
  return m?.group(1) ?? '';
}

/// The value of a [step]'s own `if:` (the first one at the step's key
/// indentation), or null when the step has none.
String? _stepIf(String step) {
  final indent = RegExp(r'^(\s*)- ').firstMatch(step)?.group(1);
  if (indent == null) return null;
  final m = RegExp('^(?:$indent- |$indent  )if:\\s*(.+?)\\s*\$', multiLine: true)
      .firstMatch(step);
  return m?.group(1);
}

/// The script of a [step]'s `run: |` block, dedented.
String _runScript(String step) {
  final lines = step.split('\n');
  final start = lines.indexWhere((l) => RegExp(r'^\s*(?:- )?run: \|\s*$').hasMatch(l));
  expect(start, isNonNegative, reason: 'no "run: |" block in:\n$step');
  final key = lines[start].indexOf('run:');
  final body = <String>[];
  for (final line in lines.skip(start + 1)) {
    if (line.trim().isEmpty) {
      body.add('');
      continue;
    }
    final indent = line.length - line.trimLeft().length;
    if (indent <= key) break;
    body.add(line);
  }
  final strip = body
      .where((l) => l.trim().isNotEmpty)
      .map((l) => l.length - l.trimLeft().length)
      .reduce((a, b) => a < b ? a : b);
  return body.map((l) => l.length >= strip ? l.substring(strip) : '').join('\n');
}

ProcessResult _git(String dir, List<String> args) {
  final run = Process.runSync('git', [
    '-c', 'user.name=t', '-c', 'user.email=t@localhost', //
    '-c', 'commit.gpgsign=false', '-c', 'tag.gpgsign=false',
    '-c', 'core.hooksPath=/dev/null', '-c', 'init.defaultBranch=main',
    '-c', 'protocol.file.allow=always',
    ...args,
  ], workingDirectory: dir, environment: {
    'GIT_CONFIG_GLOBAL': '/dev/null',
    'GIT_CONFIG_NOSYSTEM': '1',
  });
  if (run.exitCode != 0) throw StateError('git $args: ${run.stderr}');
  return run;
}

String _rev(String dir, String ref) =>
    (_git(dir, ['rev-parse', ref]).stdout as String).trim();

String _reason(ProcessResult run) => '${run.stdout}\n${run.stderr}';

/// The `KEY: value` lines of a `GITHUB_OUTPUT` file.
Map<String, String> _outputs(File file) => {
      if (file.existsSync())
        for (final line in file.readAsLinesSync())
          if (line.contains('='))
            line.substring(0, line.indexOf('=')):
                line.substring(line.indexOf('=') + 1),
    };

/// The names of the top-level jobs of [workflow], in order.
List<String> _jobNames(String workflow) {
  final jobs = RegExp(r'^jobs:\s*\n', multiLine: true).firstMatch(workflow);
  if (jobs == null) return const [];
  return [
    for (final m in RegExp(r'^  ([\w-]+):', multiLine: true)
        .allMatches(workflow, jobs.end))
      m.group(1)!,
  ];
}

/// The value of a job's own `key:` (at the job's top level), or null.
String? _jobValue(String job, String key) =>
    RegExp('^    $key:\\s*(.+?)\\s*\$', multiLine: true)
        .firstMatch(job)
        ?.group(1);

/// The entries of a job's `key:` mapping (at the job's top level).
Map<String, String> _jobMap(String job, String key) {
  final m = RegExp('^    $key:\\s*\\n((?:      .*\\n?)+)', multiLine: true)
      .firstMatch(job);
  if (m == null) return const {};
  return {
    for (final e in RegExp(r'^      ([\w-]+):\s*(.*?)\s*$', multiLine: true)
        .allMatches(m.group(1)!))
      e.group(1)!: e.group(2)!,
  };
}

void main() {
  late String ci;
  late String pipeline;
  late String job;
  late String publishJob;
  setUpAll(() {
    ci = File(_ciPath).readAsStringSync();
    pipeline = File(_pipelinePath).readAsStringSync();
    job = workflowJob(pipeline, 'release');
    publishJob = workflowJob(pipeline, 'publish');
  });

  int indexOf(Pattern p, [int start = 0]) {
    final i = job.indexOf(p, start);
    expect(i, isNonNegative, reason: 'the pipeline has no "$p"');
    return i;
  }

  String stepOf(Pattern p) => workflowStep(job, indexOf(p));

  group('ci.yml', () {
    test('keeps push and adds a manual run with an optional ref', () {
      final on = _triggers(ci);
      expect(on, matches(RegExp(r'^  push:', multiLine: true)));
      expect(on, matches(RegExp(r'^  workflow_dispatch:', multiLine: true)));
      final ref = RegExp(r'^      ref:\s*\n((?:        .*\n)+)', multiLine: true)
          .firstMatch(on);
      expect(ref, isNotNull, reason: 'workflow_dispatch needs a ref input');
      expect(ref!.group(1), matches(RegExp(r'required:\s*false')));
      expect(ref.group(1), matches(RegExp(r'type:\s*string')));
    });

    test('a tag push calls the pipeline to publish, with the secrets', () {
      final release = workflowJob(ci, 'release');
      expect(_jobValue(release, 'if'), _tagPush);
      expect(_jobValue(release, 'needs'), 'build');
      expect(_jobValue(release, 'uses'), _pipelineUses);
      expect(_jobMap(release, 'with'),
          {'ref': r'${{ github.sha }}', 'publish': 'true'},
          reason: 'the commit test and build checked, even if the tag moves');
      expect(_jobMap(release, 'permissions'), {'contents': 'write'});
      expect(_jobMap(release, 'secrets'), {
        for (final s in _secrets) s: '\${{ secrets.$s }}',
      });
    });

    test('a manual run calls it with no secrets and a read-only token', () {
      final dryRun = workflowJob(ci, 'release-dry-run');
      expect(dryRun, isNotEmpty);
      expect(_jobValue(dryRun, 'if'), "github.event_name == 'workflow_dispatch'");
      expect(_jobValue(dryRun, 'needs'), isNull,
          reason: 'test and build check the branch tip, not the ref input');
      expect(_jobValue(dryRun, 'uses'), _pipelineUses);
      expect(_jobMap(dryRun, 'with'),
          {'ref': r'${{ inputs.ref || github.sha }}', 'publish': 'false'});
      expect(_jobMap(dryRun, 'permissions'), {'contents': 'read'});
      expect(dryRun, isNot(contains('secrets')),
          reason: 'neither secrets.* nor secrets: inherit');
      expect(dryRun, isNot(contains('write')));
    });

    test('only the tag job gets secrets, can write, or publishes', () {
      for (final name in _jobNames(ci)) {
        final body = workflowJob(ci, name);
        if (name == 'release') continue;
        expect(body, isNot(contains('secrets')), reason: name);
        expect(body, isNot(contains('write')), reason: name);
        expect(body, isNot(contains('action-gh-release')), reason: name);
        expect(body, isNot(contains('publish: true')), reason: name);
      }
      final callers = [
        for (final name in _jobNames(ci))
          if (workflowJob(ci, name).contains('release-pipeline.yml')) name,
      ];
      expect(callers, ['release', 'release-dry-run']);
    });

    test('never pastes the ref input into a script', () {
      // ${{ inputs.ref }} inside run: would be pasted into the script, so a
      // crafted ref could run commands. It may only reach the pipeline's
      // `ref` input.
      final uses = RegExp(r'inputs\.ref').allMatches(ci).toList();
      expect(uses, hasLength(1));
      expect(_jobMap(workflowJob(ci, 'release-dry-run'), 'with')['ref'],
          r'${{ inputs.ref || github.sha }}');
    });
  });

  group('release-pipeline.yml', () {
    test('runs only when ci.yml calls it', () {
      final on = _triggers(pipeline);
      expect(
          [
            for (final m
                in RegExp(r'^  ([\w-]+):', multiLine: true).allMatches(on))
              m.group(1),
          ],
          ['workflow_call']);
      expect(_jobNames(pipeline), ['release', 'publish']);
    });

    test('takes a required ref and publish flag, and optional secrets', () {
      final on = _triggers(pipeline);
      for (final (input, type) in [('ref', 'string'), ('publish', 'boolean')]) {
        final m = RegExp('^      $input:\\s*\\n((?:        .*\\n)+)',
                multiLine: true)
            .firstMatch(on);
        expect(m, isNotNull, reason: input);
        expect(m!.group(1), matches(RegExp(r'required:\s*true')));
        expect(m.group(1), matches(RegExp('type:\\s*$type')));
      }
      for (final s in _secrets) {
        expect(on, matches(RegExp('^      $s:\\s*\\n        required: false',
            multiLine: true)));
      }
    });

    test('never raises the caller\'s token permissions', () {
      expect(pipeline,
          isNot(matches(RegExp(r'^\s*permissions:', multiLine: true))));
      expect(pipeline, isNot(contains('write-all')));
    });

    test('publishes only when asked to, and only on a tag push', () {
      expect(RegExp('action-gh-release').allMatches(pipeline), hasLength(1));
      expect(publishJob, contains('action-gh-release'));
      expect(pipeline, isNot(contains('gh release')));
      expect(_jobValue(publishJob, 'if'), 'inputs.publish && $_tagPush');
    });

    // Issue #214: each ABI's leg hands its checked APK to the publish job.
    test('hands the checked APKs on only when publishing', () {
      final keep = [
        for (final m in RegExp('name: publish-').allMatches(job))
          workflowStep(job, m.start),
      ];
      expect(keep, hasLength(2), reason: 'the release APK and the debug APK');
      expect(_stepIf(keep[0]), 'inputs.publish');
      expect(_stepIf(keep[1]), "inputs.publish && matrix.abi == 'arm64-v8a'");
      expect(keep[1], contains('citta/build/app/outputs/flutter-apk/app-debug.apk'));
      for (final step in keep) {
        expect(step, contains('actions/upload-artifact'));
        expect(step, matches(RegExp(r'retention-days:\s*1\b')));
        expect(step, matches(RegExp(r'if-no-files-found:\s*error')));
      }
    });

    // A ref from before #214 has one universal build entry, and its
    // fdroid-repro-build.sh has no --abi: fail at once, saying why.
    test('refuses a ref whose recipe has no entry for the leg\'s ABI',
        skip: _skipWithout(['git', 'grep']), () {
      const check = 'name: Check the ref builds one APK per ABI';
      expect(indexOf(check), lessThan(indexOf('scripts/fdroid-repro-build.sh')));
      final script = _runScript(stepOf(check));
      ProcessResult runIn(String output, String abi) {
        final dir = Directory.systemTemp.createTempSync('citta_dry_run_abi_');
        addTearDown(() => dir.deleteSync(recursive: true));
        File('${dir.path}/fdroid/metadata/com.hkadekar.citta.yml')
          ..createSync(recursive: true)
          ..writeAsStringSync('Builds:\n  - versionName: 1.0.0\n'
              '    output: build/app/outputs/flutter-apk/$output\n');
        _git(dir.path, ['init', '-q']);
        _git(dir.path, ['add', '.']);
        _git(dir.path, ['commit', '-q', '-m', 'one']);
        return Process.runSync(_bash!, ['-e', '-c', script],
            workingDirectory: dir.path,
            environment: {
              'ABI': abi,
              'GIT_CONFIG_GLOBAL': '/dev/null',
              'GIT_CONFIG_NOSYSTEM': '1',
            });
      }

      final split = runIn('app-arm64-v8a-release.apk', 'arm64-v8a');
      expect(split.exitCode, 0, reason: _reason(split));
      final other = runIn('app-arm64-v8a-release.apk', 'x86_64');
      expect(other.exitCode, isNot(0), reason: _reason(other));
      final universal = runIn('app-release.apk', 'arm64-v8a');
      expect(universal.exitCode, isNot(0), reason: _reason(universal));
      expect(universal.stdout as String, contains('#214'));
    });

    // citta/android/gradlew is generated, not committed. The debug build
    // runs in one leg only, so every leg must generate it itself before the
    // classpath step runs ./gradlew (the first dry run of #214 failed there).
    test('every leg generates the Gradle wrapper before using it', () {
      const config = 'flutter build apk --config-only';
      expect(_stepIf(stepOf(config)), isNull, reason: 'every leg, not one');
      expect(stepOf(config), contains('working-directory: citta'));
      expect(indexOf(config), lessThan(indexOf('./gradlew')));
    });

    test('builds the debug APK in one leg only', () {
      expect(_stepIf(stepOf('flutter build apk --debug')),
          "matrix.abi == 'arm64-v8a'");
      expect(splitAbis.keys, contains('arm64-v8a'));
    });

    test('uses the signing secrets only when publishing', () {
      final uses = RegExp(r'secrets\.').allMatches(job).toList();
      expect(uses, isNotEmpty);
      for (final m in uses) {
        final step = workflowStep(job, m.start);
        expect(_stepIf(step), 'inputs.publish', reason: step);
      }
    });

    test('checks the tag against pubspec.yaml only when publishing', () {
      expect(_stepIf(stepOf('scripts/check-release-version.sh')),
          'inputs.publish');
    });

    test('refuses a tag that no longer points at the commit being built',
        skip: _skipWithout(['git']), () {
      final dir = Directory.systemTemp.createTempSync('citta_dry_run_tag_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final log = File('${dir.path}.log');
      addTearDown(() => log.existsSync() ? log.deleteSync() : null);
      final stub = File('${dir.path}/scripts/check-release-version.sh')
        ..createSync(recursive: true)
        ..writeAsStringSync('#!/bin/sh\necho "checked \$1" >> "${log.path}"\n');
      Process.runSync('chmod', ['+x', stub.path]);
      _git(dir.path, ['init', '-q']);
      _git(dir.path, ['add', '.']);
      _git(dir.path, ['commit', '-q', '-m', 'one']);
      _git(dir.path, ['tag', '-a', 'v1.0.0', '-m', 'v1.0.0']);
      final script = _runScript(stepOf('scripts/check-release-version.sh'));
      ProcessResult check() => Process.runSync(_bash!, ['-e', '-c', script],
          workingDirectory: dir.path,
          environment: {
            'GITHUB_REF_NAME': 'v1.0.0',
            'GIT_CONFIG_GLOBAL': '/dev/null',
            'GIT_CONFIG_NOSYSTEM': '1',
          });

      final same = check();
      expect(same.exitCode, 0, reason: _reason(same));
      expect(log.readAsStringSync(), 'checked v1.0.0\n');

      // The tag moves on after the push; the build still checks out the
      // pushed commit (HEAD here).
      _git(dir.path, ['commit', '-q', '--allow-empty', '-m', 'two']);
      _git(dir.path, ['tag', '-f', '-a', 'v1.0.0', '-m', 'moved']);
      _git(dir.path, ['checkout', '-q', '--detach', 'HEAD~1']);
      log.deleteSync();
      final moved = check();
      expect(moved.exitCode, isNot(0), reason: _reason(moved));
      expect(moved.stdout as String, contains('now points at'));
      expect(log.existsSync(), isFalse);
    });

    test('checks out the ref, keeping the token out of .git/config', () {
      final checkout = stepOf('actions/checkout');
      expect(checkout,
          matches(RegExp(r'^\s+ref:\s*\$\{\{ inputs\.ref \}\}\s*$', multiLine: true)),
          reason: 'every step, the checks included, must see the built commit');
      expect(checkout, matches(RegExp(r'fetch-depth:\s*0')));
      expect(checkout,
          matches(RegExp(r'^\s+persist-credentials:\s*false\s*$', multiLine: true)));
      expect(RegExp(r'inputs\.ref').allMatches(job), hasLength(1));
    });

    test('both builds use the resolved commit', () {
      final steps = [
        for (final m in RegExp(r'scripts/fdroid-repro-build\.sh').allMatches(job))
          workflowStep(job, m.start),
      ];
      expect(steps, hasLength(2));
      for (final step in steps) {
        expect(step, contains(r'--ref "$BUILD_SHA"'));
        expect(step,
            matches(RegExp(r'^\s+BUILD_SHA:\s*\$\{\{\s*steps\.target\.outputs\.sha\s*\}\}\s*$',
                multiLine: true)));
        expect(step, isNot(contains('GITHUB_REF_NAME')));
      }
      expect(indexOf('id: target'), lessThan(indexOf('scripts/fdroid-repro-build.sh')));
    });

    test('resolves the checked-out commit to its hash',
        skip: _skipWithout(['git']), () {
      final dir = Directory.systemTemp.createTempSync('citta_dry_run_ref_');
      addTearDown(() => dir.deleteSync(recursive: true));
      _git(dir.path, ['init', '-q']);
      File('${dir.path}/a').writeAsStringSync('1');
      _git(dir.path, ['add', '.']);
      _git(dir.path, ['commit', '-q', '-m', 'one']);
      _git(dir.path, ['tag', '-a', 'v1.0.0', '-m', 'v1.0.0']);
      _git(dir.path, ['checkout', '-q', '--detach', 'v1.0.0']);
      final output = File('${dir.path}.output');
      addTearDown(() => output.existsSync() ? output.deleteSync() : null);
      final run = Process.runSync(
          _bash!, ['-e', '-c', _runScript(stepOf('id: target'))],
          workingDirectory: dir.path,
          environment: {
            'GITHUB_OUTPUT': output.path,
            'GIT_CONFIG_GLOBAL': '/dev/null',
            'GIT_CONFIG_NOSYSTEM': '1',
          });
      expect(run.exitCode, 0, reason: _reason(run));
      expect(_outputs(output)['sha'], _rev(dir.path, 'HEAD'),
          reason: 'the commit, not the annotated tag object');
      expect(run.stdout as String, contains('v1.0.0'));
    });
  });

  group('signing in a dry run', () {
    test('makes a throwaway key only when not publishing', () {
      final step = stepOf('id: throwaway');
      expect(_stepIf(step), r'${{ !inputs.publish }}');
      expect(step, isNot(contains('secrets.')));
      expect(step, isNot(contains('citta-release.jks')),
          reason: 'never the release keystore\'s path');
      expect(indexOf('id: throwaway'), lessThan(indexOf('--key-properties')));
      expect(step, isNot(matches(RegExp(r'-(?:store|key)pass\s'))),
          reason: 'pass the password through the environment, not argv');
      expect(step, contains('-storepass:env'));
    });

    test('checks the signer against the throwaway key only when not publishing',
        () {
      final step = stepOf('scripts/verify-release-key.sh');
      expect(
          step,
          matches(RegExp(
              r'^\s+CITTA_EXPECTED_CERT_SHA256:\s*'
              r'\$\{\{ !inputs\.publish && '
              r"steps\.throwaway\.outputs\.cert_sha256 \|\| '' \}\}\s*$",
              multiLine: true)),
          reason: 'empty when publishing, so the pinned release key applies');
    });

    test('removes the throwaway keystore with the release keystore', () {
      final wipe = stepOf('rm -rf /home/vagrant/build/com.hkadekar.citta');
      expect(wipe, contains(r'$RUNNER_TEMP/throwaway-release.jks'));
      final cleanup = workflowStep(job, job.lastIndexOf('citta-release.jks'));
      expect(_stepIf(cleanup), 'always()');
      expect(cleanup, contains(r'$RUNNER_TEMP/throwaway-release.jks'));
    });

    test('the throwaway key signs, and verify-release-key.sh accepts it',
        skip: _skipWithout(['keytool', 'openssl']), () {
      final dir = Directory.systemTemp.createTempSync('citta_dry_run_key_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final output = File('${dir.path}/output');
      final run = Process.runSync(
          _bash!, ['-e', '-c', _runScript(stepOf('id: throwaway'))],
          workingDirectory: dir.path,
          environment: {'RUNNER_TEMP': dir.path, 'GITHUB_OUTPUT': output.path});
      expect(run.exitCode, 0, reason: _reason(run));

      final sha = _outputs(output)['cert_sha256'];
      expect(sha, matches(RegExp(r'^[0-9a-f]{64}$')));
      final props = _outputs(File('${dir.path}/key.properties'));
      expect(props.keys,
          containsAll(['storeFile', 'storePassword', 'keyAlias', 'keyPassword']));
      expect(props['storeFile'], '${dir.path}/throwaway-release.jks');
      expect(props['storePassword'], isNot(contains(r'$')));
      expect(run.stdout as String, contains('::add-mask::${props['storePassword']}'));

      ProcessResult verify(String expected) =>
          Process.runSync('bash', [_verifyKeyScript, props['storeFile']!],
              environment: {
                'KEYSTORE_PASSWORD': props['storePassword']!,
                'KEY_ALIAS': props['keyAlias']!,
                'CITTA_EXPECTED_CERT_SHA256': expected,
              });
      final ok = verify(sha!);
      expect(ok.exitCode, 0, reason: _reason(ok));
      expect(ok.stdout as String, contains('NOT the Citta release key'),
          reason: 'a dry run\'s log must not claim the release key');
      final release = verify('');
      expect(release.exitCode, 1,
          reason: 'it is not the release key: ${_reason(release)}');
    });
  });

  group('dry run output', () {
    test('keeps the compare output and still fails on a mismatch', () {
      final script = _runScript(stepOf('apksigcopier compare'));
      expect(script, contains('set -o pipefail'));
      expect(script.indexOf('set -o pipefail'),
          lessThan(script.indexOf('apksigcopier compare')));
      expect(script,
          contains(r'| tee "release-check/apksigcopier-compare-$ABI.txt"'));
      expect(
          stepOf(r'scripts/fdroid-repro-build.sh --abi "$ABI" --ref "$BUILD_SHA" --out'),
          contains(r'--out "release-check/unsigned/app-$ABI-release.apk"'));
    });

    test('uploads both APKs and the compare output, briefly, when not publishing',
        () {
      final step = stepOf('name: release-dry-run-');
      expect(step, contains('actions/upload-artifact'));
      expect(_stepIf(step), r'${{ always() && !inputs.publish }}');
      expect(step, contains(r'name: release-dry-run-${{ matrix.abi }}'),
          reason: 'one artifact per leg; the names must differ');
      for (final path in [
        r'release-apk/app-${{ matrix.abi }}-release.apk',
        r'release-check/unsigned/app-${{ matrix.abi }}-release.apk',
        r'release-check/apksigcopier-compare-${{ matrix.abi }}.txt',
      ]) {
        expect(step, contains(path));
      }
      final days = RegExp(r'retention-days:\s*(\d+)').firstMatch(step);
      expect(days, isNotNull);
      expect(int.parse(days!.group(1)!), inInclusiveRange(1, 5));
    });
  });

  group('RELEASING.md', () {
    late String doc;
    setUpAll(() => doc = File(_releasingPath).readAsStringSync());

    test('explains the dry run', () {
      expect(doc, contains('## Release dry run'));
      expect(doc, contains('gh workflow run ci.yml --ref master'));
      expect(doc, contains('throwaway'));
      expect(doc, contains('release-pipeline.yml'));
    });

    test('lists the dry run before tagging', () {
      final checklist = doc.indexOf('## Release checklist');
      expect(checklist, isNonNegative);
      final dryRun = doc.indexOf('gh workflow run ci.yml', checklist);
      expect(dryRun, isNonNegative, reason: 'the checklist must run it');
      expect(dryRun, lessThan(doc.indexOf('git tag -a vX.Y.Z', checklist)));
    });
  });
}
