import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #109: F-Droid rejects apps that ship proprietary libraries (Google
// Play Services, Firebase, Play Core, crash reporters, analytics, ads). The
// audit in docs/fdroid-dependency-audit.md found none; these tests keep it
// that way by checking the resolved dependencies against a denylist.
//
// The denylist only catches the known non-free groups. F-Droid's own
// `fdroid scanner` stays the authoritative check before a submission (see
// the audit doc for how to run it).

// `flutter test` runs with citta/ as the working directory.
const _pubspecLock = 'pubspec.lock';
const _ciWorkflow = '../.github/workflows/ci.yml';
// The release job's steps, called from ci.yml (issue #178).
const _releaseWorkflow = '../.github/workflows/release-pipeline.yml';

/// The output of
/// `./gradlew -q app:dependencies --configuration releaseRuntimeClasspath`,
/// run from citta/android. Only present after CI's build job (or a manual
/// run) writes it; the test that reads it skips otherwise.
const _classpathReport = 'build/release-runtime-classpath.txt';

/// Set to 1 by CI's check steps: the classpath test then fails, rather than
/// skips, when [_classpathReport] is missing.
const _requireReport = 'CITTA_REQUIRE_CLASSPATH_REPORT';

/// Maven groups that are non-free or proprietary. A group matches itself
/// and its subgroups (`com.google.android.gms` matches
/// `com.google.android.gms.foo`), but not a longer name sharing the prefix.
const nonFreeMavenGroups = [
  'com.google.android.gms', // Google Play Services
  'com.google.firebase', // Firebase (incl. Crashlytics, Analytics)
  'com.google.android.play', // Play Core, review, in-app update, asset delivery
  'com.google.android.datatransport', // Firebase/GMS telemetry transport
  'com.google.android.recaptcha',
  'com.google.mlkit',
  'com.google.android.ads',
  'com.google.android.ump', // ads consent SDK
  'com.google.android.libraries', // Maps, Places, Google ID SDKs
  'com.google.ads', // incl. the IMA SDK
  'com.android.billingclient', // Play Billing
  'com.android.installreferrer', // Play Install Referrer
  'com.crashlytics',
  'io.fabric',
  'com.huawei.hms',
  'com.huawei.agconnect',
  'io.sentry',
  'com.bugsnag',
  // Not all of com.facebook: Fresco, SoLoader and React Native are free.
  'com.facebook.android', // Facebook SDK
  'com.onesignal',
  'com.appsflyer',
  'com.adjust',
  'com.mixpanel',
  'com.amplitude',
  'com.datadoghq',
  'com.newrelic',
  'com.instabug',
  'com.microsoft.appcenter',
  'io.branch',
  'com.google.android.vending', // Play Licensing
  'com.flurry',
  'com.yandex.android', // AppMetrica, Yandex ads
  'io.appmetrica',
  'com.tencent.bugly',
];

/// Dart packages that pull in the groups above (or are tracking/ads SDKs
/// themselves). An entry matches that package and its federated
/// implementation packages (`in_app_purchase` matches
/// `in_app_purchase_android`). An entry ending in `_` matches every package
/// with that prefix (`firebase_` matches `firebase_core`, ...).
const nonFreeDartPackages = [
  'firebase_',
  'cloud_firestore',
  'cloud_functions',
  'google_mobile_ads',
  'google_sign_in',
  'google_maps_flutter',
  'google_mlkit_',
  'google_ml_kit',
  'in_app_purchase',
  'in_app_review',
  'play_install_referrer',
  'sentry',
  'bugsnag_flutter',
  'google_api_availability',
  'facebook_app_events',
  'flutter_facebook_auth',
  'onesignal_flutter',
  'appsflyer_sdk',
  'mixpanel_flutter',
  'amplitude_flutter',
  'huawei_',
];

final _mavenCoordinate = RegExp(
    r'(?<![\w.-])([A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)+):([A-Za-z0-9_.-]+)');

