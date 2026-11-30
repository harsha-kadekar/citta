# Codex review — issue #157

## Review: issue #157 — Clear error when android/key.properties is missing a signing field

## Findings

Round 1, `/code-review`:

1. (important) A blank field now fails every Gradle build, debug builds
   included, not only release signing. **Kept as is:** the user approved
   failing at configuration time, where the old cast error fired, when the
   plan was reviewed. The doc says "every Gradle build fails".
2. (pre-existing) A trailing space after `storeFile` is kept, so the path
   doesn't resolve. **Not changed:** values are passed through as before, so
   complete files sign exactly as they did. Out of scope for #157.
3. (pre-existing) `FileInputStream` for `key.properties` is never closed.
   **Not changed:** out of scope for #157.
4. (nit) The test's comment stripper took a `//` inside a string (a URL in
   the message) for a comment. **Fixed:** string literals are matched first
   and kept.
5. (nit) The guard scope in `unsigned_release_test.dart` began at the first
   text match of `tasks.configureEach`, which a comment could hit. **Fixed:**
   anchored to the `tasks.configureEach {` call at the start of a line.
6. (nit) "is missing" for a blank value. **Kept:** this is the issue's own
   wording, and the doc says empty and space-only values count as missing.

Round 1, `codex review --uncommitted`: no findings.

## Verification

- Fix 4: put `https://example.org` into the Gradle message for a moment;
  `key_properties_fields_test.dart` and `unsigned_release_test.dart` still
  passed. Restored the script afterwards.
- Full `flutter test` passes and `flutter analyze` reports no issues
  (Flutter 3.44.5).

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 2)

## Findings

Round 2, `/code-review`:

1. (important) Blank fields break debug builds. Same as round 1 finding 1:
   **kept**, by the user's decision.
2. (important) The new tests only check the script's text and don't run
   Gradle. **Kept:** the approved plan follows the static-test style of
   `unsigned_release_test.dart` and `dependency_info_test.dart`, which keeps
   the suite free of multi-minute Gradle builds. The real builds were run by
   hand and recorded in the PR.
3. (nit) The message mixed path bases: `android/key.properties.example` is
   relative to `citta/`, while `docs/android-signing-key.md` is relative to
   the repo root. **Fixed:** the message now says "at the repo root,
   docs/android-signing-key.md".
4. (pre-existing) Trailing spaces are kept in values. Same as round 1
   finding 2: **not changed**.
5. (pre-existing) The `FileInputStream` is never closed. Same as round 1
   finding 3: **not changed**.

## Verification

- The platform tests pass and `flutter analyze` reports no issues after the
  message change. The message assertions still match.

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 3)

## Findings

Round 2, `codex review --uncommitted`: no findings.

Round 3, `/code-review`:

1. (nit) The "only checks the fields when key.properties exists" test used
   `[\s\S]*`, which could run past the `if` block's closing brace, so a call
   moved out of the block still passed. **Fixed:** the test now reads the
   `if (keyPropertiesFile.exists()) { }` body with `_blockBody` and checks
   that the call is inside it.
2. (nit) `_stripComments` doesn't handle a `${...}` template whose quoted
   argument contains `//`. **Documented** in the helper's doc comment,
   alongside the raw-string caveat. No such template appears in the script.

## Verification

- Finding 1: moved `val signing = requireKeyProperties()` out of the `if`
  for a moment. The test failed (`Expected: contains
  'requireKeyProperties()'`). Restored the script, and the test passed.
- The platform tests pass and `flutter analyze` reports no issues.

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 4)

## Findings

Round 4, `/code-review`:

1. (nit) The doc's bypass section said the build signs whenever
   `key.properties` exists, bypass or not, and didn't mention the
   incomplete-file failure. **Fixed:** added a sentence saying the bypass
   doesn't cover an incomplete `key.properties`: fill in the fields or delete
   the file.
2. (nit) A password made only of escaped spaces is now rejected.
   **Kept:** the issue says to treat whitespace-only values as missing, and
   the doc already says so.
3. (nit) `_blockBody` counts braces inside strings. **Documented** in its
   doc comment. The script has no unbalanced brace inside a string.

## Verification

- Doc and comment changes only. The platform tests pass and
  `flutter analyze` reports no issues.

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 5)

## Findings

Round 3, `codex review --uncommitted`: no findings.

Round 5, `/code-review`:

1. (pre-existing) `storeFile=~/...` isn't expanded, and Gradle resolves
   relative paths against `android/app/`. **Not changed:** this was already
   the case and is out of scope for #157. It's listed as a known gap in the PR.
2. (nit) The keystore file at `storeFile` isn't checked for existence.
   **Not changed:** #157 covers missing or blank fields. A wrong path is
   still reported by AGP.
3. (pre-existing) `Properties.load(InputStream)` reads ISO-8859-1, which
   mangles non-ASCII passwords. **Not changed:** out of scope, listed as a
   known gap.
4. (nit) The message test in `unsigned_release_test.dart` failed with a bare
   `isNotNull` if the `tasks.configureEach` anchor broke. **Fixed:** it now
   asserts `guard` is not empty, with a reason.

## Verification

- The platform tests pass and `flutter analyze` reports no issues.

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 6)

## Findings

Round 6, `/code-review`:

1. (nit) A UTF-8 BOM makes the first key read as `﻿storeFile`, so the
   build reports `storeFile` as missing. **Not changed:** before this change
   the same file failed with a null-cast error on `storeFile`. The new
   message names the right field and points at the docs. Encoding handling
   was already like this and is out of scope (see round 5, finding 3).
2. (nit) In "still fails loudly", the `guard` non-empty check came after the
   regex. **Fixed:** it's now first, matching the other test.

## Verification

- Ordering change only. The platform tests pass and `flutter analyze`
  reports no issues.

---

## Review: issue #157 — Clear error when android/key.properties is missing a signing field (round 7)

## Findings

- Round 4, `codex review --uncommitted`: no findings.
- Round 7, `/code-review`: no findings.

## Verification

- A fresh pass of both reviews is clean. Full `flutter test` passes and
  `flutter analyze` reports no issues (Flutter 3.44.5).
