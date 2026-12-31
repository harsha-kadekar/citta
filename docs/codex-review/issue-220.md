# Codex review — issue #220

## Review: issue #220 — A custom bell goes silent after the app's cache is cleared

## Findings

`/code-review` (7a), round 1, four findings, all fixed:

- **Clearing file_picker's cache after a pick could delete a file still in use.** If the
  startup move of a 0.4.1 cache file failed, the config kept pointing into file_picker's
  cache, and the next pick's `clearTemporaryFiles()` deleted it. Fixed by not clearing
  file_picker's cache at all; the picked file is only copied.
- **One failed documents-folder lookup broke custom audio for the session.**
  `CustomAudioStore` kept the `storageService.basePath` future, so a failed lookup (which
  `StorageService` retries) was kept for good. Fixed: the store takes a
  `Future<String> Function()` and asks for the folder each time.
- **A corrupt config.json made startup delete every stored audio file.** `loadConfig`
  falls back to defaults, and the startup prune ran against them. Fixed by dropping the
  startup prune; unused files are pruned at the next bell or music change and after an
  import.
- **Very long file names could no longer be picked.** The copy's name prefix pushed names
  near 255 bytes over the limit. Fixed by keeping at most 100 characters of the picked
  name (with its extension).

## Verification

- Regression tests: `custom_audio_store_test.dart` ("a very long file name still imports,
  kept under 255 bytes", "works after an earlier lookup of the folder failed"),
  `app_bootstrapper_test.dart` ("a corrupt config does not delete the stored audio files"),
  and `settings_sections_test.dart` (the picked-music test checks file_picker's cache is
  not cleared).
- Each test was confirmed to fail with its fix temporarily reverted (all four reverted
  together: exactly these four tests failed), then to pass with the fixes restored.
- Full suite (1772 tests) and `flutter analyze` (no issues) green on the pinned Flutter.

---

## Follow-up: `/code-review` round 2

## Findings

- **Overlapping prunes could delete a just-picked copy (fixed).** An older prune still
  listing the folder could see a newer prune take the copy out of the pending set, and
  delete it although the saved config uses it. This can happen in normal use (two quick
  bell changes). Fixed: `CustomAudioStore.prune` runs prunes one at a time, in call order.
- **A failed config save after a pick leaves the copy behind (known gap, not fixed).**
  If `saveConfig` throws after `importPicked` copied the file, the copy stays pending for
  the rest of the session, and the error goes unhandled, because the settings call sites
  don't await `mutateAudioConfig`. That is how every `mutateConfig` call site already
  behaves. It needs a storage failure first, so under the scope rule it is recorded as a
  follow-up: the orphan is deleted at the first bell or music change after the next start.

## Verification

- Regression test `custom_audio_store_test.dart` "overlapping prunes keep a copy the newer
  config uses": failed before the fix (the copy was deleted) and passes after it.
- Full suite (1773 tests) and `flutter analyze` (no issues) green on the pinned Flutter.

---

## Follow-up: `/code-review` round 3

## Findings

- **Copies of picked audio were included in Android Auto Backup (fixed, regression).**
  The store lives in `app_flutter/custom_audio/`, which Auto Backup includes, while
  file_picker's cache copy never was. One large music file could push the app past the
  25 MB backup quota and stop backups of sessions and config too. Fixed: the manifest now
  sets `android:fullBackupContent="@xml/backup_rules"` (Android 11 and lower) and
  `android:dataExtractionRules="@xml/data_extraction_rules"` (Android 12+, cloud backup
  and device transfer). Each one excludes only `domain="root" path="app_flutter/custom_audio/"`,
  so everything else is backed up as before. After a restore, Settings shows "File missing"
  and the default bell plays. PRIVACY.md now says a copy is kept in app storage, deleted
  when another sound is chosen, and left out of Android backups.
- **Absolute paths break if the app's data path changes, for example on a restore into
  another user or profile (known gap, not fixed).** The config stores absolute paths into
  `custom_audio/`. Since the copies are no longer backed up, a restore never brings back a
  file for prune to delete, so the data-loss part is gone. What's left is the expected
  "File missing" state. It needs a restore to a different data path, so it is recorded as
  a follow-up rather than switching to relative paths here.

## Verification

- New `test/platform/backup_rules_test.dart`: failed before the change (no attributes,
  no rule files) and passes after it.
- `flutter build apk --debug` on the pinned Flutter built cleanly with the new manifest
  attributes and XML resources. The build's automatic `gradle.properties` migration was
  reverted and is not part of the change.
- Full suite (1776 tests) and `flutter analyze` (no issues) green.

---

## Follow-up: `/code-review` round 4 and `codex` round 1

## Findings

- `/code-review` round 4: no findings.
- `codex review --uncommitted`, [P2]: **copies moved at startup stayed pending (fixed,
  regression).** `adoptExternalFiles` makes its copies through `importPicked`, which marks
  them pending. With the startup prune removed in round 1, nothing marked them saved, so if
  the user's first audio change removed or replaced that sound, the copy survived every
  prune for the rest of that run. Fixed: the new `CustomAudioStore.markSaved(config)` takes
  the saved config's copies out of the pending set without deleting anything. The
  bootstrapper calls it after saving the adopted config, and `prune` uses it too.

## Verification

- Regression test `app_bootstrapper_test.dart` "a moved file is deleted once the user
  replaces that sound": failed before the fix (the file survived the prune) and passes
  after it.
- Full suite (1777 tests) and `flutter analyze` (no issues) green.

---

## Follow-up: final passes

## Findings

- `codex review --uncommitted`, round 2: "No actionable regressions were identified."
- `/code-review` round 5 (after the `markSaved` fix): no findings.

## Verification

- Full suite (1777 tests) and `flutter analyze` (no issues) green on the pinned Flutter.
