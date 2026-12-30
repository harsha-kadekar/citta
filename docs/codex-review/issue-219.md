# Codex review — issue #219

## Review: issue #219 — Streaks break across daylight saving time changes

## Findings

- **`/code-review` round 1 (important), `.github/workflows/ci.yml`:** the new
  `TZ=America/Chicago` step runs the whole `stats_service_test.dart`, including
  the older tests that built dates with `DateTime.now().subtract(Duration(days: N))`.
  In a DST zone, subtracting 24 hours near a clock change can skip a calendar
  day (for example at 00:30 on 9 March 2026, one day back lands at 23:30 on
  7 March), so the step would fail on some runs. Fixed: the older tests now
  build dates by calendar day (`daysBefore(now, n)`, at noon) and pass `now:` to
  `calculateStats`.
- **`/code-review` round 2:** no findings.
- **`codex review --base origin/master`** (read-only sandbox, codex's default
  model): no findings. Its summary: the change correctly uses local calendar
  dates as UTC midnights for DST-safe streaks, with focused regression tests and
  CI coverage. It could not run the tests itself (read-only sandbox); they were
  run on the pinned Flutter, below.

## Verification

- The round 1 scenario, reproduced in a temporary test with `now` pinned to
  9 March 2026 00:30 under `TZ=America/Chicago`: the old 24-hour-subtraction
  pattern gave a current streak of 1 instead of 3, and the calendar-day pattern
  gave 3. The temporary test was then deleted.
- `stats_service_test.dart` passes under `TZ=America/Chicago` with
  `CITTA_EXPECT_DST_TZ=1` (15 tests, guard included) and under `TZ=UTC` (14, guard
  skipped). With `TZ=UTC` and `CITTA_EXPECT_DST_TZ=1` the guard fails, as it
  should.
- Full suite (1704 passed, 3 skipped) and `flutter analyze` (no issues) are green
  on the pinned Flutter.
