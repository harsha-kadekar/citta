import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart' hide AudioSource;
import '../models/audio_source.dart';

/// Abstraction over [AudioSession] to allow fake injection in tests.
abstract class AudioSessionBase {
  Future<void> configure(AudioSessionConfiguration configuration);
  Stream<AudioInterruptionEvent> get interruptionEventStream;
}

class _RealAudioSession implements AudioSessionBase {
  final AudioSession _session;
  _RealAudioSession(this._session);

  @override
  Future<void> configure(AudioSessionConfiguration configuration) =>
      _session.configure(configuration);

  @override
  Stream<AudioInterruptionEvent> get interruptionEventStream =>
      _session.interruptionEventStream;
}

Future<AudioSessionBase> _defaultSessionFactory() async {
  final session = await AudioSession.instance;
  return _RealAudioSession(session);
}

/// Emits when audio is about to move to the speaker, e.g. because headphones
/// were unplugged.
Stream<void> _defaultNoisyEvents() async* {
  yield* (await AudioSession.instance).becomingNoisyEventStream;
}

/// Abstraction over [AudioPlayer] to allow fake injection in tests.
abstract class AudioPlayerBase {
  Future<void> setAsset(String path);
  Future<void> setFilePath(String path);
  Future<void> setLoopMode(LoopMode mode);
  Future<void> setVolume(double volume);
  Future<void> seek(Duration position);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> dispose();
}

/// Production wrapper that delegates to [just_audio]'s [AudioPlayer].
/// Creates a fresh [AudioPlayer] for each source to avoid ExoPlayer stale
/// format state when switching between MP3 files with different encodings.
///
/// just_audio's own interruption handling is always off; [AudioService] does
/// it instead. just_audio resumes a player it paused for an interruption even
/// if the session was paused meanwhile, because pause() on an already paused
/// player doesn't cancel that resume.
@visibleForTesting
class RealAudioPlayer implements AudioPlayerBase {
  RealAudioPlayer({AudioPlayer Function() createPlayer = _createPlayer})
      : _newPlayer = createPlayer,
        _player = createPlayer();

  static AudioPlayer _createPlayer() => AudioPlayer(handleInterruptions: false);

  final AudioPlayer Function() _newPlayer;
  AudioPlayer _player;

  @override
  Future<void> setAsset(String path) =>
      _load((player) => player.setAsset(path));
  @override
  Future<void> setFilePath(String path) =>
      _load((player) => player.setFilePath(path));

  /// Swaps in the new player before any await, so that when two loads overlap
  /// the latest one always ends up as [_player], and the earlier one's player
  /// is disposed.
  Future<void> _load(Future<void> Function(AudioPlayer player) load) async {
    final previous = _player;
    final player = _player = _newPlayer();
    await previous.dispose();
    await load(player);
  }

  @override
  Future<void> setLoopMode(LoopMode mode) => _player.setLoopMode(mode);
  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> play() => _player.play();
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> stop() => _player.stop();
  @override
  Future<void> dispose() => _player.dispose();
}

class AudioService {
  final AudioPlayerBase _bellPlayer;
  final AudioPlayerBase _musicPlayer;
  final Future<AudioSessionBase> Function() _sessionFactory;
  final Stream<void> Function() _noisyEvents;

  /// A session has background music, whether it's loading, playing or paused.
  bool _hasMusic = false;

  /// The music file has loaded, so the player can be told to play.
  bool _musicLoaded = false;

  /// Music should sound as soon as it can: the session is running, and no
  /// permanent interruption has silenced the music since it last (re)started.
  bool _musicWanted = false;

  /// See [isMusicPlaying].
  bool _isMusicPlaying = false;

  /// A transient interruption is in progress.
  bool _focusLost = false;

  /// Bumped by each start and stop, so a load that outlives its session can
  /// tell that it's stale.
  int _musicGeneration = 0;

  /// Identifies the latest play request, so a late error from an earlier one
  /// is ignored.
  int _musicPlayRequest = 0;

  StreamSubscription<AudioInterruptionEvent>? _interruptionSubscription;
  StreamSubscription<void>? _noisySubscription;

  /// Serializes the playBell()/warmUp() steps that load and start a sound, so
  /// they never interleave on the shared _bellPlayer — RealAudioPlayer.setAsset/
  /// setFilePath dispose and recreate the underlying player, so a concurrent
  /// call landing mid-sequence would operate on a player instance the other
  /// call has already replaced.
  /// A queued step must never wait for play(): just_audio's completes only when
  /// the sound ends, and never if the audio session can't be activated, which
  /// would silence every later bell (issue #186).
  /// Deliberately NOT used for stop() calls (handleInterruption/stopAll),
  /// which must take effect immediately rather than wait behind this queue.
  Future<void> _bellQueue = Future<void>.value();

