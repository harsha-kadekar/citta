# Codex review — issue #134

## Review: issue #134 — 20 strings are still in English in 14 locales

## Findings

- `/code-review` (7a), round 1, 8 findings:
  - **important**: the new no-English-copies test passed for a locale that dropped a key entirely
    (null never equals the English value), although gen-l10n then shows English. Fixed: the #134
    group now asserts every `app_en.arb` key is present in every locale.
  - **important**: es/it/pt `historySelected` read "1 seleccionadas" / "1 selezionate" /
    "1 selecionadas". Fixed with count-neutral forms ("Seleccionadas: {count}" and so on).
  - **nit**: it/pt `settingsMusicNone` was feminine next to a masculine file noun and "Selected"
    value. Fixed: "Nessuno" / "Nenhum".
  - **nit**: ar minute strings had no plural forms. Fixed with ICU plurals for
    `settingsDurationMinutes` and `settingsIntervalEvery`.
  - **nit**: the non-Latin-script locale list was hand-maintained, so a new locale would silently
    skip the stray-English check. Fixed: a test now requires every locale file to be classified as
    Latin or non-Latin script.
  - **nit**: new Tulu strings used the Kannada pronoun ನಿಮ್ಮ. Fixed in the strings this PR adds
    (ಇರೆನ). The older Tulu strings are unchanged and flagged for native-speaker review.
  - **nit**: the ru tag hint used an adverb. Fixed: "сосредоточенность".
  - **pre_existing**: ru/ar `statsDays` lack the few/many/two forms. Out of scope, left as is.
- `codex review --uncommitted`, round 1: no findings.
- `/code-review`, round 2, 5 findings:
  - **important**: es/it/pt "1 minutos" and count-sensitive `settingsUserQuotes` /
    `historyDeleteConfirm` (also ar and gu). Fixed with ICU plurals.
  - **nit**: ru `settingsIntervalEvery` read "Каждые 1 мин". Fixed with an ICU plural.
  - **nit**: the Latin-word regex `[A-Za-z]{2,}` missed single-letter leftovers. Fixed:
    `[A-Za-z]+`. The suggestion to detect partial English copies in Latin-script locales was not
    done, because no reliable heuristic separates them from genuine loanwords. It's a known gap.
  - **nit**: ur mixed the loanword ایکسپورٹ with the native درآمد. Fixed: the new strings use
    برآمد to pair with درآمد. The older export-choice strings are unchanged.
- `codex review --uncommitted`, round 2: no findings.
- `/code-review`, round 3, 4 findings:
  - **important**: pt and gu `settingsUserQuotes(0)` rendered the singular, because gen-l10n maps
    `=1` to `one` and the CLDR `one` category covers 0 in pt and gu. Fixed with explicit `=0`
    branches.
  - **pre_existing**: fr "{count} minutes" read "1 minutes" and was on the allowlist. Fixed with an
    ICU plural and removed from the allowlist.
  - **nit**: ru `historyDeleteConfirm` read "Удалить сессии (1)?". Fixed with one/few/many/other.
  - **nit**: the ICU-stripping regex didn't handle `selectordinal` or `offset:`. Widened.
- `codex review --uncommitted`, round 3: no findings.
- `/code-review`, round 4, 1 finding:
  - **nit**: pt `settingsDurationMinutes(0)` read "0 minuto" (reachable through an imported config).
    Fixed with `=0` branches for pt `settingsDurationMinutes`, plus pt and gu
    `historyDeleteConfirm` for consistency.

## Verification

- RED: the new #134 equality test failed for the 14 affected locales and listed the 863 copied
  (locale, key) pairs. The non-Latin stray-English test also failed for kok/mai/or/tcy
  `notesHint`, a truncated English copy ("Write about your experience...") that the equality check
  can't see.
- Missing-key regression: deleting `settingsBgMusic` from `app_es.arb` made the new assertion fail
  ("es is missing 1 key(s)"). Restoring it made the test pass.
- Stray-English regression: putting tcy `notesHint` back to the truncated English made the
  non-Latin test fail on exactly that key.
- Plural regressions: `test/l10n/plural_forms_test.dart` failed before each plural fix ("0 citação
  própria", "0 પોતાનું અવતરણ", "1 minutes", "Удалить сессии (1)?", "0 minuto") and passes after.
- `flutter gen-l10n` with `untranslated-messages-file` reports `{}` (0 untranslated). `l10n.yaml`
  was reverted.
- Full suite: 1003 passed, 1 skipped. `flutter analyze`: no issues (Flutter 3.44.5).
