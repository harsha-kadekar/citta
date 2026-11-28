# Codex reviews

One file per GitHub issue: `issue-<N>.md`. Each file starts with
`# Codex review — issue #<N>`. It then holds that issue's review entries, oldest
first, separated by a `---` line. Each entry has the usual sections (`## Review: issue #<N> — <title>`
or a follow-up heading, then `## Findings` and `## Verification`).

A file per issue means PRs for different issues never edit the same review file,
so they can't conflict on it when merged. Later review rounds for the same issue
append to that issue's file.

These files were split out of the former single logs `docs/codex-review` and
`docs/codex-review.md`, with no content changed.
