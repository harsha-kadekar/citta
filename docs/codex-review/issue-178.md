# Codex review — issue #178

## Review: issue #178 — CI: manual release dry run (workflow_dispatch) that runs the reproducibility check without publishing

## Findings

- None. `codex review --uncommitted` (read-only sandbox) found that moving
  the release steps into `.github/workflows/release-pipeline.yml` and adding
  the dry-run caller keep every tag-release safeguard, while a manual run
  gets no signing secrets and can't publish.

## Verification

- Codex ran after six `/code-review` passes on the change, which led to
  these fixes:
  - Design: at first the dry run was the same `release` job as the tag
    release, with step-level `if:` conditions. Review found that a job's
    secrets and its `contents: write` token reach the runner whatever the
    steps' `if:` conditions say. So the steps moved into a reusable
    workflow with two callers in `ci.yml`:
    - `release`: tag push only, gets the secrets, `contents: write`,
      `publish: true`;
    - `release-dry-run`: `workflow_dispatch` only, no secrets,
      `contents: read`, `publish: false`.

    This design was the user's choice.
  - The pipeline checks out the commit it builds, so the non-free,
    privacy-manifest and `readelf` checks see that commit too. The checkout
    uses `persist-credentials: false`. Both builds use the resolved hash.
  - The tag release builds `github.sha`. It fails if the tag no longer
    points at that commit.
  - A dry run signs with a throwaway key made in the job. The key's
    password is passed to keytool through the environment.
    `verify-release-key.sh` expects that key in a dry run, and the pinned
    release key otherwise. When an override matches, it now logs "NOT the
    Citta release key".
  - `apksigcopier compare` uses `set -o pipefail` with `tee`. The dry run
    uploads both APKs and the compare output for 3 days.
  - The dry-run job doesn't wait for `test` and `build`, which check the
    branch tip, not the `ref` input.
  - `RELEASING.md`:
    - The dry run is a checklist step before `git tag -a`.
    - Runs are watched by id.
    - It names the commit boundary (#111) and says the `ref` commit's own
      CI must be green.
  - Each behavior fix has a regression test, checked to fail without the
    fix where it makes a behavioral claim.
- Not acted on:
  - Running `check-release-version.sh` in a dry run: by user decision.
  - Not uploading the throwaway-signed APK: the issue asks for both APKs,
    and anyone can build and self-sign the public source.
  - Normalizing a colon-form `CITTA_EXPECTED_CERT_SHA256`: pre-existing,
    and the pipeline passes the normalized form.
- `flutter test` passes (1416 tests, 2 skipped) and `flutter analyze` reports
  no issues.
- The codex run left edits to `citta/analysis_options.yaml` and
  `citta/pubspec.lock` (issue #175). They were reverted and not committed.
