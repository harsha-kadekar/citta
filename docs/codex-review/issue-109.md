# Codex review — issue #109

## Review: issue #109 — Verify no non-free transitive dependencies in the release APK

## Findings

- `/code-review` (7a) ran against the worktree diff
  (`git diff origin/master...HEAD`, staged changes and untracked files). It
  took ten passes before a pass came back clean, and every finding was in this
  issue's files. Fixed:
  1. The denylists were too narrow. Added the ads consent SDK, Maps/Places,
     the Facebook SDK (only `com.facebook.android`: Fresco, SoLoader and React
     Native are free), OneSignal, AppsFlyer, Adjust, Mixpanel, Amplitude,
     Datadog, New Relic, Instabug, App Center, Branch, Play Licensing, Flurry,
     Yandex/AppMetrica and Bugly. Dart entries now also match their federated
     packages, so `in_app_purchase` matches `in_app_purchase_android` and
     `sentry` matches `sentry_dio`.
  2. The "pubspec.lock not ignored" check relied on the developer's global
     excludes file. It now passes `-c core.excludesFile=`. Git being missing or
     failing returns null, never "not ignored". The check is skipped outside a
     git checkout.
  3. CI ran plain `flutter pub get`, which can rewrite a stale lock. Every
     pub get now uses `--enforce-lockfile`, and a test enforces this for any
     `flutter`/`dart` `pub`/`packages` `get`/`upgrade`/`downgrade` line.
  4. The release job didn't check the classpath of the build it publishes. It
     now runs the same two steps, right after its debug build, before the
     release build.
  5. A missing report made the CI check skip silently. CI now sets
     `CITTA_REQUIRE_CLASSPATH_REPORT=1`, so a missing report fails the step.
  6. A Gradle report with `FAILED` (unresolved) entries now fails the check.
     Dependency-constraint lines (`(c)`) are skipped, because a constraint puts
     nothing on the classpath.
  7. The CI self-check now looks only under `jobs:`. It ignores comment lines,
     splits steps by their indentation (so nested lists stay in the step),
     requires `working-directory: citta/android` on the report step, and
     rejects `if:` or `continue-on-error:` on the steps or the job.
  8. The global-excludes regression test now works with git older than 2.32
     (it sets `HOME`/`XDG_CONFIG_HOME` as well as `GIT_CONFIG_GLOBAL`) and in
     checkouts owned by another user (`safe.directory = *`).
  9. Skills: `fix-github-issues-parallel` now runs the pinned
     `pub get`. It and `fix-github-issue` say that a `pubspec.yaml` change
     commits the regenerated lock. `citta-ship` steps 4 and 5 now re-run the
     pinned `flutter-analyze`/`flutter-test` skills, because another Flutter
     would rewrite the committed lock.
- Accepted and documented in `docs/fdroid-dependency-audit.md`, not fixed:
  - Locally, the test trusts whatever classpath report is in `citta/build`,
    even an old one. CI always regenerates it.
  - A prebuilt AAR/JAR vendored inside a plugin doesn't appear in the Gradle
    report. `fdroid scanner` on the APK covers that case.
- `codex review --uncommitted --title "issue #109: Verify no non-free transitive dependencies in the release APK"`
  reported no findings. Its summary: "The changes consistently commit and
  enforce the lockfile, add CI runtime-classpath auditing, and provide tests
  for the new guard behavior. No actionable regressions were identified in
  the staged changes."

## Verification

- RED: before the change, the "pubspec.lock is committed" and "CI's build job
  writes the classpath report" tests failed for the expected reasons
  (`.gitignore` ignored the lock, and the step was missing).
- With the real report from
  `./gradlew -q app:dependencies --configuration releaseRuntimeClasspath`, the
  classpath test passes. Appending `com.google.firebase:firebase-analytics` to
  the report, or a `firebase_core:` entry to `pubspec.lock`, makes it fail.
- Every regression test was checked by reverting its fix:
  - plain `check-ignore` (global excludes)
  - the old `workflowJob` and `workflowStep` boundaries
  - exact-name-only Dart matching
  - counting `(c)` lines
  - `continue-on-error: true`, and the wrong `working-directory`

  Each reverted run failed, and each passed again once the fix was restored.
- `flutter pub get --enforce-lockfile` with the pinned Flutter 3.44.5 leaves
  the committed lock unchanged.
- `flutter test` (Flutter 3.44.5): 1105 tests passed. `flutter analyze`: no
  issues.
- One full run, on a machine with a load average above 50, failed
  `recovery_key_screen_test.dart` (no widget found within the test's timing).
  This change touches no app code. With normal load the file passed, and so
  did the full suite.