/// Every `group:artifact` in a Gradle dependency [report] whose group is in
/// [nonFreeMavenGroups], in order of appearance, without duplicates. Lines
/// ending in `(c)` are dependency constraints, not dependencies, and are
/// skipped: a constraint puts nothing on the classpath.
List<String> nonFreeMavenCoordinates(String report) {
  final dependencies = report
      .split('\n')
      .where((line) => !line.trimRight().endsWith('(c)'))
      .join('\n');
  final found = <String>{};
  for (final m in _mavenCoordinate.allMatches(dependencies)) {
    final group = m.group(1)!;
    if (nonFreeMavenGroups.any((g) => group == g || group.startsWith('$g.'))) {
      found.add('$group:${m.group(2)}');
    }
  }
  return found.toList();
}

/// The package names in a `pubspec.lock` [lock]: the keys directly under
/// the top-level `packages:` map.
List<String> lockedPackages(String lock) {
  final names = <String>[];
  var inPackages = false;
  for (final line in lock.split('\n')) {
    if (RegExp(r'^\S').hasMatch(line)) {
      inPackages = RegExp(r'^packages:\s*$').hasMatch(line);
      continue;
    }
    if (!inPackages) continue;
    final name = RegExp(r'^  ([A-Za-z0-9_]+):\s*$').firstMatch(line);
    if (name != null) names.add(name.group(1)!);
  }
  return names;
}

/// The names in [packages] that [nonFreeDartPackages] denies.
List<String> nonFreePackages(Iterable<String> packages) => packages
    .where((p) => nonFreeDartPackages.any((d) =>
        d.endsWith('_') ? p.startsWith(d) : p == d || p.startsWith('${d}_')))
    .toList();

/// Runs git, or returns null if git isn't installed.
ProcessResult? _git(List<String> args, {Map<String, String>? environment}) {
  try {
    return Process.runSync('git', args, environment: environment);
  } on ProcessException {
    return null;
  }
}

/// Whether the repository's own ignore rules (the committed `.gitignore`
/// files and `.git/info/exclude`) ignore [path], leaving out the user's
/// global excludes file, which isn't part of the repository. Null if git
/// is missing or fails, so a broken check never reads as "not ignored".
bool? ignoredByRepoRules(String path, {Map<String, String>? environment}) {
  final result = _git(
    ['-c', 'core.excludesFile=', 'check-ignore', '-q', '--no-index', path],
    environment: environment,
  );
  return switch (result?.exitCode) {
    0 => true,
    1 => false,
    _ => null,
  };
}

/// [workflow] without its comment lines.
String _uncommented(String workflow) => workflow
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('#'))
    .join('\n');

/// Whether the working directory is inside a git checkout (it isn't in a
/// source tarball or a `git archive` export).
final _inGitCheckout =
    _git(['rev-parse', '--is-inside-work-tree'])?.exitCode == 0;

/// The body of the job [name] under the top-level `jobs:` key of a GitHub
/// Actions [workflow], without comment lines, or '' if there is none. The
/// job ends at the next job key or top-level key, so a comment between jobs
/// doesn't cut it short, and a commented-out step doesn't count as present.
String workflowJob(String workflow, String name) {
  final uncommented = _uncommented(workflow);
  final jobs = RegExp(r'^jobs:', multiLine: true).firstMatch(uncommented);
  if (jobs == null) return '';
  final start = RegExp('^  ${RegExp.escape(name)}:', multiLine: true)
      .allMatches(uncommented, jobs.end)
      .firstOrNull;
  if (start == null) return '';
  final next = RegExp(r'^(?:  [\w-]+:|\S)', multiLine: true)
      .allMatches(uncommented, start.end)
      .map((m) => m.start)
      .firstWhere((_) => true, orElse: () => uncommented.length);
  return uncommented.substring(start.start, next);
}

/// The step of a workflow [job] body that contains [index]: from the `- `
/// that starts it to the next step (or the end of the job). Steps are the
/// list items at the indentation of the first item after `steps:`, so a
/// list nested inside a step doesn't end it.
String workflowStep(String job, int index) {
  final steps =
      RegExp(r'^\s*steps:\s*\n(\s*)- ', multiLine: true).firstMatch(job);
  if (steps == null) return '';
  final indent = steps.group(1)!;
  final starts = RegExp('^$indent- ', multiLine: true)
      .allMatches(job)
      .map((m) => m.start)
      .toList();
  final start = starts.lastWhere((s) => s <= index, orElse: () => 0);
  final end = starts.firstWhere((s) => s > index, orElse: () => job.length);
  return job.substring(start, end);
}

