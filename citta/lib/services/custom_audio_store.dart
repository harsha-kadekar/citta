import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/audio_source.dart';
import '../models/config_model.dart';

/// Whether [source] is a custom audio file that no longer exists.
bool isCustomAudioMissing(AudioSource source) =>
    source.isCustom && !File(source.path!).existsSync();

/// Keeps the audio files the user picked for bells and background music in
/// the app's own files, under `<base>/custom_audio/` (issue #220).
///
/// file_picker hands back a copy in the app's cache, which the user (or the
/// system) can clear at any time, silencing the bell. Every picked file is
/// therefore copied here, and the config stores the copy's path. [prune]
/// deletes the copies the config no longer uses.
class CustomAudioStore {
  /// [baseDir] is asked for the folder each time, so that a failed lookup
  /// (which `StorageService.basePath` retries) isn't kept for good.
  CustomAudioStore(Future<String> Function() baseDir) : _baseDir = baseDir;

  final Future<String> Function() _baseDir;

  /// Copies made by [importPicked] that no saved config has used yet. A
  /// [prune] between the copy and the config save must not delete them.
  final Set<String> _pending = {};

  /// Tells apart copies made within the same microsecond.
  int _sequence = 0;

  /// The latest [prune]. Prunes run one at a time, in call order: an older
  /// prune still listing the folder must not see a newer one take a copy out
  /// of [_pending], or it would delete a copy the newer config uses.
  Future<void> _lastPrune = Future.value();

  Future<String> get _dirPath async => '${await _baseDir()}/custom_audio';

  /// Copies the file at [pickedPath] into the store and returns it as a
  /// custom [AudioSource]. Throws if the file can't be copied.
  Future<AudioSource> importPicked(String pickedPath) async {
    final dir = await _dirPath;
    final target = '$dir/${DateTime.now().microsecondsSinceEpoch}-'
        '${_sequence++}-${_safeName(pickedPath)}';
    _pending.add(target);
    try {
      await Directory(dir).create(recursive: true);
      await File(pickedPath).copy(target);
    } catch (_) {
      _pending.remove(target);
      try {
        await File(target).delete();
      } catch (_) {}
      rethrow;
    }
    return AudioSource.custom(target);
  }

  /// Copies every custom file of [config] that lives outside the store (such
  /// as a file_picker cache path saved by version 0.4.1) into it, and returns
  /// [config] with those paths replaced. A file that is already gone is left
  /// as it is.
  Future<ConfigModel> adoptExternalFiles(ConfigModel config) async {
    final dir = await _dirPath;
    final moved = <String, AudioSource>{};

    Future<AudioSource> adopt(AudioSource source) async {
      final path = source.path;
      if (path == null || path.startsWith('$dir/')) return source;
      if (moved.containsKey(path)) return moved[path]!;
      if (!await File(path).exists()) return source;
      try {
        return moved[path] = await importPicked(path);
      } catch (e) {
        debugPrint('CustomAudioStore: could not copy "$path": $e');
        return source;
      }
    }

    final music = config.backgroundMusic;
    return config.copyWith(
      bellStart: await adopt(config.bellStart),
      bellEnd: await adopt(config.bellEnd),
      bellInterval: await adopt(config.bellInterval),
      backgroundMusic: music == null ? null : await adopt(music),
    );
  }

  /// Records that [config] has been saved: the copies it uses stop being
  /// pending, so a later [prune] deletes them once no setting uses them.
  /// Deletes nothing.
  void markSaved(ConfigModel config) => _pending.removeAll(_pathsIn(config));

  /// Deletes every stored file that [config] doesn't use, except copies
  /// still waiting for their config to be saved. [config] must be the config
  /// as saved: the copies it uses stop being pending.
  Future<void> prune(ConfigModel config) {
    final result = _lastPrune.then((_) => _prune(config));
    _lastPrune = result.catchError((_) {});
    return result;
  }

  Future<void> _prune(ConfigModel config) async {
    final inUse = _pathsIn(config);
    markSaved(config);
    final dir = Directory(await _dirPath);
    if (!await dir.exists()) return;
    await for (final entry in dir.list()) {
      if (entry is! File) continue;
      if (inUse.contains(entry.path) || _pending.contains(entry.path)) {
        continue;
      }
      try {
        await entry.delete();
      } catch (e) {
        debugPrint('CustomAudioStore: could not delete "${entry.path}": $e');
      }
    }
  }

  static Set<String> _pathsIn(ConfigModel config) => {
        for (final source in [
          config.bellStart,
          config.bellEnd,
          config.bellInterval,
          config.backgroundMusic,
        ])
          if (source?.path case final path?) path,
      };

  /// The longest name kept from the picked file, so that the copy's name,
  /// with its prefix, stays well under the usual 255-byte limit.
  static const _maxNameLength = 100;

  static String _safeName(String path) {
    final name = path.split(Platform.pathSeparator).last;
    var safe = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (safe.length > _maxNameLength) {
      final dot = safe.lastIndexOf('.');
      final ext = dot > 0 && safe.length - dot <= 10 ? safe.substring(dot) : '';
      safe = safe.substring(0, _maxNameLength - ext.length) + ext;
    }
    return safe.isEmpty ? 'audio' : safe;
  }
}
