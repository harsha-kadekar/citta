# Codex review — issue #50

## Follow-up review: issue #50 — legacy verifier migration

## Findings

No actionable code-review findings in the updated implementation.

The legacy metadata path now keeps `masterKeyVerifier` nullable, rejects
cache auto-unlock while it is absent, and upgrades the metadata only after a
successful password unlock has established the true master key. The migration
preserves the encrypted-session readability guarantee and makes the next
cached unlock safe. The stale-key and explicit-lock protections remain
intact.

## Verification

- Reviewed the metadata parser, password-unlock migration, cache-restore
  logic, and legacy regression coverage.
- Ran `flutter test test/services/crypto_service_test.dart
  test/services/secure_key_cache_test.dart test/services/storage_service_test.dart
  test/providers/app_bootstrapper_test.dart`.
  - Result: passes (149 tests).
- Ran `flutter analyze`.
  - Result: passes with no issues.
- Ran `git diff --check`.
  - Result: passes.

---

## Follow-up review: issue #50 — stale-cache verifier fix

## Findings

### P0 — Requiring `masterKeyVerifier` without a metadata migration locks out existing encrypted installs

`EncryptionMetadata.fromJson` now unconditionally casts
`json['masterKeyVerifier']` to `String`
([encryption_metadata.dart](/home/harsha/workspace/Citta/citta/lib/models/encryption_metadata.dart):75), but the existing version-1 metadata written before this change has no such field and `currentVersion` remains `1`. Consequently, `unlockWithPassword` throws while parsing a perfectly valid previously-written `encryption_meta.json` ([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):271), rather than accepting the password and decrypting the user's sessions. This converts every pre-#50 encrypted installation into an unrecoverable startup failure.

Treat the verifier as absent in the legacy v1 schema: skip cache auto-unlock
for that case, then after a successful password/recovery-key unlock compute
the verifier and atomically rewrite the metadata (or introduce and migrate
to a new explicit metadata version). Add a fixture using the exact old v1
JSON shape—no verifier—and prove that a fresh instance unlocks with the
correct password, reads existing encrypted sessions, and is upgraded for
subsequent cached unlocks. Do not silently reinterpret a missing verifier as
a match during auto-unlock.

The stale-cache finding is otherwise fixed: the implementation records and
checks a SHA-256 verifier before accepting a cached key, including when no
`sessions.json` exists.

## Verification

- Re-reviewed the verifier, metadata parse, and password-unlock paths.
- Ran `flutter test test/services/crypto_service_test.dart
  test/services/secure_key_cache_test.dart test/services/storage_service_test.dart
  test/providers/app_bootstrapper_test.dart`.
  - Result: passes (147 tests).
- Ran `flutter analyze`.
  - Result: passes with no issues.
- Ran `git diff --check`.
  - Result: passes.

---

## Review: issue #50 — Cache master key securely via `flutter_secure_storage`

## Findings

### P0 — The secure-key cache required by the issue is not implemented

The current diff adds password-wrapped session encryption, but it never adds
the `flutter_secure_storage` dependency (see `pubspec.yaml`) or a secure
storage collaborator. `unlockWithPassword` only assigns the unwrapped key to
the process-local `_masterKey` ([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):240), and `lock` only
sets that field to `null` ([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):179). Consequently, every new
`StorageService` instance remains locked and must be password-unlocked again;
there is no cache write after a successful password/recovery unlock, cache
read at startup, or cache clear on explicit lock/reset, password change, or
disabling encryption.

This also makes an encrypted existing install fail during normal app startup:
`AppBootstrapper.run` calls `loadSessions` directly
([app_bootstrapper.dart](/home/harsha/workspace/Citta/citta/lib/providers/app_bootstrapper.dart):31), which throws `StorageLockedException` in a fresh
instance. Wire a mockable `FlutterSecureStorage` wrapper into
`StorageService`; persist only the raw master-key bytes after a successful
unlock; attempt to restore it before `loadSessions` in startup; and clear the
same entry on every required invalidation path. Add tests proving the
cross-instance no-password startup, cache miss fallback, and each clear path.

### P1 — Persisted Argon2 parameters are ignored when unlocking

`enableEncryption` stores the instance Argon2 parameters in
`encryption_meta.json` ([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):213), but `unlockWithPassword` derives
with the `CryptoService` instance configured at construction rather than with
`EncryptionMetadata.kdfMemoryKiB`, `kdfIterations`, and `kdfParallelism`
([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):249). The metadata therefore cannot fulfill its stated
purpose, and data created with a previous or non-default parameter set becomes
impossible to unlock after the defaults change. Validate the metadata version
and algorithms, then derive using its recorded parameters (or reject an
unsupported version explicitly); cover a cross-instance test whose unlocker
uses different constructor defaults.

## Verification

- Reviewed issue #50 via `gh api repos/harsha-kadekar/citta/issues/50` and
  inspected the current working-tree implementation, startup path, and tests.
- Ran `git diff --check`.
  - Result: passes.

---

## Follow-up review: issue #50 — secure master-key cache

## Findings

### P0 — The secure-keystore implementation is still absent

The previous KDF-compatibility finding is resolved: `unlockWithPassword` now
constructs its KDF from the values persisted in `EncryptionMetadata`, and the
new cross-parameter regression test covers it. The P0 finding remains,
however. `pubspec.yaml` still has no `flutter_secure_storage` dependency, and
`StorageService` still contains only the process-local `SecretKey? _masterKey`
([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):20).
There is no secure-storage read/write/delete path, and no startup integration;
a fresh process with encrypted sessions still reaches `loadSessions` without a
master key and throws `StorageLockedException`.

