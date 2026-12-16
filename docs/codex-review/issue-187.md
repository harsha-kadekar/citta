# Codex review — issue #187

## Review: issue #187 — Localize color palette names

## Findings

- `/code-review` (7a), two nits:
  - **nit**: German `paletteClay` was "Ton", which can also read as "shade" or "sound" next to
    "Farbpalette". Fixed: "Lehm".
  - **nit**: long palette names can break mid-word in the picker on narrow phones. Not fixed. Text
    measurements put Tamil Ocean and Lavender at about 105px and Malayalam Lavender at about 100px,
    while an estimated 80px is left for the title of the selected row (the one with the check icon)
    on a 360dp-wide phone. The name wraps to a second line. Fixing it means changing the picker's
    padding for every language, which is outside this issue's plan.
- `codex review --uncommitted` (7b), run after the "Lehm" fix, reported no findings.

## Verification

- RED: with English-only keys and a stub that still returned the hardcoded name, the translation
  unit test and both `hi` widget tests (current value, picker) failed because English was shown.
- GREEN: `flutter test`: 1425 passed, 2 skipped. `flutter analyze`: no issues.
- `flutter gen-l10n` with `untranslated-messages-file` set wrote `{}`: 0 untranslated messages.
  `l10n.yaml` was then reverted.
- The "Lehm" fix is a wording change with no behaviour to revert-verify. Tests and analyze passed
  again after it.
- The codex pass left stray edits in `citta/analysis_options.yaml` and `citta/pubspec.lock`.
  `review-guard.sh` put both back, and neither is in the commit.