  /// Identifies the latest bell request. Bumped by each new bell, which
  /// replaces any earlier one, and by the immediate stop paths (stopAll,
  /// non-transient interruption). Work from before the bump, whether queued,
  /// in-flight or a retry, must not play.
  int _bellGeneration = 0;

  /// A real bell has been requested, so there's nothing left to warm up.
  bool _bellRequested = false;

  Future<T> _queueBellOp<T>(Future<T> Function() operation) {
    final result = _bellQueue.then((_) => operation());
    _bellQueue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Bells are short one-shot sounds that play through without reacting to
  /// transient interruptions. Background music is paused and resumed around
  /// them by [handleInterruption].
  AudioService()
      : _bellPlayer = RealAudioPlayer(),
        _musicPlayer = RealAudioPlayer(),
        _sessionFactory = _defaultSessionFactory,
        _noisyEvents = _defaultNoisyEvents;

  @visibleForTesting
  AudioService.withPlayers({
    required AudioPlayerBase bellPlayer,
    required AudioPlayerBase musicPlayer,
    Future<AudioSessionBase> Function()? sessionFactory,
    Stream<void> Function()? noisyEvents,
  })  : _bellPlayer = bellPlayer,
        _musicPlayer = musicPlayer,
        _sessionFactory = sessionFactory ?? _defaultSessionFactory,
        _noisyEvents = noisyEvents ?? Stream<void>.empty;

  static const Map<String, String> bundledSounds = {
    'bell_meditation': 'assets/sounds/bell-meditation.mp3',
    'bright_tibetan_bell': 'assets/sounds/bright-tibetan-bell.mp3',
    'flat_tibetan_singing_bowl': 'assets/sounds/flat-tibetan-singing-bowl.mp3',
    'indian_temple_bell': 'assets/sounds/indian-temple-bell.mp3',
    'singing_bell': 'assets/sounds/singing-bell.mp3',
    'temple_bells': 'assets/sounds/temple-bells.mp3',
    'wind_chime': 'assets/sounds/wind-chime.mp3',
    'shiva_bells': 'assets/sounds/shiva-bells.mp3',
    'hindu_temple_bells': 'assets/sounds/hindu-temple-bells.mp3',
    'ghanta': 'assets/sounds/ghanta.mp3',
    'brass_bell': 'assets/sounds/brass-bell.mp3',
  };

  /// Configures the audio session and subscribes to interruption and
  /// headphone-unplug events.
  /// Must be called once at app startup, before any session begins. Safe to
  /// call again — the previous subscriptions are cancelled first.
  Future<void> init() async {
    try {
      final session = await _sessionFactory();
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: true,
      ));
      await _interruptionSubscription?.cancel();
      _interruptionSubscription =
          session.interruptionEventStream.listen((event) async {
        // AudioInterruptionType.unknown is a non-transient interruption
        // (e.g. phone call). duck/pause are transient and can be resumed.
        final transient = event.type != AudioInterruptionType.unknown;
        await handleInterruption(began: event.begin, transient: transient);
      });
      await _noisySubscription?.cancel();
      // Like other players, stay silent until the user resumes the session.
      _noisySubscription =
          _noisyEvents().listen((_) => pauseBackgroundMusic());
    } catch (e) {
      debugPrint('AudioService: init failed (non-fatal): $e');
    }
  }

  /// Reacts to audio focus changes.
  ///
  /// - [began] true = focus lost; false = focus returned.
  /// - [transient] true = temporary (e.g. notification); false = long-term
  ///   (e.g. phone call). Only meaningful when [began] is true.
  ///
  /// Music resumes after a transient interruption only if the session is still
  /// running. After a permanent one it stays silent until
  /// [resumeBackgroundMusic] or a new [startBackgroundMusic].
  ///
  /// Player call failures are caught and logged so that flag state always
  /// reflects the last known safe state rather than crashing.
  Future<void> handleInterruption(
      {required bool began, required bool transient}) async {
    if (!began) {
      if (!_focusLost) return;
      _focusLost = false;
      if (_isMusicPlaying) _playMusic();
      return;
    }

    if (transient) {
      _focusLost = true;
      if (!_isMusicPlaying) return;
      try {
        await _musicPlayer.pause();
      } catch (e) {
        debugPrint('AudioService: pause on interruption failed: $e');
        // Still playing, so there is nothing to resume later.
        _focusLost = false;
      }
      return;
    }

    // Non-transient (e.g. phone call): stop all audio immediately.
    _bellGeneration++;
    final wasMusicPlaying = _isMusicPlaying;
    _focusLost = false;
    _musicWanted = false;
    _isMusicPlaying = false;
    await Future.wait([
      _stopPlayer(_bellPlayer, 'bell'),
      if (wasMusicPlaying) _stopPlayer(_musicPlayer, 'music'),
    ]);
  }

  Future<void> _stopPlayer(AudioPlayerBase player, String name) async {
    try {
      await player.stop();
    } catch (e) {
      debugPrint('AudioService: $name stop failed: $e');
    }
  }

  /// Resolves an [AudioSource] to a concrete playable source — the single
  /// place that maps a bundled name to its asset path, shared by bell and
  /// background-music playback. Returns null for [AudioSource.none] or an
  /// unknown bundled name.
  ({bool isAsset, String path})? _resolveSource(AudioSource source) {
    if (source.isBundled) {
      final assetPath = bundledSounds[source.bundledName];
      return assetPath == null ? null : (isAsset: true, path: assetPath);
    }
    if (source.isCustom) {
      return (isAsset: false, path: source.path!);
    }
    return null;
  }

  /// Loads [source] into the bell player.
  Future<void> _loadBell(({bool isAsset, String path}) source) =>
      source.isAsset
          ? _bellPlayer.setAsset(source.path)
          : _bellPlayer.setFilePath(source.path);

  /// [source], or [fallback] if [source] is a custom file that no longer
  /// exists (issue #220), so that a bell still sounds.
  static AudioSource _withFallback(AudioSource source, AudioSource? fallback) {
    if (fallback == null || !source.isCustom) return source;
    return File(source.path!).existsSync() ? source : fallback;
  }

  /// Play a bell sound identified by an [AudioSource] (e.g. a bundled sound
  /// or a custom device-local file). It replaces a bell that is still ringing.
  /// If [bellId] is a custom file that is gone, [fallback] plays instead.
  ///
  /// Completes once playback was requested, not when the bell ends.
  /// Retries once on failure — ExoPlayer bypass mode can fail on first attempt on some Android versions.
  Future<void> playBell(AudioSource bellId, {AudioSource? fallback}) async {
    final source = _resolveSource(_withFallback(bellId, fallback));
    if (source == null) return;
    _bellRequested = true;
    await _attemptPlayBell(source, ++_bellGeneration);
  }

  /// [generation] identifies the original request and is carried through the
  /// retry, so that a bell which was stopped or replaced meanwhile can't come
  /// back to life.
  Future<void> _attemptPlayBell(
      ({bool isAsset, String path}) source, int generation,
      {bool isRetry = false}) async {
    Future<void> handleFailure(Object e) async {
      debugPrint('AudioService: playBell failed for "${source.path}": $e');
      if (isRetry || generation != _bellGeneration) return;
      debugPrint('AudioService: retrying playBell for "${source.path}"');
      await _attemptPlayBell(source, generation, isRetry: true);
    }

    try {
      await _queueBellOp(() async {
        if (generation != _bellGeneration) return;
        await _loadBell(source);
        await _bellPlayer.seek(const Duration(milliseconds: 1));
        if (generation != _bellGeneration) return;
        unawaited(_bellPlayer.play().catchError(handleFailure));
      });
    } catch (e) {
      await handleFailure(e);
    }
  }

  /// Preview a bell sound (same as play, used for settings).
  Future<void> previewSound(AudioSource bellId, {AudioSource? fallback}) async {
    await playBell(bellId, fallback: fallback);
  }

  /// Pre-warms the Android audio subsystem by silently loading and playing
  /// the configured bell sound. Errors are swallowed — this is a best-effort
  /// warm-up only. A real bell takes over from it at any point.
  ///
  /// Completes once silent playback was requested, not when it ends.
  Future<void> warmUp(AudioSource bellId, {AudioSource? fallback}) async {
    final source = _resolveSource(_withFallback(bellId, fallback));
    if (source == null || _bellRequested) return;
    final generation = _bellGeneration;
    await _queueBellOp(() async {
      if (generation != _bellGeneration) return;
      try {
        await _loadBell(source);
        await _bellPlayer.setVolume(0);
        await _bellPlayer.seek(const Duration(milliseconds: 1));
        if (generation == _bellGeneration) {
          unawaited(_endWarmUpAfter(_bellPlayer.play()));
          return;
        }
      } catch (e) {
        debugPrint('AudioService: warmUp failed (non-fatal): $e');
      }
      await _restoreBellVolume();
    });
  }

  /// Cleans up once the silent [playback] ends or fails. If a real bell has
  /// been requested by then, there is nothing to do: loading it replaces the
  /// muted player.
  Future<void> _endWarmUpAfter(Future<void> playback) async {
    try {
      await playback;
    } catch (e) {
      debugPrint('AudioService: warmUp playback failed (non-fatal): $e');
    }
    await _queueBellOp(() async {
      if (_bellRequested) return;
      await _stopPlayer(_bellPlayer, 'bell');
      await _restoreBellVolume();
    });
  }

  Future<void> _restoreBellVolume() async {
    try {
      await _bellPlayer.setVolume(1);
    } catch (e) {
      debugPrint('AudioService: warmUp volume restore failed: $e');
    }
  }

  /// Start background music playback (looping) from an [AudioSource] —
  /// always a custom device-local file, since background music has no
  /// bundled options.
  ///
  /// Completes once the file has loaded and playback was requested, not when
  /// playback ends. If the music is stopped or paused while the file is still
  /// loading, it doesn't start playing.
  Future<void> startBackgroundMusic(AudioSource source) async {
    if (source.isNone) return;
    final generation = ++_musicGeneration;
    _hasMusic = true;
    _musicLoaded = false;
    _musicWanted = true;
    _isMusicPlaying = false;
    _focusLost = false;
    try {
      final resolved = _resolveSource(source)!;
      await _musicPlayer.setFilePath(resolved.path);
      if (generation == _musicGeneration) {
        await _musicPlayer.setLoopMode(LoopMode.all);
      }
      if (generation == _musicGeneration) {
        await _musicPlayer.setVolume(0.3);
      }
    } catch (e) {
      debugPrint('AudioService: startBackgroundMusic failed for "$source": $e');
      if (generation == _musicGeneration) _hasMusic = false;
      return;
    }
    if (generation != _musicGeneration) {
      // Stopped while loading: release the file, unless a newer session is
      // already using the player.
      if (!_hasMusic) await _stopPlayer(_musicPlayer, 'music');
      return;
    }
    _musicLoaded = true;
    _playMusicIfWanted();
  }

  /// Plays the loaded music if the session wants it, or leaves that to the end
  /// of the interruption if one is in progress.
  void _playMusicIfWanted() {
    if (!_musicLoaded || !_musicWanted) return;
    _isMusicPlaying = true;
    if (!_focusLost) _playMusic();
  }

  /// Requests playback without waiting for it: just_audio's play() completes
  /// only when playback ends or is paused, which looping music may never do,
  /// and never completes if the audio session can't be activated.
  void _playMusic() {
    final request = ++_musicPlayRequest;
    unawaited(_musicPlayer.play().catchError((Object e) {
      debugPrint('AudioService: background music playback failed: $e');
      if (request == _musicPlayRequest) _isMusicPlaying = false;
    }));
  }

  /// Pause background music because the session was paused. It stays silent
  /// until [resumeBackgroundMusic], even if an audio interruption ends.
  Future<void> pauseBackgroundMusic() async {
    if (!_hasMusic) return;
    _musicWanted = false;
    _isMusicPlaying = false;
    if (!_musicLoaded) return;
    try {
      await _musicPlayer.pause();
    } catch (e) {
      debugPrint('AudioService: pauseBackgroundMusic failed: $e');
    }
  }

  /// Resume the music of a session paused with [pauseBackgroundMusic]. During
  /// an audio interruption, it resumes once the interruption ends.
  void resumeBackgroundMusic() {
    if (!_hasMusic) return;
    _musicWanted = true;
    _playMusicIfWanted();
  }

  /// Stop background music, including music that is still loading.
  Future<void> stopBackgroundMusic() async {
    if (!_hasMusic) return;
    _musicGeneration++;
    _hasMusic = false;
    _musicLoaded = false;
    _musicWanted = false;
    _isMusicPlaying = false;
    await _stopPlayer(_musicPlayer, 'music');
  }

  /// True while a running session's music is playing, or is only held back by
  /// an interruption (see [isMusicInterrupted]).
  bool get isMusicPlaying => _isMusicPlaying;

  /// True when music is paused due to an external interruption and will
  /// resume once audio focus is returned.
  bool get isMusicInterrupted => _isMusicPlaying && _focusLost;

  /// Stop all audio.
  Future<void> stopAll() async {
    _bellGeneration++;
    await _bellPlayer.stop();
    await stopBackgroundMusic();
  }

  Future<void> dispose() async {
    await _interruptionSubscription?.cancel();
    await _noisySubscription?.cancel();
    await _bellPlayer.dispose();
    await _musicPlayer.dispose();
  }
}
