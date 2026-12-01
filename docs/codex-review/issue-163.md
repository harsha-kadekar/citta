# Codex review — issue #163

## Review: issue #163 — key.properties: read as UTF-8, close the stream, normalise storeFile, and check the keystore exists

## Findings

Round 1, `/code-review` (files reviewed: `citta/android/app/build.gradle.kts`,
`citta/android/key.properties.example`,
`citta/test/platform/key_properties_fields_test.dart`,
`citta/test/platform/unsigned_release_test.dart`,
`docs/android-signing-key.md`):

1. (important) A missing keystore now fails every Gradle build at
   configuration time, debug builds included. **Kept as is:** the issue asks
   for a configuration-time failure, the approved plan named this as a
   behaviour change, and it matches how #157 treats an incomplete
   `key.properties`. The doc says "every build fails". CI decodes the
   keystore before it writes `key.properties`, so CI is unaffected.
2. (nit) Only `~/` is expanded, not a bare `~`, `~user/` or `~\`.
   **Documented:** the doc, the example and the script comment now say that
   only a leading `~/` is expanded.
3. (nit) A `key.properties` that is a directory, or has no read permission,
   failed with a raw `IOException`. **Fixed:** `loadKeyProperties()` catches
   `IOException` after `CharacterCodingException` and throws
   "android/key.properties can't be read: ..." with the example and docs
   pointer. A regression test checks the catch, its order and the message.
4. (pre-existing) `Properties.load` still treats `\` as an escape, so the
   doc's "exactly as written" wasn't true for values containing `\`.
   **Documented:** the doc and the example say to write `\\` for a literal
   backslash (or use `/` in paths). Parsing is unchanged.
5. (nit) The new tests match the Gradle source instead of running it.
   **Kept:** that is the static style of the other `citta/test/platform/`
   tests. The real behaviour is covered by the manual builds below.

Round 1, `codex review --uncommitted` (run after the round 1 fixes): no
findings.

## Verification

- Fix 3: removed the `IOException` catch for a moment; "fails clearly when
  key.properties cannot be read" and the throw-count tests failed. Restored
  it and they passed. A real `flutter build apk --release` with
  `citta/android/key.properties` as a directory then failed with
  "android/key.properties can't be read: ... (Is a directory)".
- Real builds (pinned Flutter 3.44.5) with throwaway `keytool` keystores and
  a temporary, gitignored `citta/android/key.properties`, all deleted
  afterwards:
  - complete ASCII file: signed, signer `CN=throwaway163a`, `apksigner
    verify` passes
  - UTF-8 non-ASCII passwords (JKS keystore; Java 17 PKCS12 rejects
    non-ASCII passwords): signed
  - the same file with a leading BOM: signed
  - `storeFile` with trailing spaces: signed
  - `storeFile=~/...` (keystore in a temp dir under home, removed
    afterwards): signed
  - missing keystore, absolute and relative: fails at configuration time
    with "android/key.properties storeFile not found: <resolved path>"
  - Latin-1 file with `ä`: fails with "android/key.properties is not valid
    UTF-8; save it as UTF-8."
  - blank `storePassword` and no `keyPassword`: #157's "android/key.properties
    is missing: storePassword, keyPassword"
  - no file: the "Release signing requires android/key.properties" guard;
    with `CITTA_ALLOW_UNSIGNED=1` or `-PallowUnsignedRelease=true` an
    unsigned APK builds
  - control: master's script fails the UTF-8 case with "Keystore was
    tampered with, or password was incorrect" and the BOM case with
    "android/key.properties is missing: storeFile"
- Full `flutter test` passes and `flutter analyze` reports no issues.

---

## Review: issue #163 — key.properties: read as UTF-8, close the stream, normalise storeFile, and check the keystore exists (round 2)

## Findings

Round 2, `/code-review` (same five files):

1. (nit) The doc and example said the passwords are used "exactly as
   written", but `.properties` always drops leading spaces. **Documented:**
   both now say so and show escaping a leading space as `\ `.
2. (nit) A `storeFile` naming a directory was reported as "not found".
   **Fixed:** `resolveStoreFile()` names the problem: "not found", "is not
   a file" or "can't be read".
3. (nit) An unreadable keystore passed the configuration-time check and
   failed later in the signing task. **Fixed:** covered by the
   `!store.canRead()` case in fix 2.

Round 2, `codex review --uncommitted` (run after the round 2 fixes): no
findings.

## Verification

- The new tests (the three `when` cases, the `$problem` message, the doc
  and example wording) failed before the fix and pass after it.
- Real builds with a throwaway keystore, all deleted afterwards: a
  directory as `storeFile` fails with "android/key.properties storeFile is
  not a file: <path>"; a `chmod 000` keystore fails with "...storeFile
  can't be read: <path>"; a complete file with trailing spaces after
  `storeFile` still signs (`CN=throwaway163b`).
- Full `flutter test` passes and `flutter analyze` reports no issues.

---

## Review: issue #163 — key.properties: read as UTF-8, close the stream, normalise storeFile, and check the keystore exists (rounds 3–5)

## Findings

Round 3, `/code-review`:

1. (pre-existing) The release job in `.github/workflows/ci.yml` writes the
   secrets into `key.properties` unescaped. **Documented:** the doc lists
   which characters the CI secrets can't contain. `ci.yml` is unchanged.
2. (nit) The stream-closing test didn't check that the read sits inside
   `inputStream().use { }`. **Fixed:** one regex now covers the whole
   `use { InputStreamReader(...).readText() }` block.

Round 4, `/code-review`:

1. (nit) The heredoc in `ci.yml` is unquoted, so `$` and backticks in a
   secret are expanded too. **Documented:** the doc now lists a backslash,
   `$`, a backtick and a leading space.

Round 5, `/code-review`:

1. (nit) `~/` used the JVM's `user.home` (from the passwd entry), which can
   differ from `$HOME` (containers, `sudo -E`). **Fixed:** `~/` uses `$HOME`
   when it's set and not blank, and falls back to `user.home` otherwise.
   The doc says so.

Rounds 3, 4 and 5, `codex review --uncommitted` (each run after that
round's fixes): no findings.

## Verification

- Round 3 fix 2: moved the read out of the `use` block for a moment; the
  "decodes the file as strict UTF-8 and closes the stream" test failed.
  Restored it and the test passed.
- Round 5: the new test failed before the change and passes after it. A
  real release build with `storeFile=~/<temp dir>/t.jks ` (trailing space)
  signed with the throwaway key `CN=throwaway163c`. The temp dir and
  `key.properties` were deleted afterwards. A build with `$HOME` set to
  something other than the passwd home wasn't run, because changing `HOME`
  also moves Flutter's, Gradle's and mise's caches.
- Full `flutter test` passes and `flutter analyze` reports no issues.

---

## Review: issue #163 — key.properties: read as UTF-8, close the stream, normalise storeFile, and check the keystore exists (rounds 6–7)

## Findings

Round 6, `/code-review`:

1. (nit) On Windows, `HOME` may be a Cygwin-style `/home/dev`, so `~/`
   resolved to `C:\home\dev\...`. **Fixed:** `$HOME` is used only when it is
   an existing directory, and `user.home` otherwise. The doc and the script
   comment say so.

Round 6, `codex review --uncommitted` (run after the fix): no findings.

Round 7, `/code-review`: no findings. The review is clean.

## Verification

- The updated test failed before the fix and passes after it. A real
  release build with `storeFile=~/<temp dir>/t.jks` signed with the throwaway
  key `CN=throwaway163d`. The temp dir and `key.properties` were deleted
  afterwards.
- Full `flutter test` passes and `flutter analyze` reports no issues
  (Flutter 3.44.5).
