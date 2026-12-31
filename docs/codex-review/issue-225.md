# Codex review — issue #225

## Review: issue #225 — Store text: say the timer pauses when the screen turns off (until #179)

## Findings

Round 1, `/code-review`:
- Important: in kn-IN, tcy, ta-IN, ur, mai and kok the plan wording read as
  "the next / upcoming version", where en-US says "a future version". Fixed:
  each now says "a future version".
- Nit: "until you resume it" was rendered as "until you start it again" in
  several locales (hi, ur, pa, mai, mr, kok, gu, bn, as, or, sa, tcy, fr),
  which can read as restarting from zero. Fixed with each language's
  "continue" verb, the one the app's `actionContinue` strings use (fr
  "repreniez").
- Nit: zh-CN added "manually". Fixed ("直到你继续计时"). The he "עד לחידוש
  ידני" stays, because it avoids a gendered verb form.
- Nit: the new test only pinned the en-US bullet. Fixed: the translated
  listings now have to match en-US's bullet count in every section, so a
  locale can't drop the screen-off bullet from Timer and gain a bullet
  somewhere else.
- Nit: the bullet names only screen-off, while switching apps also pauses.
  Not changed: the user chose this short wording.

Round 2, `/code-review`: no findings.

`codex review --uncommitted` (read-only sandbox): no findings.

## Verification

- New en-US test failed before the bullet was added, then passed.
- With only en-US changed, the translated-listing bullet check failed (shown
  for de-DE). The per-section check failed when de-DE's bullet was moved to
  another section.
- Full suite passes (`flutter test`, pinned Flutter). `flutter analyze`
  reports no issues.
- Every locale stays under the 4000-character limit (largest: fr-FR, 2647).
