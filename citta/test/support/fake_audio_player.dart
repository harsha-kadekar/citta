import 'dart:async';

import 'package:citta/services/audio_service.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;

/// Records every call, and can simulate failures and slow calls.
///
/// With [playStaysPending], [play] behaves as just_audio's does on Android: its
/// future completes only once playback is paused, stopped, replaced by a new
/// source, disposed, or ends ([finishPlayback]). Without it, [play] completes
/// at once, as if the sound ended immediately.
class FakeAudioPlayer implements AudioPlayerBase {
  FakeAudioPlayer({this.playStaysPending = false});

  final bool playStaysPending;
  final List<String> calls = [];

  Completer<void>? _playback;

  /// Whether sound would be heard now. Only tracked with [playStaysPending].
  bool get isPlaying => _playback != null;

  /// Ends the current playback, as when a non-looping sound runs out.
  void finishPlayback() {
    _playback?.complete();
    _playback = null;
  }

  /// Fails the current playback, so the pending [play] future errors.
  void failPlayback() {
    _playback?.completeError(Exception('simulated playback failure'));
    _playback = null;
  }

  bool shouldThrow = false;
  bool throwOnPause = false;
  bool throwOnPlay = false;
  bool throwOnStop = false;
  bool throwOnSeek = false;
  bool throwOnMuteVolume = false;
  bool throwOnRestoreVolume = false;
  bool throwOnPlayOnce = false;

  /// Simulates a refused audio session: as in just_audio, [play] makes no
  /// sound and its future never completes, not even after [stop].
  bool refusePlay = false;

  String? lastAsset;
  String? lastFilePath;
  LoopMode? lastLoopMode;
  double? lastVolume;

  // Lets a test pause execution right before a named method's body runs, to
  // deterministically construct interleavings (e.g. proving two calls are
  // serialized rather than racing on shared player state).
  String? _gateMethod;
  Completer<void>? _gate;

  void gateOn(String method) {
    _gateMethod = method;
    _gate = Completer<void>();
  }

  void releaseGate() {
    _gate?.complete();
    _gateMethod = null;
    _gate = null;
  }

  Future<void> _maybeAwaitGate(String method) async {
    if (_gateMethod == method) {
      await _gate!.future;
    }
  }

  void _maybeThrow(String method) {
    if (shouldThrow) throw Exception('simulated audio failure');
    if (method == 'pause' && throwOnPause) throw Exception('simulated pause failure');
    if (method == 'play' && throwOnPlay) throw Exception('simulated play failure');
    if (method == 'stop' && throwOnStop) throw Exception('simulated stop failure');
    if (method == 'seek' && throwOnSeek) throw Exception('simulated seek failure');
  }

  @override
  Future<void> setAsset(String path) async {
    await _maybeAwaitGate('setAsset');
    _maybeThrow('setAsset');
    finishPlayback();
    lastAsset = path;
    // Mirrors _RealAudioPlayer, which disposes and recreates the underlying
    // just_audio player (default volume 1.0) on every setAsset/setFilePath
    // call — any prior mute doesn't survive a fresh load in production.
    lastVolume = 1.0;
    calls.add('setAsset:$path');
  }

  @override
  Future<void> setFilePath(String path) async {
    await _maybeAwaitGate('setFilePath');
    _maybeThrow('setFilePath');
    finishPlayback();
    lastFilePath = path;
    lastVolume = 1.0;
    calls.add('setFilePath:$path');
  }

  @override
  Future<void> setLoopMode(LoopMode mode) async {
    _maybeThrow('setLoopMode');
    lastLoopMode = mode;
    calls.add('setLoopMode:$mode');
  }

  @override
  Future<void> setVolume(double volume) async {
    await _maybeAwaitGate('setVolume');
    _maybeThrow('setVolume');
    if (volume == 0 && throwOnMuteVolume) {
      throw Exception('simulated setVolume(0) failure');
    }
    if (volume == 1 && throwOnRestoreVolume) {
      throw Exception('simulated setVolume(1) failure');
    }
    lastVolume = volume;
    calls.add('setVolume:$volume');
  }

  @override
  Future<void> seek(Duration position) async {
    await _maybeAwaitGate('seek');
    _maybeThrow('seek');
    calls.add('seek:${position.inMilliseconds}ms');
  }

  @override
  Future<void> play() async {
    // Like just_audio, start at once (synchronously) unless a test gates it.
    if (_gateMethod == 'play') await _maybeAwaitGate('play');
    if (throwOnPlayOnce) {
      throwOnPlayOnce = false;
      throw Exception('simulated one-shot play failure');
    }
    _maybeThrow('play');
    calls.add('play');
    if (refusePlay) return Completer<void>().future;
    if (!playStaysPending || isPlaying) return;
    final playback = _playback = Completer<void>();
    await playback.future;
  }

  @override
  Future<void> pause() async {
    _maybeThrow('pause');
    calls.add('pause');
    finishPlayback();
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _maybeThrow('stop');
    finishPlayback();
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    finishPlayback();
  }
}
