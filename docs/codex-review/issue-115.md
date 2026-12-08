# Codex review — issue #115

## Review: issue #115 — Review F-Droid anti-features for Citta

## Findings

- `/code-review` (7a) took 25 rounds before a pass came back clean. All of its findings were about the guard
  test (`citta/test/platform/fdroid_antifeatures_test.dart`) or the wording of the review. None changed a
  verdict: no anti-feature applies.
  - **Rounds 1–8: hand-written Markdown parsing.** The test read the review's table, Result line, links and
    the F-Droid recipe with regexes and a line scanner. Each round found more Markdown that it read
    differently from GitHub: build entries that start with `antifeatures:`, YAML flow maps and nulls, link
    titles, `<>` targets, reference links, footnotes, `~~~` and longer fences, code spans, escaped pipes,
    CRLF line endings, HTML comments, and recipe markers inside code. All were fixed with regression tests.
  - **Round 8: switch to real parsers.** The custom parsers were replaced: recipes are now read with
    `package:yaml` and the Markdown with `package:markdown`'s GitHub-flavoured parser. Both were already
    transitive dependencies and are now direct dev dependencies.
  - **Rounds 9–12: hidden content.** These found ways to hide or withdraw text from a reader: strikethrough,
    raw HTML, comments, escaped marker text, nested containers, images and footnotes. Guessing what GitHub
    shows didn't converge, so in round 13 the test was changed to fail closed. `## Review` and `## Result`
    must now be plain Markdown, and strikethrough, footnotes, images and raw HTML there fail the test.
  - **Rounds 15–17: the Result section.** The Result could contradict the verdicts in free text. In round 17,
    `## Result` was limited to the `**Result:**` paragraph, and its sentence must exactly match the verdicts:
    "no anti-features apply.", "`A` applies.", or "`A`, `B` and `C` apply." in table order. The explanation
    moved to a new `## Metadata` section.
  - **Rounds 19–24: links and edge cases.**
    - Links must point at files that git tracks and that are on disk, with exact case and no `%2F` standing
      in for a slash. A trailing `/`, `/.` or `/..` must name a directory.
    - The link tests skip outside a git checkout.
    - Table rows must have a lone `Key` code span and four cells.
    - Non-string anti-feature entries are rejected.
    - Link attributes aren't decoded twice.
  - **Doc fixes.**
    - The KnownVuln evidence now states what `fdroid update` checks: an outdated OpenSSL `libcrypto` or
      `libssl`, and the Master Key and Janus exploits.
    - The NonFreeNet evidence now says a remote image in a note can't load. Before, it claimed links are
      never loaded.
    - `Ads` was added to the INTERNET re-check list.
    - The "Last reviewed" commit is now `52d8fb3`.
    - `.fdroid.yml` was added to the recipe locations the test checks.
  - **Declined, with evidence.** One finding said f-droid.org/docs/Anti-Features lists more than ten keys.
    Fetching the page this session showed exactly ten, and the round-19 and round-24 reviews confirmed it.
    So the doc still says "the ten on the page plus `NSFW` and `UpstreamNonFree` from fdroidserver 2.4.6".
- `codex review --uncommitted --title "issue #115: Review F-Droid anti-features for Citta"` (7b): no findings.
  "The changes add the intended F-Droid anti-feature review and validation coverage, with dependency
  declarations consistent with the lockfile."

## Verification

- Every behavioural fix got a regression test, written before the fix and run red first. The run failed for
  the reason the finding gave, then passed after the fix. When package:markdown replaced the custom parsers,
  the earlier edge-case tests were carried over and now pass against the library.
- The link-check skip was checked on an export with no `.git`: the git-dependent tests skip and the rest
  pass.
- `flutter test`: 1339 tests passed, 2 skipped. `flutter analyze`: no issues.
- `dart format` makes no changes to the new test file.
- `citta/pubspec.lock` changes only by marking `markdown` and `yaml` as "direct dev".
