# Codex review — issue #139

## Review: issue #139 — Quote source settings (ConfigModel.quoteSources) never filter quotes

## Findings

- None. Codex (`codex review --uncommitted`) found the quote-source filtering,
  the legacy id migration (`yoga_sutra` → `yoga_sutras`, `upanishad` →
  `upanishads`), the startup and import synchronization, and the runtime config
  sync all consistent, with focused tests, and reported no actionable defects.

## Verification

- This ran after the `/code-review` pass had been applied. That pass led to:
  - `AppState.updateConfig` and `mutateConfig` now push `quoteSources` to
    `QuoteService`.
  - `QuoteService.reloadUserQuotes` picks a new quote when the shown one was
    removed.
  - The bootstrapper and import tests use a fake bundle and assert the selected
    quote's source.
  - Each new regression test was seen failing before its fix and passing after.
- `flutter test`: all 932 tests pass.
- `flutter analyze`: no issues in the changed files. The 93 info-level
  `deprecated_member_use` notices are pre-existing and come from the local
  Flutter 3.50.1 SDK; CI pins 3.44.5.

---

## Review: issue #139 — follow-up after second `/code-review` pass

## Findings

- None. Codex found that the filter is wired through bootstrap, runtime config
  changes and the import resync, and that the legacy id migration is consistent
  and tested.

## Verification

- This ran after the second `/code-review` pass had been applied. That pass led
  to these changes:
  - A refresh no longer repeats the quote on screen once a small single-source
    pool has filled the recent history.
  - `addUserQuote` and `removeUserQuote` pick a new quote when the shown one is
    no longer eligible.
  - Import applies the new sources and reloads user quotes in one
    `reloadUserQuotes(enabledSources:)` call, so the quote is picked at most once.
  - `AppState.updateConfig` syncs the filter even when the save throws.
  - The `_makeQuote` test helper no longer uses the legacy `yoga_sutra` id.
  - Each new regression test was seen failing before its fix.
- `flutter test`: all 938 tests pass. `flutter analyze`: no issues in the
  changed files. The 93 pre-existing `deprecated_member_use` infos come from
  the local Flutter 3.50.1 SDK; CI pins 3.44.5.

---

## Review: issue #139 — follow-up after third `/code-review` pass

## Findings

- None. Codex found the filtering, the migration, startup and import sync, and
  runtime config updates correctly wired, and the focused tests pass.

## Verification

- This ran after the third `/code-review` pass had been applied. That pass led
  to these changes:
  - Every AppState config write (`updateConfig`, `mutateConfig`, `setLanguage`,
    `addTag`, `removeTag`) now goes through `_onConfigChanged`. That syncs the
    quote filter and notifies listeners, including when the save in
    `updateConfig` throws.
  - New `AppState.addUserQuote` notifies listeners. `AddQuoteScreen` uses it, so
    a quote that addUserQuote newly selects is shown.
  - Rejected: one finding asked for the empty-filter fallback to also apply when
    user quotes exist. The issue's acceptance criterion is "Quotes shown come
    only from the enabled sources (plus user-added quotes)", so when user quotes
    exist the pool stays user quotes only. The fallback applies only when
    nothing at all is eligible.
  - Each new regression test was seen failing before its fix.
- `flutter test`: all 942 tests pass. `flutter analyze`: no issues in the
  changed files. The 93 pre-existing `deprecated_member_use` infos come from
  the local Flutter 3.50.1 SDK; CI pins 3.44.5.
