# Codex review — issue #11

## Scope

Review of the current local changes for GitHub issue `#11`: `Reduce broad AppState watches in screens with Selector/context.select()`.

Issue requirement reviewed against:

- Replace broad `context.watch<AppState>()` usage in `HomeScreen`, `HistoryScreen`, and `StatsScreen`
- Avoid unnecessary rebuilds and derived-session work on unrelated `AppState` changes
- Preserve existing screen behavior while narrowing subscriptions

## Findings

No code-review findings in the current branch state.

The selective subscriptions are implemented in the right places: [home_screen.dart](/home/harsha/workspace/Citta/citta/lib/screens/home_screen.dart:155) now watches only `todayQuote`, `timerMode`, and `countdownDuration`; [history_screen.dart](/home/harsha/workspace/Citta/citta/lib/screens/history_screen.dart:78) narrows reads to `config.tags` and `sortedSessions` while also clearing deleted ghost-filter tags during rebuild; and [stats_screen.dart](/home/harsha/workspace/Citta/citta/lib/screens/stats_screen.dart:14) separates `stats`, `calendarViewEnabled`, and `sessions` so config-only changes no longer pull the whole `AppState`.

The supporting `ConfigModel` changes are also coherent with that goal. [config_model.dart](/home/harsha/workspace/Citta/citta/lib/models/config_model.dart:42) now makes list fields unmodifiable, and [config_model.dart](/home/harsha/workspace/Citta/citta/lib/models/config_model.dart:120) preserves `tags` / `quoteSources` references across unrelated `copyWith()` updates so `context.select()` does not spuriously rebuild list consumers.

## Verification

- Reviewed issue `#11` via `gh issue view 11 --repo harsha-kadekar/citta --json number,title,body,state,labels,url`
- Inspected the local diff in:
  - `citta/lib/models/config_model.dart`
  - `citta/lib/screens/home_screen.dart`
  - `citta/lib/screens/history_screen.dart`
  - `citta/lib/screens/stats_screen.dart`
  - `citta/test/models/config_model_test.dart`
  - `citta/test/screens/home_screen_test.dart`
  - `citta/test/screens/history_screen_test.dart`
  - `citta/test/screens/stats_screen_test.dart`
  - `citta/test/services/storage_service_test.dart`
- Read the supporting implementation in `citta/lib/providers/app_state.dart` and `citta/lib/widgets/pre_session_config.dart`
- Ran `/home/harsha/flutter/flutter/bin/flutter test test/models/config_model_test.dart test/screens/home_screen_test.dart test/screens/history_screen_test.dart test/screens/stats_screen_test.dart test/services/storage_service_test.dart`
  - Result: passes

## Summary

No findings on the current revision. The branch narrows the `AppState` subscriptions as requested, keeps the selector-sensitive config list references stable, and the targeted widget/model tests pass.
