# Citta

A personal dhyana (meditation) tracking app. Local-first, data-portable, minimalistic.

## Philosophy

- **You own your data** — all data is stored locally as human-readable JSON
- **Minimalistic** — clean UI focused on practice, not features
- **No cloud required** — works entirely offline
- **Portable** — export/import your data anytime

## Features

- Timer with countdown and stopwatch modes
- Configurable bell sounds (start, end, interval)
- Optional background music during sessions
- Post-session notes with markdown support and tags
- Consistency tracking (streaks, stats, calendar)
- Daily spiritual quotes (Bhagavad Gita, Yoga Sutras, Upanishads, and more)
- Export/import via OS share sheet

## Getting Started

### Prerequisites

- [mise](https://mise.jdx.dev), which installs the Flutter SDK and Java 17
  pinned in `citta/mise.toml` (the same Flutter CI uses).
  `scripts/flutter-pinned.sh <args>` runs that Flutter and refuses any other.
  It needs bash (Linux, macOS, or Git Bash/WSL on Windows). From PowerShell or
  cmd, run `mise exec -- flutter <args>` in `citta/` instead: it uses the same
  pin, without the wrapper's version check.
  To move to a newer Flutter, bump `citta/mise.toml` and every `flutter-version`
  in `.github/workflows/` together; a test fails if they differ.
  F-Droid's build reads the same pin (see
  [docs/fdroid-build.md](docs/fdroid-build.md)).
- iOS Simulator or Android Emulator

### Setup

```bash
cd citta
mise trust      # once per clone or worktree, so mise reads citta/mise.toml
mise install
../scripts/flutter-pinned.sh pub get
../scripts/flutter-pinned.sh run
```

### Running Tests

```bash
cd citta
../scripts/flutter-pinned.sh test
```

## Project Structure

```
citta/
├── lib/
│   ├── main.dart
│   ├── models/          # Data models
│   ├── providers/       # State management
│   ├── screens/         # App screens
│   ├── services/        # Business logic
│   ├── theme/           # App theme
│   └── widgets/         # Reusable widgets
├── assets/
│   ├── data/            # Bundled quotes
│   └── sounds/          # Bundled bell sounds
├── test/                # Unit & widget tests
└── docs/                # Detailed plan
```

## Detailed Plan

See [docs/PLAN.md](docs/PLAN.md) for the full implementation plan.

## Releasing

See [docs/RELEASING.md](docs/RELEASING.md) for the versioning and tagging rules
and the release checklist.

## Privacy

Citta collects no data, contains no analytics, and makes no network requests —
everything stays on your device. See the [privacy policy](PRIVACY.md), also
available at https://github.com/harsha-kadekar/citta/blob/master/PRIVACY.md.

## Source Code

GitHub: https://github.com/harsha-kadekar/citta

## License

MIT License — see [LICENSE](LICENSE).
