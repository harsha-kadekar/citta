# Codex review — issue #169

## Review: issue #169 — Add phone screenshots to the fastlane store listing

## Findings

Round 1 (`/code-review`: none; `codex`: two):

- **[P2] Screenshots must be 24-bit PNGs without alpha.** Google Play rejects
  other PNG types, and the new test accepted any PNG. Fixed: the test now
  requires bit depth 8 and colour type 2 (RGB). The 12 screenshots already
  are.
- **[P2] Demo-mode commands in `docs/RELEASING.md` lacked `adb shell`.**
  Fixed: every phone command in the retake steps now runs through `adb`.

Round 2: `/code-review` and `codex` both reported none.

## Stray edits

During both `codex` passes the review guard caught edits nobody asked for
(issue #175): an `analyzer: exclude` block in `citta/analysis_options.yaml`
and upgrades of `clock` and `intl` in `citta/pubspec.lock`. The guard put
both back. Neither is part of this change.

## Verification

- The new screenshot test failed before the images were added and passes
  with them.
- Full test suite and `flutter analyze` are green.
- The screenshots were taken on a Pixel 10 running the `0.4.0+5` build, with
  a made-up journal from `scripts/screenshot-sample-journal.py`, demo mode
  and a 1080×2160 screen size. Other apps' notification icons, which demo
  mode doesn't hide on Pixel phones, were painted over with the status bar's
  colour.
