import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/config_model.dart';
import '../models/encryption_metadata.dart';
import '../models/session_model.dart';
import '../models/quote_model.dart';
import 'crypto_service.dart';
import 'secure_key_cache.dart';

class StorageService {
  Future<String>? _basePathFuture;
  final _writeLock = _AsyncLock();
  final CryptoService _cryptoService;
  final SecureKeyCache _secureKeyCache;

  /// The unwrapped master key, held only in memory. Set by [enableEncryption]
  /// or a successful [unlockWithPassword]/[tryUnlockWithCachedKey]; cleared
  /// by [lock]. Never null once set for the lifetime of this instance unless
  /// explicitly locked.
  SecretKey? _masterKey;

  /// Set once [loadConfig] has seen that the app was used before. Startup
  /// can clear the evidence (such as an in-progress session) before the first
  /// config is saved, and the palette must not change in between.
  bool _hasEarlierData = false;

  StorageService({CryptoService? cryptoService, SecureKeyCache? secureKeyCache})
      : _cryptoService = cryptoService ?? CryptoService(),
        _secureKeyCache = secureKeyCache ?? SecureStorageKeyCache();

  @visibleForTesting
  StorageService.withBasePath(
    String basePath, {
    CryptoService? cryptoService,
    SecureKeyCache? secureKeyCache,
  })  : _basePathFuture = Future.value(basePath),
        _cryptoService = cryptoService ?? CryptoService(),
        _secureKeyCache = secureKeyCache ?? InMemoryKeyCache();

  Future<String> get basePath => _basePathFuture ??= _resolveBasePath();

