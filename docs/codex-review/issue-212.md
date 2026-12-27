# Codex review — issue #212

## Review: issue #212 — Drop `|| exit 1` from the F-Droid recipe copy (part of #212)

Scope: fdroiddata's reviewer (linsui, !64185) asked for `|| exit 1` to be
removed from the two prebuild lines; the fdroiddata copy already has the
change. This part of #212 makes `fdroid/metadata/com.hkadekar.citta.yml`
match it, in all three v0.4.1 entries. fdroidserver runs the prebuild and
build lines joined with `; ` under `bash -e -u -o pipefail`
(`common.py` `prepare_source`, `build.py`), as `scripts/fdroid-repro-build.sh`
does, so a failing `grep` or checkout still stops the build.

## Findings

- `/code-review`, round 1: no important findings (files reviewed: the
  recipe, `citta/test/platform/flutter_version_pin_test.dart`,
  `docs/fdroid-build.md`).
- `codex review --uncommitted`, round 1: no findings.

## Verification

- New test "ends no command in `|| exit 1`, as fdroiddata asked" failed on
  the old recipe (`Actual: 'echo "$FLUTTER_VERSION" | grep -Eqx ... || exit 1'`)
  and passes now.
- The two tests of a shell without `-e` are removed, with `runPinCheckout`'s
  `errexit` option; the bad-pin, no-pin and failed-checkout tests still run
  under `bash -e -u -o pipefail`.
- Full suite and analyze green; the `--emit-metadata` test that reads HEAD
  passes once the change is committed (checked with a temporary commit).
- Both review passes ran under `review-guard.sh`; neither left edits.
