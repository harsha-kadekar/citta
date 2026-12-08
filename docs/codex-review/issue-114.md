# Codex review — issue #114

## Review: issue #114 — Add translated store listings for supported locales

## Findings

No findings. Codex (`codex review --uncommitted`) checked the 26 translated
listings, the new checks in `citta/test/platform/fastlane_metadata_test.dart`
and the Play upload steps in `docs/RELEASING.md`, and found them consistent.

Four earlier `/code-review` rounds (7a) had already led to these changes
before codex ran:

- Listing directories use Google Play's listing codes where Play has the
  language (checked against Play's "Translate and localize your app" list).
  The `as`, `kok`, `mai`, `or`, `sa` and `tcy` listings use the app code and
  are F-Droid only. Hebrew lives in `he`, the code F-Droid apps use. The Play
  upload in RELEASING.md works on a `mktemp -d` copy, removes the six
  F-Droid-only directories and renames `he` to `iw-IL`. The test checks the
  `rm` line against the list of unsupported locales and checks for the
  rename.
- Translation checks: each listing differs from en-US and has no en-US
  sentence copied word for word. Non-Latin locales must be mostly in their own
  script. Latin-script locales (de, es, fr, it, pt) must not reuse most of
  the en-US vocabulary. Every locale must be in exactly one of these two
  groups.
- Drift checks: each full description has the en-US numbers section by
  section (native digits count), the same `<b>` headings, the same number of
  `•` bullets and the same paragraph breaks. The en-US numbers are already
  checked against the app.
- The summary check also catches sentence punctuation from non-Latin scripts
  (danda, `。`, `۔`) and a full stop after a non-Latin word, which
  `fdroid lint`'s ASCII-only rule misses.
- The en-US texts are read inside the tests, so a missing en-US file gives a
  clear failure instead of breaking the whole test file at load time.
- RELEASING.md's release checklist points the Google Play step at the
  filtered upload copy. It also says that changelogs and images are en-US
  only.

## Verification

- `flutter test test/platform/fastlane_metadata_test.dart`: 155 tests pass.
- Full `flutter test`: 1278 pass. `encryption_section_test.dart` failed twice
  in full-suite runs, but passed alone and on re-runs. It isn't touched by
  this issue.
- `flutter analyze`: no issues.
- I broke each new guard on purpose and checked that its test fails: a removed
  bullet, numbers swapped between sections, a missing `rm` path, a missing
  Hebrew rename, a full stop after a combining mark, and a locale missing
  from both script groups.