  Future<String> _resolveBasePath() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return dir.path;
    } catch (e) {
      _basePathFuture = null;
      rethrow;
    }
  }

  /// Runs [action] exclusively with respect to every other call made
  /// through this method and every import (see [importData] /
  /// [importValidated]), which use the same lock internally. Callers that
  /// mutate config, sessions, or user quotes outside of an import (e.g.
  /// `AppState.updateConfig`, `AppState.addSession`, `QuoteService`) must
  /// route those saves through here so they can never interleave with an
  /// in-flight import's snapshot-then-write sequence — otherwise a stale
  /// import snapshot could roll back over a concurrent edit, or a
  /// concurrent edit could be silently dropped by an import's write.
  Future<T> runExclusive<T>(Future<T> Function() action) =>
      _writeLock.run(action);

  // --- Atomic Write ---

  /// Writes data atomically: write to .tmp, rename original to .bak, rename .tmp to target.
  Future<void> _atomicWrite(String filePath, String content) async {
    final file = File(filePath);
    final tmpFile = File('$filePath.tmp');
    final bakFile = File('$filePath.bak');

    // Step 1: Write to .tmp
    await tmpFile.writeAsString(content, flush: true);

    // Step 2: Rename original to .bak (if exists)
    if (await file.exists()) {
      if (await bakFile.exists()) {
        await bakFile.delete();
      }
      await file.rename(bakFile.path);
    }

    // Step 3: Rename .tmp to target. This is the commit point — once it
    // succeeds, the new content is live, so nothing after this may cause
    // the write to be (mis)reported as failed.
    await tmpFile.rename(filePath);

    // Step 4: Best-effort cleanup of the now-redundant .bak file. A failure
    // here must not make an already-committed write look like it failed —
    // a lingering .bak is already handled safely by recoverIfNeeded() on
    // the next load.
    try {
      if (await bakFile.exists()) {
        await bakFile.delete();
      }
    } catch (_) {}
  }

  /// On startup, recover from interrupted writes.
  ///
  /// Recovery is best-effort: if something obstructs it (e.g. a directory
  /// sitting at the target path after a botched write), the failure is
  /// swallowed here rather than propagated, since callers already treat a
  /// missing or corrupt main file as a safe, handled case.
  Future<void> recoverIfNeeded(String filePath) async {
    try {
      final file = File(filePath);
      final tmpFile = File('$filePath.tmp');
      final bakFile = File('$filePath.bak');

      if (await file.exists()) {
        // Main file is fine; clean up leftover tmp/bak
        if (await tmpFile.exists()) await tmpFile.delete();
        if (await bakFile.exists()) await bakFile.delete();
        return;
      }

      // Main file missing — try to recover
      if (await tmpFile.exists()) {
        // .tmp exists but main doesn't: the rename from .tmp to main failed
        await tmpFile.rename(filePath);
        if (await bakFile.exists()) await bakFile.delete();
      } else if (await bakFile.exists()) {
        // .bak exists but main and .tmp don't: restore from backup
        await bakFile.rename(filePath);
      }
    } catch (_) {}
  }

  // --- Corrupt file handling ---

  /// Renames a corrupt file to `<path>.bak_corrupt` for manual recovery,
  /// deleting any previously saved corrupt backup first.
  Future<void> _saveCorrupt(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return;
    final corruptFile = File('$filePath.bak_corrupt');
    if (await corruptFile.exists()) await corruptFile.delete();
    await file.rename(corruptFile.path);
  }

  // --- Config ---

  Future<String> get _configPath async => '${await basePath}/config.json';

  Future<ConfigModel> loadConfig() async {
    final path = await _configPath;
    await recoverIfNeeded(path);
    final file = File(path);
    if (!await file.exists()) {
      return await _findEarlierData() ? _lostConfig() : ConfigModel();
    }
    try {
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      return ConfigModel.fromJson(json);
    } catch (_) {
      await _saveCorrupt(path);
      return _lostConfig();
    }
  }

  /// Defaults for someone who already used the app but has no readable
  /// config. They keep the original palette rather than the one new installs
  /// start with (issue #200).
  ConfigModel _lostConfig() {
    _hasEarlierData = true;
    return ConfigModel(colorPalette: ConfigModel.legacyColorPalette);
  }

  /// Whether the app was used before, although there is no config file. It
  /// may have been corrupt and moved away, or never written: releases before
  /// the language picker wrote it only once a setting changed.
  Future<bool> _findEarlierData() async {
    if (_hasEarlierData) return true;
    final paths = [
      await _configPath,
      await _sessionsPath,
      await _userQuotesPath,
      await _inProgressPath,
      await _encryptionMetaPath,
    ];
    for (final path in paths) {
      // Including what an interrupted write or a corrupt file leaves behind.
      for (final suffix in ['', '.tmp', '.bak', '.bak_corrupt']) {
        if (await File('$path$suffix').exists()) return true;
      }
    }
    return false;
  }

  Future<void> saveConfig(ConfigModel config) async {
    final path = await _configPath;
    final content = const JsonEncoder.withIndent('  ').convert(config.toJson());
    await _atomicWrite(path, content);
  }

  // --- Encryption ---

  Future<String> get _encryptionMetaPath async =>
      '${await basePath}/encryption_meta.json';

  /// Whether encryption has been set up on this device (metadata file
  /// exists), independent of whether this instance currently holds the
  /// unwrapped master key — see [isUnlocked] for that.
  Future<bool> get isEncryptionEnabled async =>
      File(await _encryptionMetaPath).exists();

  /// Whether a recovery key has already been committed via
  /// [commitRecoveryKey] — false both when encryption isn't enabled at all
  /// and when it's enabled but setup hasn't reached that step yet (a
  /// candidate may have been prepared via [prepareRecoveryKey] without being
  /// committed). Lets a resumed first-time-setup flow (issue #59) tell
  /// whether it still needs to show the recovery-key screen without ever
  /// risking generating a second one for a key that's already been shown.
  Future<bool> get hasRecoveryKey async {
    final metadata = await _readEncryptionMetadata();
    return metadata?.wrappedMasterKeyRecovery != null;
  }

  /// Whether this instance currently holds the unwrapped master key in
  /// memory, i.e. [saveSessions] will write ciphertext and [loadSessions]
  /// can read it back.
  bool get isUnlocked => _masterKey != null;

  /// Clears the in-memory master key and the persisted secure-storage cache
  /// (see [clearCachedMasterKey]) — an explicit lock must require the
  /// password again, not be silently undone by [tryUnlockWithCachedKey] on
  /// the next launch. Subsequent saves revert to plaintext and reads of
  /// already-encrypted files will throw [StorageLockedException] until
  /// unlocked again.
  ///
  /// The in-memory key is cleared first and unconditionally, so this
  /// instance is locked even if the cache clear below fails. That failure
  /// is not swallowed, though — it is rethrown so callers know the OS
  /// keystore may still hold a cached key (e.g. a fresh instance could
  /// still auto-unlock via [tryUnlockWithCachedKey] until the clear is
  /// retried successfully).
  Future<void> lock() async {
    _masterKey = null;
    await clearCachedMasterKey();
  }

  /// Generates a new master key, wraps it under a key derived from
  /// [password], and persists the result to `encryption_meta.json`. Any
  /// sessions already on disk are migrated to the encrypted envelope format
  /// immediately, so "enabled" always means "protected on disk right now",
  /// not just "future saves will be protected". Sets the in-memory master
  /// key so subsequent saves are encrypted immediately.
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  ///
  /// Throws [StateError] if encryption is already enabled on this device —
  /// re-running setup would silently discard the previous master key (and
  /// permanently strand any data already encrypted under it).
  Future<void> enableEncryption({required String password}) {
    return _writeLock.run(() async {
      if (await isEncryptionEnabled) {
        throw StateError('encryption is already enabled');
      }

      final existingSessions = await loadSessions();

      final salt = _cryptoService.generateSalt();
      final passwordKey = await _cryptoService.deriveKeyFromPassword(
        password: password,
        salt: salt,
      );
      final masterKey = await _cryptoService.generateMasterKey();
      final wrapped = await _cryptoService.wrapKey(
        keyToWrap: masterKey,
        wrappingKey: passwordKey,
      );

      final metadata = EncryptionMetadata(
        salt: salt,
        kdfMemoryKiB: _cryptoService.argon2MemoryKiB,
        kdfIterations: _cryptoService.argon2Iterations,
        kdfParallelism: _cryptoService.argon2Parallelism,
        wrappedMasterKeyPassword: wrapped,
        masterKeyVerifier: await _cryptoService.masterKeyVerifier(masterKey),
      );
      final path = await _encryptionMetaPath;
      final content =
          const JsonEncoder.withIndent('  ').convert(metadata.toJson());
      await _atomicWrite(path, content);

      _masterKey = masterKey;
      await _cacheMasterKeyBestEffort(masterKey);
      await saveSessions(existingSessions);
    });
  }

  /// Generates a random recovery key and wraps a second copy of the
  /// in-memory master key under a key derived from it — entirely in memory;
  /// nothing is written to disk. The caller (the recovery-key display
  /// screen) is expected to show [PendingRecoveryKey.recoveryKey] and only
  /// persist it via [commitRecoveryKey] once the user has explicitly
  /// acknowledged saving it elsewhere. Discarding the result (e.g. the
  /// screen is disposed before acknowledgment) leaves no trace on disk, so a
  /// later call simply generates a fresh candidate rather than ever being
  /// permanently stuck on an unrecoverable, already-persisted wrap.
  ///
  /// Throws [StateError] if this instance isn't currently unlocked (there is
  /// no master key in memory to wrap).
  Future<PendingRecoveryKey> prepareRecoveryKey() async {
    final masterKey = _masterKey;
    if (masterKey == null) {
      throw StateError(
        'cannot set up a recovery key before encryption is unlocked',
      );
    }

    final recoveryKey = _cryptoService.generateRecoveryKey();
    final recoverySalt = _cryptoService.generateSalt();
    final recoveryWrappingKey = await _cryptoService.deriveKeyFromPassword(
      password: recoveryKey,
      salt: recoverySalt,
    );
    final wrapped = await _cryptoService.wrapKey(
      keyToWrap: masterKey,
      wrappingKey: recoveryWrappingKey,
    );

    return PendingRecoveryKey(
      recoveryKey: recoveryKey,
      recoverySalt: recoverySalt,
      wrappedMasterKey: wrapped,
    );
  }

  /// Persists a [pending] recovery key setup — produced by
  /// [prepareRecoveryKey] and, by this point, acknowledged as saved by the
  /// user — alongside the existing password-wrapped copy in
  /// `encryption_meta.json`. The plaintext recovery key itself is never
  /// written to disk, only the wrapped payload derived from it.
  ///
  /// Throws [StateError] if a recovery key has already been committed —
  /// committing again would silently strand whatever the previous recovery
  /// key protects, since the caller has no way to know it's about to be
  /// replaced.
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  Future<void> commitRecoveryKey(PendingRecoveryKey pending) {
    return _writeLock.run(() async {
      final path = await _encryptionMetaPath;
      final json =
          jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;
      final metadata = EncryptionMetadata.fromJson(json);
      if (metadata.wrappedMasterKeyRecovery != null) {
        throw StateError('a recovery key has already been set up');
      }

      final updated = EncryptionMetadata(
        version: metadata.version,
        salt: metadata.salt,
        kdfMemoryKiB: metadata.kdfMemoryKiB,
        kdfIterations: metadata.kdfIterations,
        kdfParallelism: metadata.kdfParallelism,
        wrappedMasterKeyPassword: metadata.wrappedMasterKeyPassword,
        wrappedMasterKeyRecovery: pending.wrappedMasterKey,
        recoverySalt: pending.recoverySalt,
        masterKeyVerifier: metadata.masterKeyVerifier,
      );
      final content =
          const JsonEncoder.withIndent('  ').convert(updated.toJson());
      await _atomicWrite(path, content);
    });
  }

  /// Attempts to unwrap the master key using [password] against the stored
  /// metadata. On success, sets the in-memory master key and returns true.
  /// Returns false — without altering any existing in-memory key — if the
  /// metadata file is missing or [password] is wrong. A corrupt/malformed
  /// metadata file is a distinct failure from a wrong password, so it is
  /// not swallowed here — it propagates rather than being reported
  /// indistinguishably as "wrong password".
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  Future<bool> unlockWithPassword(String password) {
    return _writeLock.run(() async {
      final metadata = await _readEncryptionMetadata();
      if (metadata == null) return false;
      return _unwrapAndUnlock(
        metadata: metadata,
        wrapped: metadata.wrappedMasterKeyPassword,
        salt: metadata.salt,
        secret: password,
      );
    });
  }

  /// Attempts to unwrap the master key using [recoveryKey] against the
  /// stored metadata's recovery wrap. Mirrors [unlockWithPassword]: returns
  /// false — without altering any existing in-memory key — if the metadata
  /// file is missing, no recovery key has ever been committed (see
  /// [commitRecoveryKey]), or [recoveryKey] is wrong. A corrupt/malformed
  /// metadata file is a distinct failure, so it is not swallowed here — it
  /// propagates rather than being reported indistinguishably as "wrong
  /// recovery key".
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  Future<bool> unlockWithRecoveryKey(String recoveryKey) {
    return _writeLock.run(() async {
      final metadata = await _readEncryptionMetadata();
      if (metadata == null) return false;
      final wrappedRecovery = metadata.wrappedMasterKeyRecovery;
      final recoverySalt = metadata.recoverySalt;
      if (wrappedRecovery == null || recoverySalt == null) return false;
      return _unwrapAndUnlock(
        metadata: metadata,
        wrapped: wrappedRecovery,
        salt: recoverySalt,
        secret: recoveryKey,
      );
    });
  }

  /// Verifies [currentPassword] against the stored password-wrapped master
  /// key, then re-wraps that same master key under a newly-derived key from
  /// [newPassword] (with a fresh salt), replacing `wrappedMasterKeyPassword`
  /// and its salt in `encryption_meta.json`. The master key itself never
  /// changes, so `sessions.json` is not touched, the recovery-key wrap (if
  /// any) keeps working unchanged, and [EncryptionMetadata.masterKeyVerifier]
  /// stays valid — no re-caching of the unwrapped master key is needed
  /// either, since [SecureKeyCache] stores that same, unchanged key.
  ///
  /// Sets this instance's in-memory master key on success (whether or not it
  /// was already unlocked) — verifying [currentPassword] against the stored
  /// wrap proves it.
  ///
  /// Returns false — without altering anything on disk or in memory — if
  /// [currentPassword] is wrong. Throws [StateError] if encryption isn't
  /// enabled on this device. A corrupt/malformed metadata file propagates
  /// rather than being reported indistinguishably as "wrong password".
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _writeLock.run(() async {
      final metadata = await _readEncryptionMetadata();
      if (metadata == null) {
        throw StateError('encryption is not enabled');
      }

      final currentKdf = CryptoService(
        argon2MemoryKiB: metadata.kdfMemoryKiB,
        argon2Iterations: metadata.kdfIterations,
        argon2Parallelism: metadata.kdfParallelism,
      );
      final currentWrappingKey = await currentKdf.deriveKeyFromPassword(
        password: currentPassword,
        salt: metadata.salt,
      );

      final SecretKey masterKey;
      try {
        masterKey = await _cryptoService.unwrapKey(
          wrapped: metadata.wrappedMasterKeyPassword,
          wrappingKey: currentWrappingKey,
        );
      } on CryptoAuthenticationException {
        return false;
      }

      final newSalt = _cryptoService.generateSalt();
      final newWrappingKey = await _cryptoService.deriveKeyFromPassword(
        password: newPassword,
        salt: newSalt,
      );
      final newWrapped = await _cryptoService.wrapKey(
        keyToWrap: masterKey,
        wrappingKey: newWrappingKey,
      );

      final updated = EncryptionMetadata(
        version: metadata.version,
        salt: newSalt,
        kdfMemoryKiB: _cryptoService.argon2MemoryKiB,
        kdfIterations: _cryptoService.argon2Iterations,
        kdfParallelism: _cryptoService.argon2Parallelism,
        wrappedMasterKeyPassword: newWrapped,
        wrappedMasterKeyRecovery: metadata.wrappedMasterKeyRecovery,
        recoverySalt: metadata.recoverySalt,
        masterKeyVerifier: metadata.masterKeyVerifier,
      );
      final path = await _encryptionMetaPath;
      final content =
          const JsonEncoder.withIndent('  ').convert(updated.toJson());
      await _atomicWrite(path, content);

      _masterKey = masterKey;
      return true;
    });
  }

  /// Reads and parses `encryption_meta.json`, or null if it doesn't exist
  /// (encryption was never enabled on this device). Shared by
  /// [unlockWithPassword] and [unlockWithRecoveryKey]. A corrupt/malformed
  /// file is a distinct failure from "doesn't exist", so it propagates
  /// rather than being swallowed into a false here.
  Future<EncryptionMetadata?> _readEncryptionMetadata() async {
    final path = await _encryptionMetaPath;
    final file = File(path);
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return EncryptionMetadata.fromJson(json);
  }

  /// Derives a wrapping key from [secret] using the KDF params recorded in
  /// [metadata] (not this instance's configured params: the two only
  /// coincide today because there has only ever been one set of defaults —
  /// recording them per install is what lets a future change to those
  /// defaults happen without breaking installs encrypted under the old
  /// ones) and [salt], then attempts to unwrap [wrapped] with it. On
  /// success, sets the in-memory master key, migrates a legacy
  /// verifier-less [metadata] if needed, best-effort caches the key, and
  /// returns true. Returns false — without altering any existing in-memory
  /// key — if [secret] is wrong. Shared by [unlockWithPassword] and
  /// [unlockWithRecoveryKey], which differ only in which wrapped
  /// payload/salt pair they pass in.
  Future<bool> _unwrapAndUnlock({
    required EncryptionMetadata metadata,
    required EncryptedPayload wrapped,
    required List<int> salt,
    required String secret,
  }) async {
    final unlockKdf = CryptoService(
      argon2MemoryKiB: metadata.kdfMemoryKiB,
      argon2Iterations: metadata.kdfIterations,
      argon2Parallelism: metadata.kdfParallelism,
    );
    final wrappingKey = await unlockKdf.deriveKeyFromPassword(
      password: secret,
      salt: salt,
    );
    try {
      final masterKey = await _cryptoService.unwrapKey(
        wrapped: wrapped,
        wrappingKey: wrappingKey,
      );
      _masterKey = masterKey;
      if (metadata.masterKeyVerifier == null) {
        final path = await _encryptionMetaPath;
        await _migrateMetadataWithVerifier(path, metadata, masterKey);
      }
      await _cacheMasterKeyBestEffort(masterKey);
      return true;
    } on CryptoAuthenticationException {
      return false;
    }
  }

  /// Rewrites `encryption_meta.json` to add a [EncryptionMetadata.masterKeyVerifier]
  /// for metadata written before that field existed, now that [password]
  /// has been confirmed correct and [masterKey] is known — this is the only
  /// point where a verifier can be computed for such an install, since
  /// deriving it requires the unwrapped master key. Best-effort: a write
  /// failure here must not turn an otherwise-successful password unlock
  /// into a failure; the migration is simply retried on the next
  /// successful password unlock.
  Future<void> _migrateMetadataWithVerifier(
    String path,
    EncryptionMetadata legacyMetadata,
    SecretKey masterKey,
  ) async {
    try {
      final migrated = EncryptionMetadata(
        version: legacyMetadata.version,
        salt: legacyMetadata.salt,
        kdfMemoryKiB: legacyMetadata.kdfMemoryKiB,
        kdfIterations: legacyMetadata.kdfIterations,
        kdfParallelism: legacyMetadata.kdfParallelism,
        wrappedMasterKeyPassword: legacyMetadata.wrappedMasterKeyPassword,
        wrappedMasterKeyRecovery: legacyMetadata.wrappedMasterKeyRecovery,
        recoverySalt: legacyMetadata.recoverySalt,
        masterKeyVerifier: await _cryptoService.masterKeyVerifier(masterKey),
      );
      final content =
          const JsonEncoder.withIndent('  ').convert(migrated.toJson());
      await _atomicWrite(path, content);
    } catch (_) {}
  }

  /// Caches [key] for a later [tryUnlockWithCachedKey] call, swallowing any
  /// failure. Caching is a convenience (avoiding a repeat password prompt),
  /// not a security-critical step — a keystore write failure here must not
  /// block [enableEncryption] or [unlockWithPassword] from completing an
  /// otherwise-successful unlock, nor strand [enableEncryption] behind its
  /// "already enabled" guard with no way to retry.
  Future<void> _cacheMasterKeyBestEffort(SecretKey key) async {
    try {
      await _secureKeyCache.save(key);
    } catch (_) {}
  }

  /// Attempts to restore the master key from the secure cache without a
  /// password — e.g. on app startup, so a device that has already unlocked
  /// once isn't prompted again. Returns true if the instance is unlocked
  /// afterwards (either it already was, or a valid cached key was found);
  /// false if encryption isn't enabled, nothing is cached, the cache itself
  /// is unreadable (corrupt entry, keystore unavailable), or the cached key
  /// doesn't match `encryption_meta.json`'s [EncryptionMetadata.masterKeyVerifier]
  /// (e.g. stale relative to a documents restore, or an unrelated keystore
  /// entry left behind by a reset) — in every such case callers should fall
  /// back to prompting for a password. Never throws: a caching-layer
  /// failure must not be able to abort app startup.
  ///
  /// The verifier check runs regardless of whether sessions.json exists
  /// yet: relying on a successful decrypt of that file alone would accept
  /// any cached key when there's nothing on disk to decrypt against, which
  /// would let saveSessions() silently encrypt new data under a wrong key
  /// that the real master key (found later via [unlockWithPassword]) can
  /// never decrypt again.
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  Future<bool> tryUnlockWithCachedKey() {
    return _writeLock.run(() async {
      if (_masterKey != null) return true;
      if (!await isEncryptionEnabled) return false;

      final SecretKey cached;
      try {
        final read = await _secureKeyCache.read();
        if (read == null) return false;
        cached = read;
      } catch (_) {
        return false;
      }

      if (!await _matchesStoredMasterKeyVerifier(cached)) {
        try {
          await _secureKeyCache.clear();
        } catch (_) {}
        return false;
      }

      _masterKey = cached;
      return true;
    });
  }

  /// Returns true if [candidateKey]'s digest matches the
  /// [EncryptionMetadata.masterKeyVerifier] recorded in
  /// `encryption_meta.json` when this instance was set up — i.e.
  /// [candidateKey] really is this install's master key, not just some
  /// other key that happens to be present. Used by [tryUnlockWithCachedKey]
  /// to reject a stale or unrelated cached key up front, independent of
  /// whether there's any encrypted file on disk yet to test-decrypt.
  ///
  /// Returns false — never true — if the stored metadata predates
  /// [EncryptionMetadata.masterKeyVerifier] (null field): there is nothing
  /// to check a candidate key against yet, and a missing verifier must
  /// never be silently treated as a match, even if the cached key happens
  /// to be correct. [unlockWithPassword] migrates such metadata to add a
  /// verifier the next time the user unlocks with their password.
  Future<bool> _matchesStoredMasterKeyVerifier(SecretKey candidateKey) async {
    final path = await _encryptionMetaPath;
    final json =
        jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;
    final metadata = EncryptionMetadata.fromJson(json);
    final storedVerifier = metadata.masterKeyVerifier;
    if (storedVerifier == null) return false;
    final candidateVerifier =
        await _cryptoService.masterKeyVerifier(candidateKey);
    return candidateVerifier == storedVerifier;
  }

  /// Removes the master key from the secure cache, without affecting the
  /// in-memory key held by this instance. Called by [lock] as part of an
  /// explicit lock; also intended to be called directly by future flows
  /// that must invalidate the cache without necessarily locking this
  /// instance's in-memory key too — e.g. disabling encryption, or changing
  /// the password (the old cache entry is stale once re-wrapped).
  Future<void> clearCachedMasterKey() => _secureKeyCache.clear();

  /// Reverses [enableEncryption]: decrypts `sessions.json` back to plaintext
  /// and discards `encryption_meta.json`, the in-memory master key, and the
  /// secure-storage cache — a full return to pre-encryption behavior. Session
  /// content is preserved exactly; only its on-disk format changes.
  ///
  /// The plaintext `sessions.json` write is committed *before*
  /// `encryption_meta.json` is removed, not after — so an interruption
  /// between the two steps leaves the password/recovery key still able to
  /// unlock (the metadata is untouched) and [loadSessions] reads the
  /// now-plaintext file straight through regardless of whether a master key
  /// is available. The only visible effect of such an interruption is that
  /// this device still reports [isEncryptionEnabled], and the toggle simply
  /// needs to be retried — never lost data. Removing the metadata first
  /// would instead risk stranding an unmigrated ciphertext file with no
  /// remaining way to derive its key.
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent save or import.
  ///
  /// Throws [StateError] if encryption isn't enabled on this device —
  /// nothing to disable. Throws [StorageLockedException] if this instance
  /// hasn't been unlocked — there is no master key in memory to decrypt the
  /// existing `sessions.json`.
  Future<void> disableEncryption() {
    return _writeLock.run(() async {
      if (!await isEncryptionEnabled) {
        throw StateError('encryption is not enabled');
      }
      if (_masterKey == null) {
        throw const StorageLockedException(
          'cannot disable encryption before unlocking',
        );
      }

      final sessions = await loadSessions();
      final path = await _sessionsPath;
      await _atomicWrite(path, _plainSessionsContent(sessions));

      await deleteEncryptionMetadataFile();

      // Best-effort from here: the device is already fully decrypted on
      // disk (metadata gone, sessions.json plaintext), so a keystore
      // failure clearing the cached key must not make an
      // otherwise-successful disableEncryption() report failure — unlike
      // lock() (which surfaces this same failure deliberately), a stale
      // cache entry left behind here is harmless, since
      // tryUnlockWithCachedKey() checks isEncryptionEnabled first and will
      // refuse to use it regardless.
      _masterKey = null;
      try {
        await clearCachedMasterKey();
      } catch (_) {}
    });
  }

  /// Deletes `encryption_meta.json`, if present. Split out from
  /// [disableEncryption] (rather than inlined) purely so tests can override
  /// it to simulate a crash between that method's plaintext-write and
  /// metadata-delete steps.
  @visibleForTesting
  Future<void> deleteEncryptionMetadataFile() async {
    final file = File(await _encryptionMetaPath);
    if (await file.exists()) await file.delete();
  }

  // --- Sessions ---

  Future<String> get _sessionsPath async => '${await basePath}/sessions.json';

  /// Marker key on the on-disk envelope written by [_encodeSessionsContent]
  /// when a master key is in memory at save time.
  static const _encryptedMarkerKey = 'encrypted';

  /// Reads and, if necessary, decrypts the on-disk sessions content.
  ///
  /// Distinguishes a *locked* file (encrypted, but no master key available)
  /// from a *corrupt* one: the former throws [StorageLockedException] so
  /// [loadSessions] can let it propagate instead of treating it as
  /// corruption and renaming it away via `_saveCorrupt`. Genuine corruption
  /// (malformed JSON, failed GCM authentication) is left for the caller's
  /// existing try/catch to handle.
  Future<String> _readSessionsContent(File file) async {
    final raw = await file.readAsString();
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return raw;
    }
    if (decoded is! Map<String, dynamic> || decoded[_encryptedMarkerKey] != true) {
      return raw;
    }
    final masterKey = _masterKey;
    if (masterKey == null) {
      throw const StorageLockedException(
        'sessions.json is encrypted but no master key is available',
      );
    }
    final payload =
        EncryptedPayload.fromJson(decoded['payload'] as Map<String, dynamic>);
    final plaintext =
        await _cryptoService.decrypt(payload: payload, key: masterKey);
    return utf8.decode(plaintext);
  }

  /// Encrypts [content] into the on-disk envelope format when a master key
  /// is in memory; returns it unchanged when encryption has never been
  /// enabled (today's plaintext behavior). Throws [StorageLockedException]
  /// if encryption is enabled but this instance hasn't been unlocked —
  /// otherwise a save made in that state would silently downgrade
  /// previously-encrypted data back to plaintext with no error.
  Future<String> _encodeSessionsContent(String content) async {
    final masterKey = _masterKey;
    if (masterKey == null) {
      if (await isEncryptionEnabled) {
        throw const StorageLockedException(
          'encryption is enabled but no master key is available; '
          'cannot save sessions.json',
        );
      }
      return content;
    }
    final payload = await _cryptoService.encrypt(
      plaintext: utf8.encode(content),
      key: masterKey,
    );
    final envelope = {
      _encryptedMarkerKey: true,
      'payload': payload.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  Future<List<SessionModel>> loadSessions() async {
    final path = await _sessionsPath;
    await recoverIfNeeded(path);
    final file = File(path);
    if (!await file.exists()) {
      return [];
    }
    try {
      final content = await _readSessionsContent(file);
      final json = jsonDecode(content) as Map<String, dynamic>;
      final sessions = (json['sessions'] as List<dynamic>?)
              ?.map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return sessions;
    } on StorageLockedException {
      rethrow;
    } catch (_) {
      await _saveCorrupt(path);
      return [];
    }
  }

  Future<void> saveSessions(List<SessionModel> sessions) async {
    final path = await _sessionsPath;
    final content = _plainSessionsContent(sessions);
    await _atomicWrite(path, await _encodeSessionsContent(content));
  }

  /// The plaintext JSON encoding of [sessions], shared by [saveSessions]
  /// (which may then encrypt it) and [disableEncryption] (which writes it
  /// as-is).
  String _plainSessionsContent(List<SessionModel> sessions) {
    final json = {
      'sessions': sessions.map((s) => s.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(json);
  }

  // --- In-Progress Session ---

  Future<String> get _inProgressPath async =>
      '${await basePath}/in_progress_session.json';

  Future<void> saveInProgressSession({
    required String id,
    required DateTime startDate,
    required int elapsedSeconds,
    required String timerMode,
    required int targetDuration,
    bool? completedFully,
    DateTime? endDate,
  }) async {
    final path = await _inProgressPath;
    final json = {
      'id': id,
      'startDate': startDate.toUtc().toIso8601String(),
      'elapsedSeconds': elapsedSeconds,
      'timerMode': timerMode,
      'targetDuration': targetDuration,
      // Set only for a session that has ended but could not be stored
      // (issue #218), so recovery rebuilds it as it finished.
      if (completedFully != null) 'completedFully': completedFully,
      if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
    };
    final content = const JsonEncoder.withIndent('  ').convert(json);
    await _atomicWrite(path, content);
  }

  Future<Map<String, dynamic>?> loadInProgressSession() async {
    final path = await _inProgressPath;
    await recoverIfNeeded(path);
    final file = File(path);
    if (!await file.exists()) return null;
    try {
      final content = await file.readAsString();
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      await _saveCorrupt(path);
      return null;
    }
  }

  Future<void> clearInProgressSession() async {
    final path = await _inProgressPath;
    final file = File(path);
    if (await file.exists()) await file.delete();
    final tmp = File('$path.tmp');
    final bak = File('$path.bak');
    if (await tmp.exists()) await tmp.delete();
    if (await bak.exists()) await bak.delete();
  }

  // --- User Quotes ---

  Future<String> get _userQuotesPath async =>
      '${await basePath}/user_quotes.json';

  Future<List<QuoteModel>> loadUserQuotes() async {
    final path = await _userQuotesPath;
    await recoverIfNeeded(path);
    final file = File(path);
    if (!await file.exists()) {
      return [];
    }
    try {
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      final quotes = (json['quotes'] as List<dynamic>?)
              ?.map((e) => QuoteModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return quotes;
    } catch (_) {
      await _saveCorrupt(path);
      return [];
    }
  }

  Future<void> saveUserQuotes(List<QuoteModel> quotes) async {
    final path = await _userQuotesPath;
    final json = {
      'quotes': quotes.map((q) => q.toJson()).toList(),
    };
    final content = const JsonEncoder.withIndent('  ').convert(json);
    await _atomicWrite(path, content);
  }

  // --- Export / Import ---

  /// Import schema versions this build knows how to read.
  static const Set<int> supportedImportVersions = {1};

  /// Format version of the encrypted export envelope produced by
  /// [exportEncryptedData] — distinct from the inner payload's own
  /// `version` (see [supportedImportVersions]), which describes the
  /// plain-export schema it decrypts to.
  static const int _encryptedExportVersion = 1;
  static const _encryptedExportMarkerKey = 'encrypted';

  Future<String> exportAllData() async {
    final config = await loadConfig();
    final sessions = await loadSessions();
    final userQuotes = await loadUserQuotes();

    final exportData = {
      'version': 1,
      'exportDate': DateTime.now().toUtc().toIso8601String(),
      'config': config.toJson(),
      'sessions': sessions.map((s) => s.toJson()).toList(),
      'userQuotes': userQuotes.map((q) => q.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(exportData);
  }

  /// Like [exportAllData], but wraps the same payload in an encrypted
  /// envelope: the plain export JSON is encrypted under this instance's
  /// in-memory master key, and this device's own `encryption_meta.json`
  /// (salt, wrapped keys, KDF params, verifier) is bundled alongside the
  /// ciphertext so the export is self-contained — a recipient elsewhere
  /// only needs the password or recovery key, not this device, to unwrap
  /// it (see [decryptExportContent]).
  ///
  /// Throws [StateError] if encryption isn't enabled on this device.
  /// Throws [StorageLockedException] if this instance hasn't been unlocked.
  ///
  /// Runs under the same lock as [runExclusive] so it can never interleave
  /// with a concurrent [disableEncryption] — without this, a disable could
  /// delete `encryption_meta.json` between this method's enabled check and
  /// its metadata read, leaving nothing to bundle into the export.
  Future<String> exportEncryptedData() {
    return _writeLock.run(() async {
      final metadata = await _readEncryptionMetadata();
      if (metadata == null) {
        throw StateError('encryption is not enabled');
      }
      final masterKey = _masterKey;
      if (masterKey == null) {
        throw const StorageLockedException(
          'cannot export encrypted data before unlocking',
        );
      }

      final plainContent = await exportAllData();
      final payload = await _cryptoService.encrypt(
        plaintext: utf8.encode(plainContent),
        key: masterKey,
      );

      final envelope = {
        _encryptedExportMarkerKey: true,
        'version': _encryptedExportVersion,
        'exportDate': DateTime.now().toUtc().toIso8601String(),
        'encryptionMeta': metadata.toJson(),
        'payload': payload.toJson(),
      };
      return const JsonEncoder.withIndent('  ').convert(envelope);
    });
  }

  /// Returns true if [content] decodes as an encrypted export bundle
  /// produced by [exportEncryptedData], rather than a plain export payload
  /// (see [exportAllData]). Used by import flows to decide whether to
  /// prompt for a password/recovery key before validating the payload.
  bool isEncryptedExport(String content) {
    final json = _decodeJsonObject(content);
    return json != null && json[_encryptedExportMarkerKey] == true;
  }

  /// Attempts to decrypt an encrypted export bundle (see
  /// [exportEncryptedData]) using [secret] as either the password or
  /// recovery key recorded in the bundle's own embedded encryption
  /// metadata — entirely independent of this device's own encryption
  /// state or master key, so this works even when called on a fresh
  /// install with encryption never enabled locally. Tries [secret] as a
  /// password first, then — only if that fails — normalized (trimmed,
  /// uppercased) as a recovery key, mirroring
  /// `AppState.unlockWithPasswordOrRecoveryKey`.
  ///
  /// Returns the decrypted plain-export JSON (ready for
  /// [validateImportData]/[importData]) on success, or null — without
  /// writing anything to disk — if [content] isn't a valid encrypted
  /// export bundle or [secret] doesn't unwrap either wrapped key.
  Future<String?> decryptExportContent(String content, String secret) async {
    final json = _decodeJsonObject(content);
    if (json == null || json[_encryptedExportMarkerKey] != true) return null;

    final metaJson = json['encryptionMeta'];
    final payloadJson = json['payload'];
    if (metaJson is! Map<String, dynamic> ||
        payloadJson is! Map<String, dynamic>) {
      return null;
    }

    final EncryptionMetadata metadata;
    final EncryptedPayload payload;
    try {
      metadata = EncryptionMetadata.fromJson(metaJson);
      payload = EncryptedPayload.fromJson(payloadJson);
    } catch (_) {
      return null;
    }

    final masterKey = await _tryUnwrapExportMasterKey(metadata, secret);
    if (masterKey == null) return null;

    try {
      final plaintext =
          await _cryptoService.decrypt(payload: payload, key: masterKey);
      return utf8.decode(plaintext);
    } on CryptoAuthenticationException {
      return null;
    }
  }

  /// Tries [secret] as the password, then as the recovery key, against
  /// [metadata]'s own wrapped keys — shared by [decryptExportContent].
  /// Unlike [_unwrapAndUnlock], this never touches this instance's
  /// in-memory master key or secure-storage cache: the unwrapped key is
  /// used transiently to decrypt one export payload, not to unlock this
  /// device.
  ///
  /// [metadata]'s KDF parameters come straight from an externally-supplied
  /// file — unlike this device's own `encryption_meta.json`, they've never
  /// been validated. Two distinct hazards follow from that, handled
  /// separately:
  ///  - An invalid value (e.g. `parallelism: 0`) throws an [ArgumentError]
  ///    (release builds) or fails an `assert` (debug/test) from deep inside
  ///    the `cryptography` package the moment it's used to derive a key —
  ///    guarded by the broad `catch` below.
  ///  - A *valid but attacker-chosen* value (e.g. `memoryKiB` set to
  ///    whatever the largest value some policy would allow) is individually
  ///    fine but would still force real, expensive Argon2 work — a
  ///    denial-of-service on whoever opens the file, and one `catch` or
  ///    `Future.timeout` cannot interrupt, since Argon2 runs synchronously
  ///    on the calling isolate — before either wrapped key can even be
  ///    tried. [_isWithinImportKdfPolicy] rejects anything other than an
  ///    *exact* match to this instance's own configured KDF cost up front,
  ///    before any [CryptoService] is constructed, so the only cost an
  ///    import can ever trigger is the same cost this app already pays on
  ///    every normal [unlockWithPassword] — never a larger, attacker-picked
  ///    one.
  /// Either way, the failure is treated the same as a wrong secret: a
  /// corrupted/hand-edited/malicious export file must never crash the
  /// caller or force extra work, only fail to decrypt.
  Future<SecretKey?> _tryUnwrapExportMasterKey(
    EncryptionMetadata metadata,
    String secret,
  ) async {
    if (!_isWithinImportKdfPolicy(metadata)) return null;
    try {
      final kdf = CryptoService(
        argon2MemoryKiB: metadata.kdfMemoryKiB,
        argon2Iterations: metadata.kdfIterations,
        argon2Parallelism: metadata.kdfParallelism,
      );

      try {
        final passwordKey = await kdf.deriveKeyFromPassword(
          password: secret,
          salt: metadata.salt,
        );
        return await _cryptoService.unwrapKey(
          wrapped: metadata.wrappedMasterKeyPassword,
          wrappingKey: passwordKey,
        );
      } on CryptoAuthenticationException {
        // Fall through to a recovery-key attempt below.
      }

      final wrappedRecovery = metadata.wrappedMasterKeyRecovery;
      final recoverySalt = metadata.recoverySalt;
      if (wrappedRecovery == null || recoverySalt == null) return null;

      final recoveryKey = await kdf.deriveKeyFromPassword(
        password: CryptoService.normalizeRecoveryKeyInput(secret),
        salt: recoverySalt,
      );
      return await _cryptoService.unwrapKey(
        wrapped: wrappedRecovery,
        wrappingKey: recoveryKey,
      );
    } catch (_) {
      // Covers a wrong recovery key (CryptoAuthenticationException) as well
      // as invalid KDF parameters from the export file itself
      // (ArgumentError in release builds, a failed assert in debug/test) —
      // both are treated identically: fail to decrypt, don't crash.
      return null;
    }
  }

  /// True if [metadata]'s KDF cost parameters *exactly* match this
  /// instance's own configured [_cryptoService] — the only Argon2 cost this
  /// app will actually run for an externally-supplied encrypted export's
  /// `encryptionMeta.kdf` block. Checked by [_tryUnwrapExportMasterKey]
  /// *before* constructing a [CryptoService] or deriving anything, so an
  /// out-of-policy bundle is rejected as an ordinary decryption failure
  /// instead of being allowed to run Argon2 with an attacker-chosen cost
  /// first.
  ///
  /// A broad *range* (e.g. "up to 256 MiB, up to 16 iterations") still lets
  /// an attacker pick the maximum allowed cost every time — enough to
  /// exhaust memory or freeze the UI on a constrained device, since Argon2
  /// runs synchronously on the calling isolate and neither `catch` nor
  /// `Future.timeout` can interrupt it once started. Requiring an *exact*
  /// match instead means an import can never cost more than this app
  /// already pays on every normal [unlockWithPassword] — no new attack
  /// surface, regardless of what an attacker puts in the file.
  ///
  /// This does mean an export produced under a *different* KDF cost (e.g.
  /// after a future change to [CryptoService]'s constructor defaults) would
  /// stop importing on a device running that newer default. There has only
  /// ever been one default in this codebase's history (see
  /// [_unwrapAndUnlock]'s doc comment); if that ever changes, this needs to
  /// become a small allowlist of every historically-shipped tuple rather
  /// than a single exact match.
  bool _isWithinImportKdfPolicy(EncryptionMetadata metadata) {
    return metadata.kdfMemoryKiB == _cryptoService.argon2MemoryKiB &&
        metadata.kdfIterations == _cryptoService.argon2Iterations &&
        metadata.kdfParallelism == _cryptoService.argon2Parallelism;
  }

  /// Parses `version` from decoded JSON, accepting both an int (`1`) and a
  /// whole-number double (`1.0`, which is what `jsonDecode` produces for any
  /// JSON numeral written with a decimal point).
  int? _asVersionInt(dynamic value) {
    if (value is int) return value;
    if (value is double && value == value.truncateToDouble()) return value.toInt();
    return null;
  }

  /// Parses [value] as a list of [T] via [fromJson], or returns null if
  /// [value] isn't a list, contains a non-object entry, or any entry fails
  /// to parse. Validation and parsing happen in the same pass so callers
  /// never need to decode a list twice.
  List<T>? _parseValidList<T>(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value is! List) return null;
    try {
      return value.map((e) {
        if (e is! Map<String, dynamic>) {
          throw const FormatException('list entry is not an object');
        }
        return fromJson(e);
      }).toList();
    } catch (_) {
      return null;
    }
  }

  /// Merges [imported] into [original], skipping any entry whose id (per
  /// [idOf]) already exists in [original].
  List<T> _mergeById<T>(
    List<T> original,
    List<T> imported,
    Object Function(T item) idOf,
  ) {
    final merged = List<T>.from(original);
    final seenIds = original.map(idOf).toSet();
    for (final item in imported) {
      if (seenIds.add(idOf(item))) {
        merged.add(item);
      }
    }
    return merged;
  }

  Map<String, dynamic>? _decodeJsonObject(String content) {
    try {
      final decoded = jsonDecode(content);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  // The exact field shape of ConfigModel.toJson() for import schema version
  // 1. ConfigModel.fromJson() itself defaults missing/absent fields (for
  // backward-compatible loading of the app's own possibly-older config.json
  // on disk), so it cannot be relied on to reject a sparse or truncated
  // import payload — that must be checked explicitly first.
  static const _v1ConfigStringFields = [
    'timerMode', 'bellStart', 'bellEnd', 'bellInterval', 'themeMode', 'language',
  ];
  static const _v1ConfigIntFields = ['countdownDuration', 'intervalDuration'];
  static const _v1ConfigBoolFields = ['intervalEnabled', 'calendarViewEnabled'];
  static const _v1ConfigListFields = ['tags', 'quoteSources'];
  static const _v1ConfigNullableStringFields = ['backgroundMusic', 'userName'];

  bool _isValidV1ConfigJson(Map<String, dynamic> json) {
    for (final key in _v1ConfigStringFields) {
      if (json[key] is! String) return false;
    }
    for (final key in _v1ConfigIntFields) {
      if (json[key] is! int) return false;
    }
    for (final key in _v1ConfigBoolFields) {
      if (json[key] is! bool) return false;
    }
    for (final key in _v1ConfigListFields) {
      final value = json[key];
      if (value is! List || value.any((e) => e is! String)) return false;
    }
    for (final key in _v1ConfigNullableStringFields) {
      if (!json.containsKey(key)) return false;
      final value = json[key];
      if (value != null && value is! String) return false;
    }
    return true;
  }

  /// Parses and validates a decoded export payload: a supported `version`,
  /// a `config` object, a `sessions` list, and — if present — a `userQuotes`
  /// list, all of which must parse into their respective models. Returns
  /// null if any part is invalid.
  _ParsedImport? _parseImportJson(Map<String, dynamic> json) {
    final version = _asVersionInt(json['version']);
    if (version == null || !supportedImportVersions.contains(version)) {
      return null;
    }

    final configJson = json['config'];
    if (configJson is! Map<String, dynamic>) return null;
    if (!_isValidV1ConfigJson(configJson)) return null;
    final ConfigModel config;
    try {
      config = ConfigModel.fromJson(configJson);
    } catch (_) {
      return null;
    }

    final sessions = _parseValidList<SessionModel>(
      json['sessions'],
      SessionModel.fromJson,
    );
    if (sessions == null) return null;

    List<QuoteModel>? quotes;
    if (json.containsKey('userQuotes')) {
      quotes = _parseValidList<QuoteModel>(
        json['userQuotes'],
        QuoteModel.fromJson,
      );
      if (quotes == null) return null;
    }

    return _ParsedImport(config: config, sessions: sessions, quotes: quotes);
  }

  /// Validates that [content] is a well-formed, versioned export payload:
  /// the declared `version` is one this build supports, `config` and every
  /// `sessions` entry parse into their respective models, and — if present —
  /// every `userQuotes` entry does too. Returns the decoded JSON only when
  /// every part is valid, so that [importData] can never fail partway
  /// through because of malformed *data* (only real I/O errors remain
  /// possible there).
  Future<Map<String, dynamic>?> validateImportData(String content) async {
    final json = _decodeJsonObject(content);
    if (json == null) return null;
    return _parseImportJson(json) == null ? null : json;
  }

  /// Writes config, sessions, and (if present) user quotes as a single
  /// logical unit: the pre-import state of each is snapshotted first, and
  /// each write is staged as an [_ImportStep]. If any step fails partway
  /// through (e.g. an I/O error), every step that already succeeded is
  /// rolled back to its snapshot, in reverse order, before the error is
  /// rethrown — so a failed import never leaves a mix of old and new state.
  /// If a rollback step itself fails, that failure is not swallowed: it is
  /// reported via [ImportRollbackIncompleteException] so callers can tell a
  /// clean failure apart from one that may have left mixed state on disk.
  ///
  /// The entire snapshot-then-write sequence runs under the same lock as
  /// [runExclusive], so it can never interleave with another import or
  /// with a normal config/session/quote save made through that method — a
  /// second concurrent call (import or otherwise) simply waits its turn
  /// rather than racing the snapshot or the write.
  Future<void> _writeImport({
    required ConfigModel config,
    required List<SessionModel> sessions,
    required List<QuoteModel>? quotes,
    required bool replaceAll,
  }) {
    return _writeLock.run(() async {
      final hasQuotes = quotes != null;
      final originalConfig = await loadConfig();
      final originalSessions = await loadSessions();
      final originalQuotes =
          hasQuotes ? await loadUserQuotes() : const <QuoteModel>[];

      final finalSessions = replaceAll
          ? sessions
          : _mergeById<SessionModel>(originalSessions, sessions, (s) => s.id);

      List<QuoteModel>? finalQuotes;
      if (hasQuotes) {
        finalQuotes = replaceAll
            ? quotes
            : _mergeById<QuoteModel>(originalQuotes, quotes, (q) => q.id);
      }

      final steps = <_ImportStep>[
        _ImportStep(
          write: () => saveConfig(config),
          rollback: () => saveConfig(originalConfig),
        ),
        _ImportStep(
          write: () => saveSessions(finalSessions),
          rollback: () => saveSessions(originalSessions),
        ),
        if (hasQuotes)
          _ImportStep(
            write: () => saveUserQuotes(finalQuotes!),
            rollback: () => saveUserQuotes(originalQuotes),
          ),
      ];

      final completed = <_ImportStep>[];
      _ImportStep? inFlight;
      try {
        for (final step in steps) {
          inFlight = step;
          await step.write();
          completed.add(step);
          inFlight = null;
        }
      } catch (e) {
        // Roll back the step that threw too, not just the previously
        // completed ones: the underlying atomic write's rename can commit
        // the new content (or relocate the previous content to a backup
        // file) before a later filesystem operation in that same write
        // throws, so the failing step's own file cannot be assumed to
        // still hold its pre-import value.
        final toRollback = [
          if (inFlight != null) inFlight,
          ...completed.reversed,
        ];
        final rollbackErrors = <Object>[];
        for (final step in toRollback) {
          try {
            await step.rollback();
          } catch (rollbackError) {
            rollbackErrors.add(rollbackError);
          }
        }
        if (rollbackErrors.isNotEmpty) {
          throw ImportRollbackIncompleteException(e, rollbackErrors);
        }
        rethrow;
      }
    });
  }

  /// Applies a previously-[validateImportData]-checked payload. Does not
  /// itself check `version` — callers are expected to have validated the
  /// payload first (see [importValidated] for a single-pass alternative).
  Future<void> importData(
    Map<String, dynamic> data, {
    bool replaceAll = true,
  }) async {
    final config = ConfigModel
        .fromJson(data['config'] as Map<String, dynamic>)
        .sanitizeForDevice();

    final sessions = (data['sessions'] as List<dynamic>)
        .map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final quotes = data.containsKey('userQuotes')
        ? (data['userQuotes'] as List<dynamic>)
            .map((e) => QuoteModel.fromJson(e as Map<String, dynamic>))
            .toList()
        : null;

    await _writeImport(
      config: config,
      sessions: sessions,
      quotes: quotes,
      replaceAll: replaceAll,
    );
  }

  /// Validates and imports [content] in one pass, parsing the payload only
  /// once (unlike calling [validateImportData] followed by [importData],
  /// which each parse it independently). Returns false if the payload fails
  /// validation or the write fails for any reason (including a failed or
  /// incomplete rollback); never throws.
  Future<bool> importValidated(String content, {bool replaceAll = true}) async {
    final json = _decodeJsonObject(content);
    if (json == null) return false;
    final parsed = _parseImportJson(json);
    if (parsed == null) return false;
    try {
      await _writeImport(
        config: parsed.config.sanitizeForDevice(),
        sessions: parsed.sessions,
        quotes: parsed.quotes,
        replaceAll: replaceAll,
      );
    } on StorageLockedException {
      rethrow;
    } catch (_) {
      return false;
    }
    return true;
  }

  /// Builds the export without writing it anywhere: the file name
  /// (`citta_export_YYYY-MM-DD[_encrypted].json`) and its content. Set
  /// [encrypted] for the encrypted envelope from [exportEncryptedData]
  /// instead of the plain payload from [exportAllData]. "Save to file"
  /// hands this straight to the system save dialog, so nothing lands in
  /// the cache (issue #223).
  Future<({String fileName, String content})> prepareExport(
      {bool encrypted = false}) async {
    final content =
        encrypted ? await exportEncryptedData() : await exportAllData();
    final now = DateTime.now();
    final datePart =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final fileName =
        '$_exportFilePrefix$datePart${encrypted ? '_encrypted' : ''}.json';
    return (fileName: fileName, content: content);
  }

  /// Returns the path to the export file written to a temp directory, for
  /// sharing. Same name and content as [prepareExport].
  Future<String> writeExportFile({bool encrypted = false}) async {
    final export = await prepareExport(encrypted: encrypted);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${export.fileName}');
    await file.writeAsString(export.content);
    return file.path;
  }

  // --- Cache cleanup (issue #222) ---
  //
  // With encryption on, a plain export or an imported file left in the
  // app's cache would stay readable there. These helpers remove the copies
  // the app itself (or a plugin on its behalf) puts in the cache.

  static const _exportFilePrefix = 'citta_export_';

  /// How long [sweepExportCacheFiles] leaves share_plus's copy of a shared
  /// export alone. Android can kill Citta while the share target (Drive, a
  /// mail draft) still holds a content URI to that copy; a cold start in
  /// that window must not delete it from under the target.
  @visibleForTesting
  static const sharedCopyMinAge = Duration(hours: 1);

  /// Files modified less than this long before [sweepExportCacheFiles]
  /// started are kept: the sweep runs unawaited at startup, and an export
  /// or import the user starts meanwhile must not lose its file. The slack
  /// also covers file systems that store modification times in whole
  /// seconds.
  static const _sweepStartSlack = Duration(seconds: 2);

  /// Deletes the file [writeExportFile] returned, once it has been handed
  /// off. Best-effort: never throws, and only deletes a file inside the
  /// temporary directory, so it can't remove anything else.
  Future<void> deleteExportFile(String path) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final file = File(await _canonical(path));
      if (!_isInside(file.path, await _canonical(tempDir.path))) return;
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('StorageService: could not delete export file: $e');
    }
  }

  /// Reads the file the user picked for an import. On Android, file_picker
  /// copies it to `<cache>/file_picker/<millis>/`; that copy is deleted
  /// whether the read succeeds or fails, and the `<millis>` folder too once
  /// empty. A path anywhere else (for example the user's own backup, as
  /// returned on desktop) is never touched.
  Future<String> readImportFile(String path) async {
    try {
      return await File(path).readAsString();
    } finally {
      await _deletePickedCacheFile(path);
    }
  }

  Future<void> _deletePickedCacheFile(String path) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final pickerDir =
          await _canonical('${tempDir.path}${Platform.pathSeparator}file_picker');
      final file = File(await _canonical(path));
      if (!_isInside(file.path, pickerDir)) return;
      if (await file.exists()) await file.delete();
      final parent = file.parent;
      if (parent.path != pickerDir && await parent.list().isEmpty) {
        await parent.delete();
      }
    } catch (e) {
      debugPrint('StorageService: could not delete picked import file: $e');
    }
  }

  /// Removes export and import copies left in the cache: our own
  /// `citta_export_*.json` files, share_plus's copy of the last shared
  /// export (`<cache>/share_plus/`, which share_plus itself only clears at
  /// the next share), and picked `.json` files under `<cache>/file_picker/`
  /// (plus their folders once empty). A share_plus copy younger than
  /// [sharedCopyMinAge] is kept, since the share target may still be
  /// reading it, and so is any file written since the sweep started (see
  /// [_sweepStartSlack]). Other files — such as a custom bell under
  /// `file_picker/` — are left alone. Meant for app start. Best-effort:
  /// never throws.
  Future<void> sweepExportCacheFiles() =>
      _cacheSweep = _sweepExportCacheFiles();

  /// Completes once the last [sweepExportCacheFiles] call is done (at once
  /// if none ran). Await it before [writeExportFile]: an export reuses the
  /// per-day file name, so a sweep still running could otherwise delete a
  /// stale file of that name just after the new export overwrote it.
  Future<void> waitForCacheSweep() => _cacheSweep;

  Future<void> _cacheSweep = Future.value();

  Future<void> _sweepExportCacheFiles() async {
    try {
      final start = DateTime.now();
      final freshCutoff = start.subtract(_sweepStartSlack);
      final sharedCutoff = start.subtract(sharedCopyMinAge);
      final tempDir = await getTemporaryDirectory();
      final sep = Platform.pathSeparator;
      for (final (dir, isShareCopy) in [
        (tempDir, false),
        (Directory('${tempDir.path}${sep}share_plus'), true),
      ]) {
        if (!await dir.exists()) continue;
        await for (final entity in dir.list()) {
          final name = entity.uri.pathSegments.last;
          if (entity is! File ||
              !name.startsWith(_exportFilePrefix) ||
              !name.endsWith('.json')) {
            continue;
          }
          await _deleteIfNotAfter(
              entity, isShareCopy ? sharedCutoff : freshCutoff);
        }
      }

      final pickerDir = Directory('${tempDir.path}${sep}file_picker');
      if (!await pickerDir.exists()) return;
      await for (final sub in pickerDir.list()) {
        if (sub is! Directory) continue;
        try {
          var deletedAny = false;
          await for (final entity in sub.list()) {
            if (entity is File &&
                entity.path.toLowerCase().endsWith('.json') &&
                await _deleteIfNotAfter(entity, freshCutoff)) {
              deletedAny = true;
            }
          }
          // Only a folder this sweep emptied: one file_picker has just made
          // may not hold its file yet (it uses a new folder per pick).
          if (deletedAny && await sub.list().isEmpty) await sub.delete();
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('StorageService: cache sweep failed: $e');
    }
  }

  /// Deletes [file] unless it was modified after [cutoff], and returns
  /// whether it did. Never throws.
  static Future<bool> _deleteIfNotAfter(File file, DateTime cutoff) async {
    try {
      if ((await file.lastModified()).isAfter(cutoff)) return false;
      await file.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<String> _canonical(String path) async {
    try {
      return await File(path).resolveSymbolicLinks();
    } catch (_) {
      try {
        return await Directory(path).resolveSymbolicLinks();
      } catch (_) {
        return File(path).absolute.path;
      }
    }
  }

  static bool _isInside(String path, String dir) {
    final sep = Platform.pathSeparator;
    final prefix = dir.endsWith(sep) ? dir : '$dir$sep';
    return path.startsWith(prefix);
  }
}

/// An in-memory recovery key candidate produced by
/// [StorageService.prepareRecoveryKey], not yet persisted. Holding this
/// value is the only way [recoveryKey] exists anywhere — discarding it
/// (never passing it to [StorageService.commitRecoveryKey]) leaves no trace
/// on disk.
class PendingRecoveryKey {
  /// The plaintext recovery key to show the user. Never persisted as-is.
  final String recoveryKey;

  /// The salt used to derive the key that produced [wrappedMasterKey] from
  /// [recoveryKey].
  final List<int> recoverySalt;

  /// The master key, wrapped under a key derived from [recoveryKey].
  final EncryptedPayload wrappedMasterKey;

  const PendingRecoveryKey({
    required this.recoveryKey,
    required this.recoverySalt,
    required this.wrappedMasterKey,
  });
}

/// Thrown by [StorageService.loadSessions] and [StorageService.saveSessions]
/// when encryption is enabled but no master key is available in memory (not
/// yet unlocked). On load, this is distinct from a corrupt-file failure: the
/// underlying file is left untouched, so callers can prompt for unlock and
/// retry rather than losing data to `_saveCorrupt`. On save, it prevents a
/// write from silently downgrading already-encrypted data back to
/// plaintext.
class StorageLockedException implements Exception {
  final String message;

  const StorageLockedException(this.message);

  @override
  String toString() => 'StorageLockedException: $message';
}

/// A minimal FIFO async mutex. Queued actions run one at a time, in the
/// order they were submitted, regardless of whether an earlier action
/// succeeded or threw — so a failure never blocks the ones queued behind it.
class _AsyncLock {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() action) {
    final previous = _tail;
    final completer = Completer<void>();
    _tail = completer.future;
    return previous.then((_) => action()).whenComplete(completer.complete);
  }
}

/// A successfully parsed and schema-validated export payload, ready to hand
/// to [StorageService]'s internal write step.
class _ParsedImport {
  final ConfigModel config;
  final List<SessionModel> sessions;
  final List<QuoteModel>? quotes;

  const _ParsedImport({
    required this.config,
    required this.sessions,
    required this.quotes,
  });
}

/// One persisted entity's write and its corresponding rollback, used by
/// [StorageService]'s import transaction so a new persisted entity can be
/// added to the import flow by appending a step rather than hand-copying a
/// snapshot flag and a rollback branch.
class _ImportStep {
  final Future<void> Function() write;
  final Future<void> Function() rollback;

  const _ImportStep({required this.write, required this.rollback});
}

/// Thrown when an import fails and the automatic rollback could not fully
/// restore the pre-import state — meaning the files on disk may now hold a
/// mix of old and new data. This is strictly worse than a clean failed
/// import, so it is reported as a distinct type rather than silently
/// swallowed alongside the original failure.
class ImportRollbackIncompleteException implements Exception {
  final Object importError;
  final List<Object> rollbackErrors;

  ImportRollbackIncompleteException(this.importError, this.rollbackErrors);

  @override
  String toString() =>
      'ImportRollbackIncompleteException: import failed ($importError) and '
      'rollback did not fully complete ($rollbackErrors)';
}
