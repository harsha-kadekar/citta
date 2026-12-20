# Codex review — issue #200

## Review: issue #200 — Make Hoysala the default theme for new installs

## Findings

None. This pass ran after the `/code-review` fixes below.

`/code-review` found that "was the app used before?" looked only at
`sessions.json`, so some existing users without a `config.json` would have been
switched to Hoysala, in some cases only after picking a language. The check now
covers every data file, including interrupted writes and corrupt copies, and is
remembered for the rest of the run.

## Verification

- With the fix reverted, the new storage tests fail; with it, they pass.
- Full test suite and `flutter analyze` are green.
