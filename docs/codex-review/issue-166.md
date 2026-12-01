# Codex review — issue #166

## Review: issue #166 — Kannada statsDays shows the singular for a zero streak

## Findings

Round 1, `/code-review`:
- (nit) `citta/test/l10n/plural_forms_test.dart`: the all-locales guard covers only `statsDays`, and uses `statsDays(5)` as the plural. **Fixed:** added a comment stating that scope; other count strings keep their own per-locale tests.
- (pre-existing, out of scope) `citta/lib/l10n/app_kn.arb`: `settingsUserQuotes` is a fixed plural. The English template (`{count} user quotes`) isn't pluralized either, so the Kannada string matches it; not changed here.

Round 1, `codex review --uncommitted`: no findings.

Round 2, `/code-review`:
- (nit) The guard's `fr`/`ar` exemptions weren't checked, so a stale or mistyped entry could hide a locale. **Fixed:** the allowlist is now a map of locale to expected 0 form (`fr` → `jour`, `ar` → `يوم`), asserted before the scan. Verified that changing `fr` to `jours` fails with `exempt fr`.
- (nit) The file header's list of locales whose CLDR "one" covers 0 left out Kannada. **Fixed:** added `kn`.

Round 3, `/code-review`:
- (nit, low confidence) The guard used only `statsDays(5)` to detect a distinct plural, so a locale whose 5-form equals its singular (e.g. `one{X} few{Y} many{X}`) would be skipped. **Fixed:** a locale counts as having a distinct plural if any of 2, 5 or 11 differs from the singular. Re-verified RED with the Kannada fix stashed: the guard still reports `['kn']` only.

Round 4: `/code-review` reported no findings; `codex review --uncommitted` reported no findings.

## Verification

- RED: the new Kannada test failed at count=0 (`ದಿನ`), and the guard failed with `['kn']` only.
- GREEN: full suite passes (1080 passed, 1 skipped); `flutter analyze` reports no issues.
- #90 check: `flutter gen-l10n` with `untranslated-messages-file` set reported `{}` (0 untranslated); `l10n.yaml` reverted.
