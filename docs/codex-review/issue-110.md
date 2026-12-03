# Codex review — issue #110

## Review: issue #110 — Pin the Flutter SDK version for reproducible source builds

## Findings

- None. Codex (`codex review --uncommitted`) found the draft F-Droid recipe
  in `docs/fdroid-build.md` and its tests in
  `citta/test/platform/flutter_version_pin_test.dart` consistent. It also ran
  the Flutter pin test file and it passed.

## Verification

- This ran after eight `/code-review` passes, the last one clean. Those
  passes led to:
  - The recipe's `awk` reads the pin only in the form the wrapper accepts:
    `flutter = "x.y.z"` with both quotes, in `[tools]`, with the same
    table-header rule. It uses `[ \t]` instead of POSIX classes and was
    checked under mawk and busybox awk.
  - The recipe fails the build unless the pin is an exact `x.y.z`, and when
    the tag can't be checked out. The `grep` and the checkout end in
    `|| exit 1`, and tests run them with and without `bash -e`.
  - The tests run the prebuild the way fdroidserver's `prepare_source` does
    (`; `-joined under `bash -e -u -o pipefail`). They use versions other than
    the real pin, so a hardcoded tag in the recipe fails them.
  - The check that only the srclib's `flutter`/`dart` runs catches calls from
    PATH, other paths, `\flutter` and redirections. The recipe-list reader
    throws on forms it can't read instead of skipping commands.
  - `pub get --enforce-lockfile` runs again in `build`. The doc states that
    the first F-Droid tag needs `citta/pubspec.lock` committed (#109).
- Each new regression test was seen failing before its fix and passing after
  it.
- `flutter test` (3.44.5, through `scripts/flutter-pinned.sh`): all tests
  pass. `flutter analyze`: no issues.
