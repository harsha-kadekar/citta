# Review log — issue #210

## /code-review round 1
- **[important] Key rotation:** a rotated APK (old key under V2/V3, new key
  under V3.1) is counted as 2 signers and refused. **Decision:** keep the check
  failing closed. Rotation already needs a script change (the pinned
  constant), so the limitation is now in a script comment and in the rotation
  steps in `docs/android-signing-key.md`. Supporting V3.1 rotation is left
  until a rotation actually happens.

## /code-review round 2
- **[important] Unknown signer formats were skipped silently:** a line such
  as `V3.1 Signer (minSdkVersion=33, …) certificate SHA-256 digest:` didn't
  match, so a second key could go uncounted. **Fixed:** any
  `certificate SHA-256 digest:` line the parser doesn't read (other than the
  source stamp) is now an error, "unrecognised signer line". Tests added for
  that case and for the source stamp line being ignored.

## /code-review round 3
- **[important] Merged stdout and stderr:** a warning written mid-line could
  split a signer line so neither half matched, hiding a second key.
  **Fixed:** apksigner's stderr now goes to a temp file. Only stdout is parsed,
  and stderr is shown in the error messages. A test uses a fake that writes a
  warning in the middle of a V3 line.

## /code-review round 4
- **[important] One key listed twice in one scheme was refused** (for example
  V3 blocks for different SDK ranges). **Fixed:** the script counts distinct
  keys only, and the per-scheme line count is gone. Tests: the same key twice
  in V3 passes; two keys in V2 are refused.
- **[important] The unknown-line check matched only the exact wording.**
  **Fixed:** any line that mentions `SHA-256`/`SHA256` and `digest`, other than
  the parsed certificate lines, public key digest lines (`-v`) and the source
  stamp, is an "unrecognised signer line". Tests cover three variants plus
  public key lines in both formats. Checked against real apksigner 35 output.

## /code-review round 5
- **[important] The new format was tested only with hand-written output.**
  **Fixed:** a test replays the exact `apksigner verify --print-certs` output
  recorded from GitHub's runner (run 51713424932, build-tools 37.0.0,
  apksigner 0.9) and expects a pass against that run's throwaway key. The same
  fixture fails with "found 0" when run against `master`'s script.

## codex round 1
- Clean: "handles the build-tools 37 signer format, deduplicates certificates
  across schemes, and fails closed on unrecognized digest lines."
- The review guard found stray edits made during this pass to
  `citta/analysis_options.yaml` and `citta/pubspec.lock` (same as issue #169).
  It restored them, and they were not committed.