Please implement the OS-keystore cache required by issue #50: inject a
mockable secure-storage adapter, store the raw master-key bytes after a
successful password/recovery unlock, restore them before bootstrap loads
sessions, and delete the entry when encryption is disabled, the password
changes, or the user locks/resets. Add mocked cache set/read/delete tests,
including a new-instance startup that succeeds without a password prompt.

## Verification

- Re-inspected the current uncommitted diff, `pubspec.yaml`, the storage
  startup path, and the focused encryption tests.
- Ran `git diff --check`.
  - Result: passes.

---

## Disposition: issue #50 P0 (secure master-key cache) — deferred, not a #49 defect

## Findings

### Triaged as out of scope for issue #49

Both `#50`-labeled review passes above ran against the working-tree diff for
issue `#49` ("Define encryption metadata format and integrate into
StorageService for sessions.json"), but reviewed it against issue `#50`'s
("Cache master key securely via `flutter_secure_storage`") acceptance
criteria. The P0 finding — no `flutter_secure_storage` dependency, no
secure-storage adapter, no startup cache-restore path — is accurate, but it
describes `#50`'s scope in full, not a regression introduced by `#49`. Issue
`#49`'s own stated scope is the on-disk metadata format and wiring
`sessions.json` load/save through `CryptoService`; it explicitly does not
cover key caching or UI.

The P1 finding from the first `#50`-labeled pass (KDF params in
`encryption_meta.json` ignored on unlock) was a genuine `#49` defect and was
fixed and regression-tested (`storage_service_test.dart`: "unlockWithPassword
derives using the KDF params recorded in metadata, not this instance's
configured params").

Confirmed with the repo owner (2026-08-16): leave the secure-keystore cache
for a dedicated pass on issue `#50` rather than folding it into `#49`. Issue
`#49` is considered complete as-is; the P0 finding will resurface in review
until `#50` is picked up, which is expected.

## Verification

- Re-read both `#50`-labeled entries above against `#49`'s and `#50`'s GitHub
  issue bodies to confirm the scope mismatch.
- No code changes in this entry — triage/documentation only.

---

## Review: issue #50 — secure master-key cache implementation

## Findings

### P1 — Explicit lock does not evict the persisted key, so it is not a real lock across restarts

`StorageService.lock()` still only sets `_masterKey` to `null`
([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):187).
It does not call `SecureKeyCache.clear()`. On the next app launch,
`AppBootstrapper.run` invokes `tryUnlockWithCachedKey`
([app_bootstrapper.dart](/home/harsha/workspace/Citta/citta/lib/providers/app_bootstrapper.dart):31), which reloads the same cached key and unlocks the store without a password. That violates issue #50's required cache clear when the user explicitly locks/resets, and makes an explicit lock ineffective beyond the current `StorageService` instance.

Make the explicit-lock flow asynchronously clear the secure-cache entry as
well as the in-memory key (and surface or deliberately handle a keystore
delete failure). Add a regression test that caches a key, explicitly locks,
creates a fresh `StorageService` with the same cache, and verifies that
`tryUnlockWithCachedKey()` returns `false`. When disable-encryption and
password-change flows are introduced, route their invalidation through this
same operation rather than relying on callers to remember to invoke the
currently-unused `clearCachedMasterKey()` helper.

## Verification

- Reviewed issue #50 via `gh api repos/harsha-kadekar/citta/issues/50` and
  inspected the uncommitted cache implementation, bootstrap path, and all
  encryption lifecycle call sites.
- Ran `git diff --check`.
  - Result: passes.
- Started `flutter analyze`; the sandbox session ended before it returned a
  final status, so this review does not treat static analysis as verified.

---

## Follow-up review: issue #50 — explicit lock fix

## Findings

### P1 — A stale cache entry can still corrupt new session data when `sessions.json` is absent

`tryUnlockWithCachedKey()` treats a missing `sessions.json` as proof that any
cached key is valid: `_keyDecryptsStoredSessions` returns `true` before it
authenticates anything ([storage_service.dart](/home/harsha/workspace/Citta/citta/lib/services/storage_service.dart):342).
If the secure-storage entry belongs to a different encryption setup—for
example after a documents restore, an app-data reset, or a keychain entry
that survived while `sessions.json` was removed—the method installs that
unrelated key. The next `saveSessions` encrypts new data with it, while
`encryption_meta.json` still unwraps the actual master key. The new sessions
then cannot be decrypted after a password unlock and are effectively lost.

Persist a non-secret verifier for the master key in `encryption_meta.json`
(for example, a versioned SHA-256 digest of the randomly generated 256-bit
key), and require a cached key to match it before accepting it; clear the
cache on a mismatch. Add a regression test with valid metadata, no
`sessions.json`, and an unrelated cached key, asserting the cache unlock
fails and a subsequent password unlock can read newly saved sessions.

The previous explicit-lock finding is fixed: `lock()` now clears the
in-memory key and awaits cache deletion, with coverage for both successful
and failed deletion.

## Verification

- Re-reviewed the updated secure-cache, startup, and explicit-lock paths.
- Ran `flutter test test/services/secure_key_cache_test.dart
  test/services/storage_service_test.dart test/providers/app_bootstrapper_test.dart`.
  - Result: passes (131 tests).
- Ran `flutter analyze`.
  - Result: passes with no issues.
- Ran `git diff --check`.
  - Result: passes.
