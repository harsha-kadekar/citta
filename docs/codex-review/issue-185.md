# Codex review — issue #185

## Review: issue #185 — Background music keeps playing after a session is paused or finished

## Findings

- **[P2] Serialize overlapping background-music loads**
  (`citta/lib/services/audio_service.dart`). If a session ends while its music
  file is still loading and a new one starts, both loads run on the same
  player wrapper. The stale load could replace the newer player, so the new
  session configured and played the old track.

## Verification

- Fixed in the wrapper rather than with a queue, so a load that hangs can't
  block the music of every later session: `RealAudioPlayer._load` now swaps in
  the new player before its first await. The latest load always owns the
  player, and each replaced player is disposed.
- Regression test 56 in `audio_service_test.dart` ("overlapping loads leave the
  newest file playing") failed before the fix, playing `/first.mp3`, and passes
  with it.
- Full test suite and `flutter analyze` are clean.
