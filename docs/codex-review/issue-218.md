# Codex review — issue #218

## Review: issue #218 — A finished session is lost if you leave the Session Notes screen

## Findings

`codex review -c sandbox_mode=read-only --base origin/master` (codex 0.155.1,
default model) reported one finding:

- [P2] Queue marker cleanup before another session can start
  (`citta/lib/screens/home_screen.dart`). The marker clear was enqueued only
  after the session write finished. If the write was slow, the user could Back
  out of Session Complete and start another session, whose marker save then
  queued ahead of the old clear. When the old write landed, the clear deleted
  the new session's marker. Fix: the clear takes its place in the marker-op
  chain right away, as one op that awaits the session write and then clears
  the marker (or keeps it if the write failed). The new session's checkpoints
  then queue behind it. Regression test: home_screen_test 24.

(An earlier attempt with the configured model `gpt-5.6-terra` failed with
`model_not_found` and reviewed nothing. That model line was then commented out,
with the user's approval.)

Earlier `/code-review` rounds on this change found these, all fixed with a
regression test:

1. Back pressed while a Save was still writing opened the discard dialog. The
   write's own pop then closed the dialog instead of Session Notes, which
   stayed open over a session that was already saved.
2. If storing the session when the sit ended failed, leaving Session Notes by
   Back never retried the write, so until restart the session was only in the
   in-progress marker. Back now calls `addSessionIfAbsent`.
3. `_saving` was set without `setState`, so with nothing entered `canPop`
   stayed true. Back during a slow Skip popped the screen, and then Skip's
   pop closed the route beneath it.
4. A route pushed over Session Notes during the write left it behind with
   `_saving` set, and Back, Save and Skip all stopped working. NotesScreen now
   closes its own captured route (`pop` if current, `removeRoute` otherwise).

A fourth `/code-review` pass reported no findings.

The fix for the codex finding made the clear wait in the marker chain until
the session write finished. A fifth `/code-review` pass found that, and
three related problems:

5. While the chain was busy, a failed session write could surface as an
   unhandled async error, because nothing listened to it yet. The handler is
   now attached when the write starts (mechanical change, no test).
6. After a failed first write, Back on Session Complete did no retry, so the
   next session's marker replaced the only copy. HomeScreen now keeps the
   session (`_unstoredSession`) and retries it when Session Complete is left,
   before the next session starts, and when the next session ends. Test:
   home 25.
7. A retry that succeeded never cleared the kept marker, so recovery could
   bring back a session the user had since deleted. Session Notes now clears
   that session's marker once it has stored the session. Test: home 26.
8. Blocking the chain on the write left a session started meanwhile with no
   marker until the write landed. The clear no longer blocks the chain.
   Instead, `AppState.clearInProgressSessionFor(id)` deletes the marker only
   if it still belongs to the finished session, which also covers the codex
   finding. All AppState marker saves and clears now go through one chain,
   so Session Notes' clear can't run during a save's atomic write.
   Tests: home 24 (now also checks that the new marker is written while the
   old write is held) and app_state_interrupted_session 9–11.

A sixth `/code-review` pass found four problems in that failed-write path.
They are fixed by replacing the in-memory retry (`_unstoredSession`) with a
retry that works from the marker:

9. The in-memory copy could be the only one left: the next session's marker
   replaced the old marker, or a second failed store replaced the field. Now,
   when a store fails, the marker itself is marked as an ended session
   (`AppState.markInProgressSessionFinished`, id-guarded).
   `AppState.storeFinishedInProgressSession` stores it from the marker when
   Session Complete is left, and before the next session starts (queued
   ahead of that session's first marker save). Test: home 27.
10. The in-memory retry could store again a session that Session Notes had
    stored and the user had since deleted. The retry now needs the marker,
    and Session Notes clears it once it has stored the session. Test:
    home 28.
11. Session Notes' clear skipped HomeScreen's own marker chain. HomeScreen's
    chain is gone: every marker save and clear now goes through AppState's
    single chain. Test: app_state_interrupted_session 12. With the clear run
    outside the chain, it raced the save's atomic write (`PathNotFoundException`
    on the `.tmp` rename).
12. The kept marker still held the last checkpoint: the start marker's 0
    seconds was dropped by recovery, and the session was rebuilt as
    incomplete and dated at its start. The ended marker now records the
    final duration, `completedFully` and `endDate`, and `sessionFromMarker`
    (used by recovery) reads them. Tests: home 29 and session_recovery_service
    "a marker for a session that ended keeps how and when it finished".

A seventh `/code-review` pass found two more problems:

13. If no marker was on disk (for example, the start marker's save had
    failed), `markInProgressSessionFinished` did nothing, so a failed store
    left the session with no copy on disk. It now writes a full ended marker
    from the session; HomeScreen passes the start date and target. Test:
    app_state_interrupted_session 13 (and 14: a marker of another session is
    left alone).
14. If the store at the end of a sit is slow and then fails, and the user
    leaves Session Complete and starts the next sit before it fails, the
    next sit's marker replaced the old one first. The id-guarded mark then
    did nothing, and the ended session was lost after a single failure.
    Fixed by the user's choice (option A): HomeScreen's
    `_previousSessionSettled` makes the next sit's marker writes (and the
    retry before it) wait until the previous store has settled, either
    stored with its marker cleared, or recorded in the marker.
    **Trade-off:** while that store is pending (normally milliseconds), the
    new sit has no crash-recovery marker. This reverses the finding-8 choice,
    and test 24's check is turned around to match. Test: home 30.