final _classpathStep = RegExp(r'\./gradlew -q app:dependencies --configuration '
    r'releaseRuntimeClasspath > \.\./build/release-runtime-classpath\.txt');
const _checkStep = 'flutter test test/platform/nonfree_dependencies_test.dart';

void main() {
  group('nonFreeMavenCoordinates', () {
    test('flags non-free groups inside a Gradle dependency tree', () {
      const report = '''
releaseRuntimeClasspath - Runtime classpath of '/release'.
+--- project :some_plugin
|    +--- com.google.android.gms:play-services-base:18.5.0
|    |    \\--- com.google.android.gms:play-services-basement:18.4.0 -> 18.5.0 (*)
|    \\--- com.google.firebase:firebase-analytics:22.1.0
\\--- com.google.android.play:review:2.0.1
''';
      expect(nonFreeMavenCoordinates(report), [
        'com.google.android.gms:play-services-base',
        'com.google.android.gms:play-services-basement',
        'com.google.firebase:firebase-analytics',
        'com.google.android.play:review',
      ]);
    });

    test('flags subgroups of a denied group', () {
      expect(
        nonFreeMavenCoordinates(
            '+--- com.google.mlkit.vision:barcode-scanning:17.0.0'),
        ['com.google.mlkit.vision:barcode-scanning'],
      );
    });

    test('ignores the free Google and AndroidX libraries Citta ships', () {
      const report = '''
+--- com.google.guava:guava:33.0.0-android
+--- com.google.crypto.tink:tink-android:1.21.0
+--- com.google.code.gson:gson:2.13.2
+--- com.google.errorprone:error_prone_annotations:2.41.0
+--- com.google.code.findbugs:jsr305:3.0.2
+--- androidx.media3:media3-exoplayer:1.4.1
+--- project :flutter_secure_storage
''';
      expect(nonFreeMavenCoordinates(report), isEmpty);
    });

    test('flags proprietary SDKs outside Play Services and Firebase', () {
      const report = '''
+--- com.google.android.ump:user-messaging-platform:3.0.0
+--- com.google.android.libraries.places:places:4.0.0
+--- com.facebook.android:facebook-core:17.0.0
+--- io.branch.sdk.android:library:5.12.0
''';
      expect(nonFreeMavenCoordinates(report), [
        'com.google.android.ump:user-messaging-platform',
        'com.google.android.libraries.places:places',
        'com.facebook.android:facebook-core',
        'io.branch.sdk.android:library',
      ]);
    });

    test('ignores free Facebook libraries', () {
      const report = '''
+--- com.facebook.soloader:soloader:0.11.0
+--- com.facebook.fresco:fresco:3.1.3
''';
      expect(nonFreeMavenCoordinates(report), isEmpty);
    });

    test('ignores dependency constraints, which add nothing', () {
      const report = '''
+--- androidx.core:core:1.13.1
|    \\--- com.google.android.gms:play-services-basement:18.5.0 (c)
''';
      expect(nonFreeMavenCoordinates(report), isEmpty);
    });

    test('ignores a group that only shares a denied prefix', () {
      expect(
        nonFreeMavenCoordinates('+--- com.google.android.gmsfoo:bar:1.0'),
        isEmpty,
      );
    });
  });

  group('lockedPackages', () {
    test('lists the keys under packages:, not nested fields', () {
      const lock = '''
# Generated by pub
packages:
  firebase_core:
    dependency: "direct main"
    description:
      name: firebase_core
      url: "https://pub.dev"
    source: hosted
    version: "3.0.0"
  provider:
    dependency: "direct main"
    description:
      name: google_mobile_ads
    source: hosted
    version: "6.1.5"
sdks:
  dart: ">=3.2.0 <4.0.0"
  in_app_review: ">=1.0.0"
''';
      expect(lockedPackages(lock), ['firebase_core', 'provider']);
    });
  });

  group('nonFreePackages', () {
    test('flags denied names and prefixes, and nothing else', () {
      expect(
        nonFreePackages([
          'firebase_core',
          'firebase_analytics',
          'google_mobile_ads',
          'in_app_review',
          'sentry_flutter',
          'provider',
          'just_audio',
          'flutter_secure_storage',
          'not_sentry',
          'sentryish',
          'in_app_reviewer',
        ]),
        [
          'firebase_core',
          'firebase_analytics',
          'google_mobile_ads',
          'in_app_review',
          'sentry_flutter',
        ],
      );
    });

    test('flags crash-reporting and tracking SDK packages', () {
      expect(
        nonFreePackages([
          'sentry',
          'sentry_dio',
          'bugsnag_flutter',
          'onesignal_flutter',
          'google_api_availability',
          'flutter_facebook_auth',
          'in_app_purchase_android',
          'google_sign_in_android',
          'google_maps_flutter_android',
          'cloud_firestore_platform_interface',
        ]),
        [
          'sentry',
          'sentry_dio',
          'bugsnag_flutter',
          'onesignal_flutter',
          'google_api_availability',
          'flutter_facebook_auth',
          'in_app_purchase_android',
          'google_sign_in_android',
          'google_maps_flutter_android',
          'cloud_firestore_platform_interface',
        ],
      );
    });
  });

  group('workflowJob', () {
    const workflow = '''
on:
  release:
    types: [published]
jobs:
  build:
    steps:
      - run: echo build
  # The release job publishes.
      - run: echo still build
  release:
    steps:
      # - run: echo disabled
      - run: echo release
''';

    test('runs to the next job key, past a comment between jobs', () {
      expect(workflowJob(workflow, 'build'), contains('echo still build'));
      expect(workflowJob(workflow, 'build'), isNot(contains('echo release')));
    });

    test('drops commented-out steps', () {
      final release = workflowJob(workflow, 'release');
      expect(release, contains('echo release'));
      expect(release, isNot(contains('echo disabled')));
    });

    test('finds the job under jobs:, not a same-named trigger', () {
      expect(workflowJob(workflow, 'release'), contains('echo release'));
      expect(workflowJob(workflow, 'release'), isNot(contains('published')));
    });

    test('is empty for a missing job', () {
      expect(workflowJob(workflow, 'deploy'), isEmpty);
    });
  });

  group('workflowStep', () {
    const job = '''
  build:
    steps:
      - name: Check
        run: flutter test
      - name: Next
        env:
          X: "1"
''';

    test('stops at the next step', () {
      final step = workflowStep(job, job.indexOf('flutter test'));
      expect(step, contains('name: Check'));
      expect(step, isNot(contains('X: "1"')));
    });

    test('keeps a list nested inside the step', () {
      const nested = '''
  build:
    steps:
      - name: Check
        with:
          files:
            - a
            - b
        env:
          X: "1"
      - name: Next
''';
      final step = workflowStep(nested, nested.indexOf('name: Check'));
      expect(step, contains('X: "1"'));
      expect(step, isNot(contains('name: Next')));
    });

    test('runs to the end of the job for the last step', () {
      expect(workflowStep(job, job.indexOf('name: Next')), contains('X: "1"'));
    });
  });

  group('Citta dependencies', () {
    test(
      'pubspec.lock is committed, so F-Droid\'s scanner finds a lock',
      () {
        // fdroid scanner fails a pubspec.yaml that has no pubspec.lock next
        // to it ("dependency file without lock").
        expect(ignoredByRepoRules(_pubspecLock), isFalse,
            reason: 'citta/.gitignore must not ignore pubspec.lock');
        expect(
          _git(['ls-files', '--error-unmatch', _pubspecLock])?.exitCode,
          0,
          reason: 'citta/pubspec.lock must be tracked by git',
        );
      },
      skip: _inGitCheckout ? false : 'not a git checkout',
    );

    test(
      'a global excludes file listing pubspec.lock doesn\'t count',
      () {
        final dir = Directory.systemTemp.createTempSync('citta_gitignore');
        addTearDown(() => dir.deleteSync(recursive: true));
        final excludes = File('${dir.path}/ignore')
          ..writeAsStringSync('pubspec.lock\n');
        final config = File('${dir.path}/gitconfig')
          // safe.directory keeps git working in a checkout owned by
          // another user, which the real global config may have allowed.
          ..writeAsStringSync('[core]\n\texcludesFile = ${excludes.path}\n'
              '[safe]\n\tdirectory = *\n');
        // GIT_CONFIG_GLOBAL needs git 2.32+; older git reads $HOME/.gitconfig.
        config.copySync('${dir.path}/.gitconfig');
        final env = {
          'GIT_CONFIG_GLOBAL': config.path,
          'HOME': dir.path,
          'XDG_CONFIG_HOME': dir.path,
        };
        // The global rule really applies to plain git...
        expect(
          _git(['check-ignore', '-q', '--no-index', _pubspecLock],
                  environment: env)
              ?.exitCode,
          0,
        );
        // ...but not to the repository's own rules.
        expect(ignoredByRepoRules(_pubspecLock, environment: env), isFalse);
      },
      skip: _inGitCheckout ? false : 'not a git checkout',
    );

    test('pubspec.lock locks no non-free package', () {
      final packages = lockedPackages(File(_pubspecLock).readAsStringSync());
      expect(packages, contains('flutter_secure_storage'),
          reason: 'pubspec.lock was not parsed');
      expect(nonFreePackages(packages), isEmpty);
    });

    test(
      'release runtime classpath has no non-free dependency',
      () {
        final report = File(_classpathReport).readAsStringSync();
        expect(report, contains('releaseRuntimeClasspath'),
            reason: '$_classpathReport is not a Gradle dependency report');
        expect(report, contains('io.flutter:flutter_embedding_release'),
            reason: '$_classpathReport lists no dependencies');
        // Gradle still exits 0 when an entry fails to resolve, and lists
        // nothing under it, so its dependencies would go unchecked.
        expect(report, isNot(contains(' FAILED')),
            reason: '$_classpathReport has unresolved dependencies');
        expect(nonFreeMavenCoordinates(report), isEmpty);
      },
      // CI sets CITTA_REQUIRE_CLASSPATH_REPORT, so a report that went
      // missing there fails instead of skipping.
      skip: File(_classpathReport).existsSync() ||
              Platform.environment[_requireReport] == '1'
          ? false
          : 'no classpath report; from citta/android run `./gradlew -q '
              'app:dependencies --configuration releaseRuntimeClasspath '
              '> ../$_classpathReport` first',
    );

    for (final (job, path) in [
      ('build', _ciWorkflow),
      ('release', _releaseWorkflow),
    ]) {
      test('CI\'s $job job writes the classpath report and checks it', () {
        final body = workflowJob(File(path).readAsStringSync(), job);
        expect(body, isNotEmpty, reason: 'no $job job in $path');
        final report = body.indexOf(_classpathStep);
        final check = body.indexOf(_checkStep);
        expect(report, isNot(-1),
            reason: 'the $job job must write $_classpathReport');
        expect(check, isNot(-1),
            reason: 'the $job job must run nonfree_dependencies_test.dart');
        expect(report, lessThan(check),
            reason: 'the report must be written before the test reads it');
        expect(
          workflowStep(body, check),
          matches(RegExp('^\\s*$_requireReport:\\s*(1|"1"|\'1\')\\s*\$',
              multiLine: true)),
          reason: 'the check step must set $_requireReport=1, so a missing '
              'report fails instead of skipping',
        );
        expect(workflowStep(body, report),
            contains('working-directory: citta/android'),
            reason: 'the report step must run ./gradlew from citta/android');
        expect(body,
            isNot(matches(RegExp(r'^    continue-on-error:', multiLine: true))),
            reason: 'the $job job must fail when the check fails');
        for (final step in [
          workflowStep(body, report),
          workflowStep(body, check),
        ]) {
          expect(
              step,
              isNot(matches(
                  RegExp(r'^\s*(if|continue-on-error):', multiLine: true))),
              reason: 'the classpath steps must always run and block the job');
        }
      });
    }

    test('CI installs exactly the committed pubspec.lock', () {
      // Plain `flutter pub get` rewrites an out-of-date lock, and the checks
      // above would then read a lock that isn't the one F-Droid builds.
      final gets = RegExp(r'(?:flutter|dart) (?:pub|packages) '
              r'(?:get|upgrade|downgrade)[^\n]*')
          .allMatches(_uncommented([_ciWorkflow, _releaseWorkflow]
              .map((p) => File(p).readAsStringSync())
              .join('\n')))
          .map((m) => m.group(0)!)
          .toList();
      expect(gets, isNotEmpty);
      for (final get in gets) {
        // An upgrade/downgrade step never matches, so it fails too.
        expect(get, matches(RegExp(r' get\b.*--enforce-lockfile')),
            reason: '"$get" may rewrite pubspec.lock');
      }
    });
  });
}
