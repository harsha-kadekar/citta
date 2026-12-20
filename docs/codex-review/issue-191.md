# Codex review — issue #191

## Review: issue #191 — Show quotes only in the selected app language

## Findings

- `/code-review` (7a), round 1:
  - **important**: on small phones the home card clips the top of a tall quote, and the translation
    had become larger (15px, line height 1.7, was 13px, 1.6). Fixed: 14px, line height 1.5. Measured
    with Roboto on the 69 bundled English translations, the larger style newly clipped 23 of them on
    a 360x740 screen; the new one clips none that fit before. On 360x640, 45 are clipped instead of
    36. Making the card scroll is outside this issue's plan.
  - **important**: an imported quote with a blank original showed no text when its language was the
    app's. Fixed: a blank original falls back to the translation.
  - **important**: the add-quote screen preselects Sanskrit, so a quote saved without changing the
    language is treated as Sanskrit. Not fixed: the approved plan leaves that screen unchanged.
- `codex review --uncommitted` (7b), run after those fixes, reported no findings.
- `/code-review`, round 2, reported no findings.

## Verification

- RED: with a stub rule and the old screens, the rule, language and text-style tests failed because
  the wrong text, or both texts, were shown.
- Both fixes were reverted temporarily: their new tests failed, and passed again once restored.
- GREEN: `flutter test`: 1481 passed, 2 skipped. `flutter analyze`: no issues.
- The codex pass left stray edits in `citta/analysis_options.yaml` and `citta/pubspec.lock`.
  `review-guard.sh` put both back, and neither is in the commit.