Scope (user decision): from here on, findings that need a storage failure
first are listed as known gaps for follow-up issues, not fixed in this PR.

An eighth `/code-review` pass:

15. No storage failure needed. Each session's settle waited only for its own
    store, while its marker saves waited for the previous session's settle.
    So a short session ended while the previous marker clear was still
    running could be cleared before its own held saves ran. They then wrote
    its marker back, and after a delete, recovery would restore the session.
    Fixed: each settle is chained on the previous one, so its clear (or
    ended-marker write) comes after its own saves. Test: home 31. The same
    chaining also fixes the related "needs storage failure" finding, where a
    second session's ended-marker write ran before its own held checkpoint.

### Known gaps (need a storage failure first; follow-up issues)

- **A failed retry at the next sit's start loses the ended session.** If the
  store when a sit ends fails, and the retry when the next sit starts
  (`storeFinishedInProgressSession`) fails too, the new sit's marker save
  replaces the ended marker, the only copy of that session. There is one
  marker file. Keeping it would need a second slot or file for ended
  sessions, or holding the new marker until a retry works.
- **A hung end-of-sit store stops all later markers.** Marker saves wait for
  the previous session's store to settle (option A). If that store or its
  marker op never completes (a stuck file operation), no later sit in this
  run gets a crash-recovery marker, and nothing reports it. A timeout on the
  wait, or a log, would bound it.
- **Start-up recovery deletes an ended marker when its save fails.**
  `SessionRecoveryService.recover` clears the marker even when saving the
  recovered session fails. Since #218, a marker can be the only copy of an
  ended session (one with `completedFully`). One failed save at launch then
  loses it after that run. The catch should keep the marker, at least for
  an ended marker.
- **A failed Save on Session Notes is silent.** When `upsertSession` throws
  (for example, disk full), `_saveSession` rethrows into a button callback
  that nobody awaits. The user stays on the screen with no message, and an
  unhandled async error is logged. It should show a SnackBar or a retry
  prompt. This was already true before #218 for `addSession`.

## Verification

- Each fix's regression test was run with the fix reverted and failed for the
  reason the finding describes. With the fix restored it passed: notes tests 10
  and 11 for finding 2, 12 for 1, 13 for 3, 14 for 4; home 24 for the codex
  finding and for 8, home 25 for 6, home 26 for 7, home 27 for 9, home 28 for
  10, app_state_interrupted_session 12 for 11, home 29 for 12, and
  app_state_interrupted_session 13 for 13, home 24 and 30 for 14, and home 31 for 15.
- `flutter test`: all 1732 tests passed (2 skipped). `flutter analyze`: no
  issues. Both ran on the pinned Flutter (`scripts/flutter-pinned.sh`).

---

## Review: issue #218 — final pass

## Findings

`codex review -c sandbox_mode=read-only --base origin/master` (default model)
on the amended commit: "No actionable regressions were identified in the
changes." No findings. The ninth `/code-review` pass also reported no
findings, and it listed the files it reviewed (all of them this issue's
files).

## Verification

- `flutter test`: all 1732 tests passed (2 skipped). `flutter analyze`: no
  issues (pinned Flutter).
- review-guard was clean after every review pass.
