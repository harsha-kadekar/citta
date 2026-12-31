import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' hide AudioSource;
import 'package:citta/services/audio_service.dart';
import 'package:citta/models/audio_source.dart';

import '../support/fake_audio_player.dart';

// ---------------------------------------------------------------------------
// Fake AudioSession
// ---------------------------------------------------------------------------

class FakeAudioSession implements AudioSessionBase {
  AudioSessionConfiguration? lastConfiguration;
  final _controller = StreamController<AudioInterruptionEvent>.broadcast();

  @override
  Future<void> configure(AudioSessionConfiguration configuration) async {
    lastConfiguration = configuration;
  }

  @override
  Stream<AudioInterruptionEvent> get interruptionEventStream =>
      _controller.stream;

  void emitInterruption(AudioInterruptionEvent event) {
    _controller.add(event);
  }

  Future<void> close() => _controller.close();
}

// ---------------------------------------------------------------------------
// Fake just_audio player
// ---------------------------------------------------------------------------

/// Like just_audio's player, only the first dispose() takes time; a repeated
/// one returns at once.
class FakeJustAudioPlayer extends Fake implements AudioPlayer {
  final disposeGate = Completer<void>();
  bool disposed = false;
  bool played = false;
  String? path;

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    await disposeGate.future;
  }

  @override
  Future<Duration?> setFilePath(String filePath,
      {Duration? initialPosition, bool preload = true, dynamic tag}) async {
    if (!disposed) path = filePath;
    return null;
  }

  @override
  Future<void> play() async => played = true;
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  late FakeAudioPlayer bellPlayer;
  late FakeAudioPlayer musicPlayer;
  late AudioService service;

  setUp(() {
    bellPlayer = FakeAudioPlayer();
    musicPlayer = FakeAudioPlayer(playStaysPending: true);
    service = AudioService.withPlayers(
      bellPlayer: bellPlayer,
      musicPlayer: musicPlayer,
    );
  });

  // -------------------------------------------------------------------------
  // playBell()
  // -------------------------------------------------------------------------

  group('playBell()', () {
    test('1. plays a valid bundled sound', () async {
      await service.playBell(const AudioSource.bundled('temple_bells'));

      expect(
        bellPlayer.lastAsset,
        'assets/sounds/temple-bells.mp3',
      );
      expect(bellPlayer.calls, containsAllInOrder(['setAsset:assets/sounds/temple-bells.mp3', 'seek:1ms', 'play']));
    });

    test('2. does nothing for an unknown bundled name', () async {
      await service.playBell(const AudioSource.bundled('nonexistent'));

      expect(bellPlayer.calls, isEmpty);
    });

    test('3. plays a custom file path with prefix stripped', () async {
      await service.playBell(const AudioSource.custom('/path/to/bell.mp3'));

      expect(bellPlayer.lastFilePath, '/path/to/bell.mp3');
      expect(bellPlayer.calls, containsAllInOrder(['setFilePath:/path/to/bell.mp3', 'seek:1ms', 'play']));
    });

    test('4. does nothing for AudioSource.none', () async {
      await service.playBell(AudioSource.none);

      expect(bellPlayer.calls, isEmpty);
    });

    test('5. silently handles playback failure', () async {
      bellPlayer.shouldThrow = true;

      await expectLater(
        service.playBell(const AudioSource.bundled('temple_bells')),
        completes,
      );
    });
  });

  // -------------------------------------------------------------------------
  // Missing custom file falls back to a built-in bell (issue #220)
  // -------------------------------------------------------------------------

  group('missing custom file (issue #220)', () {
    late Directory tmpDir;

    setUp(() => tmpDir = Directory.systemTemp.createTempSync('citta_audio_'));
    tearDown(() => tmpDir.deleteSync(recursive: true));

    test('playBell plays the fallback when the custom file is gone',
        () async {
      await service.playBell(
        AudioSource.custom('${tmpDir.path}/gone.mp3'),
        fallback: const AudioSource.bundled('singing_bell'),
      );

      expect(bellPlayer.lastAsset, 'assets/sounds/singing-bell.mp3');
      expect(bellPlayer.lastFilePath, isNull);
      expect(bellPlayer.calls, contains('play'));
    });

    test('playBell plays an existing custom file, not the fallback',
        () async {
      final file = File('${tmpDir.path}/bell.mp3')..writeAsBytesSync([1]);

      await service.playBell(
        AudioSource.custom(file.path),
        fallback: const AudioSource.bundled('singing_bell'),
      );

      expect(bellPlayer.lastFilePath, file.path);
      expect(bellPlayer.lastAsset, isNull);
    });

    test('previewSound plays the fallback when the custom file is gone',
        () async {
      await service.previewSound(
        AudioSource.custom('${tmpDir.path}/gone.mp3'),
        fallback: const AudioSource.bundled('ghanta'),
      );

      expect(bellPlayer.lastAsset, 'assets/sounds/ghanta.mp3');
    });

    test('warmUp loads the fallback when the custom file is gone', () async {
      await service.warmUp(
        AudioSource.custom('${tmpDir.path}/gone.mp3'),
        fallback: const AudioSource.bundled('bell_meditation'),
      );
      await pumpEventQueue();

      expect(bellPlayer.calls,
          contains('setAsset:assets/sounds/bell-meditation.mp3'));
    });
  });

  // -------------------------------------------------------------------------
  // previewSound()
  // -------------------------------------------------------------------------

  group('previewSound()', () {
    test('6. delegates to playBell() — plays the correct asset', () async {
      await service.previewSound(const AudioSource.bundled('singing_bell'));

      expect(bellPlayer.lastAsset, 'assets/sounds/singing-bell.mp3');
      expect(bellPlayer.calls, containsAllInOrder(['setAsset:assets/sounds/singing-bell.mp3', 'seek:1ms', 'play']));
    });
  });

  // -------------------------------------------------------------------------
  // startBackgroundMusic()
  // -------------------------------------------------------------------------

  group('startBackgroundMusic()', () {
    test('7. resolves a custom source and sets loop, volume, plays', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music/track.mp3'));

      expect(musicPlayer.lastFilePath, '/music/track.mp3');
      expect(musicPlayer.lastLoopMode, LoopMode.all);
      expect(musicPlayer.lastVolume, 0.3);
      expect(musicPlayer.calls, containsAllInOrder([
        'setFilePath:/music/track.mp3',
        'setLoopMode:${LoopMode.all}',
        'setVolume:0.3',
        'play',
      ]));
    });

    test('8. plays a custom source constructed from a raw path', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/raw/music.mp3'));

      expect(musicPlayer.lastFilePath, '/raw/music.mp3');
      expect(musicPlayer.calls, containsAllInOrder([
        'setFilePath:/raw/music.mp3',
        'setLoopMode:${LoopMode.all}',
        'setVolume:0.3',
        'play',
      ]));
    });

    test(
        'treats AudioSource.none as a valid "no music" state, not a failure',
        () async {
      // AudioSource.none is a legitimate value (e.g. background music
      // unset) — it must be a silent no-op, not an internally-thrown-and-
      // caught null-check error that happens to produce the same externally
      // observable result but logs a spurious failure.
      final logs = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) => logs.add(message ?? '');
      try {
        await service.startBackgroundMusic(AudioSource.none);
      } finally {
        debugPrint = originalDebugPrint;
      }

      expect(musicPlayer.calls, isEmpty);
      expect(service.isMusicPlaying, isFalse);
      expect(logs, isEmpty,
          reason: 'AudioSource.none must not be logged as a failure');
    });

    test('9. sets isMusicPlaying to true on success', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));

      expect(service.isMusicPlaying, isTrue);
    });

    test('10. sets isMusicPlaying to false when playback throws', () async {
      musicPlayer.shouldThrow = true;

      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));

      expect(service.isMusicPlaying, isFalse);
    });

    test('10b. clears both flags when restart fails while interrupted', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);
      // _isMusicPlaying=true, _musicInterrupted=true at this point
      musicPlayer.shouldThrow = true;

      await service.startBackgroundMusic(const AudioSource.custom('/new/music.mp3'));

      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // stopBackgroundMusic()
  // -------------------------------------------------------------------------

  group('stopBackgroundMusic()', () {
    test('11. stops the music player and sets isMusicPlaying to false',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.calls.clear();

      await service.stopBackgroundMusic();

      expect(musicPlayer.calls, contains('stop'));
      expect(service.isMusicPlaying, isFalse);
    });

    test('12. does nothing when music is not playing', () async {
      await service.stopBackgroundMusic();

      expect(musicPlayer.calls, isNot(contains('stop')));
    });
  });

  // -------------------------------------------------------------------------
  // stopAll()
  // -------------------------------------------------------------------------

  group('stopAll()', () {
    test('13. stops both bell player and background music', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      bellPlayer.calls.clear();
      musicPlayer.calls.clear();

      await service.stopAll();

      expect(bellPlayer.calls, contains('stop'));
      expect(musicPlayer.calls, contains('stop'));
      expect(service.isMusicPlaying, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // isMusicPlaying getter
  // -------------------------------------------------------------------------

  group('isMusicPlaying getter', () {
    test('14. returns false initially', () {
      expect(service.isMusicPlaying, isFalse);
    });

    test('15. returns true after successful startBackgroundMusic()', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));

      expect(service.isMusicPlaying, isTrue);
    });

    test('16. returns false after stopBackgroundMusic()', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.stopBackgroundMusic();

      expect(service.isMusicPlaying, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // warmUp()
  // -------------------------------------------------------------------------

  group('warmUp()', () {
    test('17. runs full warm-up sequence for a valid bundled ID', () async {
      await service.warmUp(const AudioSource.bundled('temple_bells'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.calls, containsAllInOrder([
        'setAsset:assets/sounds/temple-bells.mp3',
        'setVolume:0.0',
        'seek:1ms',
        'play',
        'stop',
        'setVolume:1.0',
      ]));
    });

    test('18. does nothing for an unknown bundled name', () async {
      await service.warmUp(const AudioSource.bundled('nonexistent'));

      expect(bellPlayer.calls, isEmpty);
    });

    test('19. runs warm-up sequence for a custom file path', () async {
      await service.warmUp(const AudioSource.custom('/path/to/bell.mp3'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.calls, containsAllInOrder([
        'setFilePath:/path/to/bell.mp3',
        'setVolume:0.0',
        'seek:1ms',
        'play',
        'stop',
        'setVolume:1.0',
      ]));
    });

    test('20. does nothing for AudioSource.none', () async {
      await service.warmUp(AudioSource.none);

      expect(bellPlayer.calls, isEmpty);
    });

    test('21. swallows errors without throwing', () async {
      bellPlayer.shouldThrow = true;

      await expectLater(
        service.warmUp(const AudioSource.bundled('temple_bells')),
        completes,
      );
    });

    test('41. restores volume to 1.0 when seek() throws after setVolume(0)',
        () async {
      bellPlayer.throwOnSeek = true;

      await service.warmUp(const AudioSource.bundled('temple_bells'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.lastVolume, 1.0);
    });

    test('42. restores volume to 1.0 when play() throws after setVolume(0)',
        () async {
      bellPlayer.throwOnPlay = true;

      await service.warmUp(const AudioSource.bundled('temple_bells'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.lastVolume, 1.0);
    });

    test('43. restores volume to 1.0 when stop() throws after setVolume(0)',
        () async {
      bellPlayer.throwOnStop = true;

      await service.warmUp(const AudioSource.bundled('temple_bells'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.lastVolume, 1.0);
    });

    test('44. restores volume to 1.0 when setVolume(0) itself throws',
        () async {
      bellPlayer.throwOnMuteVolume = true;

      await service.warmUp(const AudioSource.bundled('temple_bells'));
      await pumpEventQueue(); // the end of playback is handled asynchronously

      expect(bellPlayer.lastVolume, 1.0);
    });

    test(
        '45. does not throw when both the sequence and the volume-restore itself fail',
        () async {
      bellPlayer.throwOnStop = true;
      bellPlayer.throwOnRestoreVolume = true;

      await expectLater(
        service.warmUp(const AudioSource.bundled('temple_bells')),
        completes,
      );
    });

    test(
        '46. playBell() is unaffected by a prior muted player, since loading a '
        'new source resets volume like the real player', () async {
      // Simulate a player left muted by some prior operation, independent of
      // whether warmUp()'s own restore logic ran.
      await bellPlayer.setVolume(0);
      bellPlayer.calls.clear();

      await service.playBell(const AudioSource.bundled('singing_bell'));

      expect(bellPlayer.lastVolume, 1.0);
    });
  });

  // -------------------------------------------------------------------------
  // concurrency — warmUp() and playBell() share one _bellPlayer
  // -------------------------------------------------------------------------

  group('concurrency', () {
    test(
        '47. serializes warmUp() and playBell() so they never interleave on '
        'the shared player', () async {
      bellPlayer.gateOn('setVolume'); // blocks warmUp() right after setAsset

      final warmUpFuture = service.warmUp(const AudioSource.bundled('temple_bells'));
      await Future<void>.delayed(Duration.zero);

      final playBellFuture = service.playBell(const AudioSource.bundled('singing_bell'));
      await Future<void>.delayed(Duration.zero);

      // playBell() must be queued behind the still-blocked warmUp(), not
      // running concurrently against the same player.
      expect(
        bellPlayer.calls,
        isNot(contains('setAsset:assets/sounds/singing-bell.mp3')),
      );

      bellPlayer.releaseGate();
      await warmUpFuture;
      await playBellFuture;

      final warmUpRestoreIndex = bellPlayer.calls.indexOf('setVolume:1.0');
      final playBellAssetIndex =
          bellPlayer.calls.indexOf('setAsset:assets/sounds/singing-bell.mp3');
      expect(warmUpRestoreIndex, greaterThanOrEqualTo(0));
      expect(playBellAssetIndex, greaterThan(warmUpRestoreIndex));
    });

    test(
        '48. a bell queued behind an in-flight warmUp() does not play after '
        'stopAll() invalidates it', () async {
      bellPlayer.gateOn('setVolume'); // blocks warmUp() right after setAsset

      final warmUpFuture = service.warmUp(const AudioSource.bundled('temple_bells'));
      await Future<void>.delayed(Duration.zero);

      final playBellFuture = service.playBell(const AudioSource.bundled('singing_bell'));
      await Future<void>.delayed(Duration.zero);

      await service.stopAll();

      bellPlayer.releaseGate();
      await warmUpFuture;
      await playBellFuture;

      expect(
        bellPlayer.calls,
        isNot(contains('setAsset:assets/sounds/singing-bell.mp3')),
      );
      expect(bellPlayer.calls, isNot(contains('play')));
    });

    test(
        'aborts an in-flight warmUp() before play() when stopAll() '
        'invalidates it mid-sequence, but still restores volume', () async {
      bellPlayer.gateOn('seek'); // blocks after setAsset + setVolume(0)

      final warmUpFuture = service.warmUp(const AudioSource.bundled('temple_bells'));
      await Future<void>.delayed(Duration.zero);

      await service.stopAll();

      bellPlayer.releaseGate();
      await warmUpFuture;

      expect(bellPlayer.calls, isNot(contains('play')));
      expect(bellPlayer.lastVolume, 1.0);
    });

    test(
        'a bell queued behind an in-flight warmUp() does not play after a '
        'non-transient interruption invalidates it', () async {
      bellPlayer.gateOn('setVolume'); // blocks warmUp() right after setAsset

      final warmUpFuture = service.warmUp(const AudioSource.bundled('temple_bells'));
      await Future<void>.delayed(Duration.zero);

      final playBellFuture = service.playBell(const AudioSource.bundled('singing_bell'));
      await Future<void>.delayed(Duration.zero);

      await service.handleInterruption(began: true, transient: false);

      bellPlayer.releaseGate();
      await warmUpFuture;
      await playBellFuture;

      expect(
        bellPlayer.calls,
        isNot(contains('setAsset:assets/sounds/singing-bell.mp3')),
      );
    });

    test(
        'a bell requested after stopAll() plays normally (generation only '
        'invalidates work queued before the stop)', () async {
      await service.stopAll();
      bellPlayer.calls.clear();

      await service.playBell(const AudioSource.bundled('singing_bell'));

      expect(
        bellPlayer.calls,
        containsAllInOrder([
          'setAsset:assets/sounds/singing-bell.mp3',
          'seek:1ms',
          'play',
        ]),
      );
    });

    test(
        'a retry after a stop-induced failure does not resurrect a pre-stop '
        'bell request', () async {
      bellPlayer.gateOn('play');
      bellPlayer.throwOnPlayOnce = true;

      final playBellFuture = service.playBell(const AudioSource.bundled('temple_bells'));
      await Future<void>.delayed(Duration.zero); // let it reach the play() gate

      // Invalidate the in-flight request's generation while it's stuck.
      await service.stopAll();

      bellPlayer.releaseGate();
      await playBellFuture;
      await pumpEventQueue(); // play() errors are handled asynchronously

      expect(bellPlayer.calls, isNot(contains('play')));
    });
  });

  // -------------------------------------------------------------------------
  // A pending play() must not hold up bells (issue #186)
  // -------------------------------------------------------------------------

  group('bells while an earlier play() is pending', () {
    const first = AudioSource.bundled('temple_bells');
    const second = AudioSource.bundled('singing_bell');
    const firstAsset = 'setAsset:assets/sounds/temple-bells.mp3';
    const secondAsset = 'setAsset:assets/sounds/singing-bell.mp3';

    late FakeAudioPlayer bell;

    setUp(() {
      bell = FakeAudioPlayer(playStaysPending: true);
      service = AudioService.withPlayers(
        bellPlayer: bell,
        musicPlayer: musicPlayer,
      );
    });

    void expectRinging(String asset) {
      expect(bell.calls.lastWhere((c) => c.startsWith('setAsset')), asset);
      expect(bell.isPlaying, isTrue);
      expect(bell.lastVolume, 1.0);
    }

    test('57. a bell requested during the silent warm-up plays at once',
        () async {
      unawaited(service.warmUp(first));
      await pumpEventQueue();
      expect(bell.isPlaying, isTrue);
      expect(bell.lastVolume, 0.0);

      unawaited(service.playBell(second));
      await pumpEventQueue();

      expectRinging(secondAsset);
      expect(bell.calls, isNot(contains('stop')),
          reason: 'the end of the warm-up must not stop the real bell');
    });

    test('58. a bell requested while the warm-up is loading plays at once',
        () async {
      bell.gateOn('setVolume');
      unawaited(service.warmUp(first));
      await pumpEventQueue();

      unawaited(service.playBell(second));
      await pumpEventQueue();
      bell.releaseGate();
      await pumpEventQueue();

      expectRinging(secondAsset);
    });

    test('59. bells play after a warm-up that was refused audio focus',
        () async {
      bell.refusePlay = true;
      unawaited(service.warmUp(first));
      await pumpEventQueue();
      bell.refusePlay = false;

      unawaited(service.playBell(second));
      await pumpEventQueue();

      expectRinging(secondAsset);
    });

    test('60. a bell that was refused audio focus does not silence later ones',
        () async {
      bell.refusePlay = true;
      unawaited(service.playBell(first));
      await pumpEventQueue();
      expect(bell.isPlaying, isFalse);
      bell.refusePlay = false;

      unawaited(service.playBell(second));
      await pumpEventQueue();

      expectRinging(secondAsset);
    });

    test('61. a second bell replaces one that is still ringing', () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();
      expectRinging(firstAsset);

      unawaited(service.playBell(second));
      await pumpEventQueue();

      expectRinging(secondAsset);
      expect(bell.calls.where((c) => c == firstAsset), hasLength(1));
    });

    test('62. of two bells requested together, the second one rings',
        () async {
      unawaited(service.playBell(first));
      unawaited(service.playBell(second));
      await pumpEventQueue();

      expectRinging(secondAsset);
    });

    test('63. a request for no bell leaves the ringing one alone', () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();

      unawaited(service.playBell(AudioSource.none));
      await pumpEventQueue();
      expectRinging(firstAsset);

      bell.failPlayback();
      await pumpEventQueue();
      expectRinging(firstAsset);
    });

    test('64. a bell whose play() fails later is retried only once', () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();

      bell.failPlayback();
      await pumpEventQueue();
      expectRinging(firstAsset);
      expect(bell.calls.where((c) => c == 'play'), hasLength(2));

      bell.failPlayback();
      await pumpEventQueue();
      expect(bell.isPlaying, isFalse);
      expect(bell.calls.where((c) => c == 'play'), hasLength(2));
    });

    test('65. a late error from a replaced bell leaves the newer one alone',
        () async {
      bell.throwOnPlayOnce = true;
      bell.gateOn('play');
      unawaited(service.playBell(first));
      await pumpEventQueue();
      unawaited(service.playBell(second));
      await pumpEventQueue();

      bell.releaseGate(); // the first play() now fails, the second one starts
      await pumpEventQueue();

      expectRinging(secondAsset);
      expect(bell.calls.where((c) => c == firstAsset), hasLength(1));
    });

    test('66. a bell that fails while a newer one waits is not retried',
        () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();
      bell.gateOn('setAsset');
      unawaited(service.playBell(second));
      await pumpEventQueue();

      bell.failPlayback();
      await pumpEventQueue();
      bell.releaseGate();
      await pumpEventQueue();

      expectRinging(secondAsset);
      expect(bell.calls.where((c) => c == firstAsset), hasLength(1));
    });

    test('67. stopAll() silences a ringing bell and it is not retried',
        () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();

      await service.stopAll();
      await pumpEventQueue();

      expect(bell.isPlaying, isFalse);
      expect(bell.calls.where((c) => c == 'play'), hasLength(1));
    });

    test('68. the warm-up stops and restores the volume once its sound ends',
        () async {
      unawaited(service.warmUp(first));
      await pumpEventQueue();
      expect(bell.lastVolume, 0.0);

      bell.finishPlayback();
      await pumpEventQueue();

      expect(bell.calls.sublist(bell.calls.length - 2), ['stop', 'setVolume:1.0']);
    });

    test('69. a warm-up whose play() fails later still restores the volume',
        () async {
      unawaited(service.warmUp(first));
      await pumpEventQueue();

      bell.failPlayback();
      await pumpEventQueue();

      expect(bell.lastVolume, 1.0);
    });

    test('70. a warm-up never cuts off a bell that is already ringing',
        () async {
      unawaited(service.playBell(first));
      await pumpEventQueue();

      unawaited(service.warmUp(second));
      await pumpEventQueue();

      expectRinging(firstAsset);
    });
  });

  // -------------------------------------------------------------------------
  // handleInterruption()
  // -------------------------------------------------------------------------

  group('handleInterruption()', () {
    test('22. transient interruption while music playing pauses player and keeps isMusicPlaying true',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.calls.clear();

      await service.handleInterruption(began: true, transient: true);

      expect(musicPlayer.calls, contains('pause'));
      expect(musicPlayer.calls, isNot(contains('stop')));
      expect(service.isMusicPlaying, isTrue);
      expect(service.isMusicInterrupted, isTrue);
    });

    test('23. focus regained after transient interruption resumes playback',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);
      musicPlayer.calls.clear();

      await service.handleInterruption(began: false, transient: true);

      expect(musicPlayer.calls, contains('play'));
      expect(service.isMusicInterrupted, isFalse);
      expect(service.isMusicPlaying, isTrue);
    });

    test('24. permanent interruption while music playing stops both players and clears isMusicPlaying',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.calls.clear();

      await service.handleInterruption(began: true, transient: false);

      expect(musicPlayer.calls, contains('stop'));
      expect(bellPlayer.calls, contains('stop'));
      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });

    test('25. transient interruption when no music is playing does nothing to either player',
        () async {
      await service.handleInterruption(began: true, transient: true);

      expect(musicPlayer.calls, isEmpty);
      expect(bellPlayer.calls, isEmpty);
      expect(service.isMusicInterrupted, isFalse);
    });

    test('26. focus regained when not interrupted does nothing', () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.calls.clear();

      await service.handleInterruption(began: false, transient: true);

      expect(musicPlayer.calls, isEmpty);
    });

    test('27. stopBackgroundMusic while interrupted clears interruption state',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);

      await service.stopBackgroundMusic();

      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });

    test('28. permanent interruption stops bell player even when no music is playing',
        () async {
      await service.handleInterruption(began: true, transient: false);

      expect(bellPlayer.calls, contains('stop'));
      expect(musicPlayer.calls, isEmpty);
    });

    test('34. permanent interruption while transiently interrupted clears both flags and stops both players',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);
      bellPlayer.calls.clear();
      musicPlayer.calls.clear();

      await service.handleInterruption(began: true, transient: false);

      expect(bellPlayer.calls, contains('stop'));
      expect(musicPlayer.calls, contains('stop'));
      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });

    test('35. focus regained after permanent interruption does nothing',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: false);
      bellPlayer.calls.clear();
      musicPlayer.calls.clear();

      await service.handleInterruption(began: false, transient: false);

      expect(bellPlayer.calls, isEmpty);
      expect(musicPlayer.calls, isEmpty);
      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });
  });

  // -------------------------------------------------------------------------
  // handleInterruption() — failure paths
  // -------------------------------------------------------------------------

  group('handleInterruption() — failure paths', () {
    test('29. pause fails during transient interruption — isMusicInterrupted stays false',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.throwOnPause = true;

      await service.handleInterruption(began: true, transient: true);

      expect(service.isMusicInterrupted, isFalse);
      expect(service.isMusicPlaying, isTrue);
    });

    test('30. resume fails after transient interruption — both flags cleared, music not playing',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);
      musicPlayer.throwOnPlay = true;
      musicPlayer.calls.clear();

      await service.handleInterruption(began: false, transient: true);
      await pumpEventQueue(); // play() errors are handled asynchronously

      expect(service.isMusicInterrupted, isFalse);
      expect(service.isMusicPlaying, isFalse);
    });

    test('36. music stop throws during permanent interruption — isMusicPlaying still cleared',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      musicPlayer.throwOnStop = true;

      await service.handleInterruption(began: true, transient: false);

      expect(bellPlayer.calls, contains('stop'));
      expect(musicPlayer.calls, contains('stop'));
      expect(service.isMusicPlaying, isFalse);
      expect(service.isMusicInterrupted, isFalse);
    });

    test('37. two consecutive transient interruptions — second pause also called',
        () async {
      await service.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      await service.handleInterruption(began: true, transient: true);
      musicPlayer.calls.clear();

      await service.handleInterruption(began: true, transient: true);

      expect(musicPlayer.calls, contains('pause'));
      expect(service.isMusicInterrupted, isTrue);
      expect(service.isMusicPlaying, isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // Music follows the session (issue #185)
  // -------------------------------------------------------------------------

  group('music follows the session', () {
    const track = AudioSource.custom('/music.mp3');

    test('41. stopping silences music whose play() is still pending', () async {
      await service.startBackgroundMusic(track);
      expect(musicPlayer.isPlaying, isTrue);

      await service.stopBackgroundMusic();

      expect(musicPlayer.isPlaying, isFalse);
    });

    test('42. pause silences the music and resume continues the same track',
        () async {
      await service.startBackgroundMusic(track);
      musicPlayer.calls.clear();

      await service.pauseBackgroundMusic();
      expect(musicPlayer.isPlaying, isFalse);
      expect(service.isMusicPlaying, isFalse);

      service.resumeBackgroundMusic();
      expect(musicPlayer.isPlaying, isTrue);
      expect(service.isMusicPlaying, isTrue);
      expect(musicPlayer.calls, ['pause', 'play'],
          reason: 'the track must not be reloaded from the start');
    });

    test('43. stopping a paused session releases the player for good',
        () async {
      await service.startBackgroundMusic(track);
      await service.pauseBackgroundMusic();

      await service.stopBackgroundMusic();
      service.resumeBackgroundMusic();

      expect(musicPlayer.calls.last, 'stop');
      expect(musicPlayer.isPlaying, isFalse);
    });

    test('44. pause and resume do nothing without music', () async {
      await service.pauseBackgroundMusic();
      service.resumeBackgroundMusic();

      expect(musicPlayer.calls, isEmpty);
    });

    test('45. music stopped while its file is loading never starts', () async {
      musicPlayer.gateOn('setFilePath');
      final start = service.startBackgroundMusic(track);
      await pumpEventQueue();

      await service.stopBackgroundMusic();
      musicPlayer.releaseGate();
      await start;

      expect(musicPlayer.calls, isNot(contains('play')));
      expect(service.isMusicPlaying, isFalse);
    });

    test('46. music paused while its file is loading waits for resume',
        () async {
      musicPlayer.gateOn('setFilePath');
      final start = service.startBackgroundMusic(track);
      await pumpEventQueue();

      await service.pauseBackgroundMusic();
      musicPlayer.releaseGate();
      await start;
      expect(musicPlayer.isPlaying, isFalse);

      service.resumeBackgroundMusic();
      expect(musicPlayer.isPlaying, isTrue);
    });

    test('47. a load abandoned by a stop does not disturb the next session',
        () async {
      musicPlayer.gateOn('setVolume');
      final first = service.startBackgroundMusic(track);
      await pumpEventQueue();
      await service.stopBackgroundMusic();
      final second = service
          .startBackgroundMusic(const AudioSource.custom('/second.mp3'));
      await pumpEventQueue();

      musicPlayer.releaseGate();
      await Future.wait([first, second]);

      expect(musicPlayer.lastFilePath, '/second.mp3');
      expect(musicPlayer.calls.where((c) => c == 'play'), hasLength(1));
      expect(musicPlayer.isPlaying, isTrue);
      expect(service.isMusicPlaying, isTrue);
    });

    test('48. a play() that fails at once is handled, not thrown', () async {
      musicPlayer.throwOnPlay = true;

      await service.startBackgroundMusic(track);
      await pumpEventQueue();

      expect(service.isMusicPlaying, isFalse);
    });

    test('49. a play() that fails later clears isMusicPlaying', () async {
      await service.startBackgroundMusic(track);
      expect(service.isMusicPlaying, isTrue);

      musicPlayer.failPlayback();
      await pumpEventQueue();

      expect(service.isMusicPlaying, isFalse);
    });

    test('50. interruption during a paused session does not restart music',
        () async {
      await service.startBackgroundMusic(track);
      await service.pauseBackgroundMusic();

      await service.handleInterruption(began: true, transient: true);
      await service.handleInterruption(began: false, transient: true);

      expect(musicPlayer.isPlaying, isFalse);
    });

    test('51. session paused during an interruption stays silent after it',
        () async {
      await service.startBackgroundMusic(track);
      await service.handleInterruption(began: true, transient: true);
      await service.pauseBackgroundMusic();

      await service.handleInterruption(began: false, transient: true);

      expect(musicPlayer.isPlaying, isFalse);
    });

    test('52. resuming during an interruption waits for it to end', () async {
      await service.startBackgroundMusic(track);
      await service.pauseBackgroundMusic();
      await service.handleInterruption(began: true, transient: true);

      service.resumeBackgroundMusic();
      expect(musicPlayer.isPlaying, isFalse);
      expect(service.isMusicInterrupted, isTrue);

      await service.handleInterruption(began: false, transient: true);
      expect(musicPlayer.isPlaying, isTrue);
    });

    test('53. an interruption while the file is loading delays the music',
        () async {
      musicPlayer.gateOn('setFilePath');
      final start = service.startBackgroundMusic(track);
      await pumpEventQueue();

      await service.handleInterruption(began: true, transient: true);
      musicPlayer.releaseGate();
      await start;
      expect(musicPlayer.isPlaying, isFalse);

      await service.handleInterruption(began: false, transient: true);
      expect(musicPlayer.isPlaying, isTrue);
    });

    test('54. after a permanent interruption only an explicit resume plays',
        () async {
      await service.startBackgroundMusic(track);
      await service.handleInterruption(began: true, transient: false);
      await service.handleInterruption(began: false, transient: true);
      expect(musicPlayer.isPlaying, isFalse);

      await service.pauseBackgroundMusic();
      service.resumeBackgroundMusic();

      expect(musicPlayer.isPlaying, isTrue);
    });
  });

  group('RealAudioPlayer', () {
    test('56. overlapping loads leave the newest file playing', () async {
      final players = <FakeJustAudioPlayer>[];
      final player = RealAudioPlayer(createPlayer: () {
        players.add(FakeJustAudioPlayer());
        return players.last;
      });

      final first = player.setFilePath('/first.mp3');
      final second = player.setFilePath('/second.mp3');
      await pumpEventQueue();
      for (var i = 0; i < players.length; i++) {
        players[i].disposeGate.complete();
        await pumpEventQueue();
      }
      await Future.wait([first, second]);
      await player.play();

      expect(players.singleWhere((p) => p.played).path, '/second.mp3');
      expect(players.where((p) => !p.disposed), hasLength(1),
          reason: 'replaced players must all be released');
    });
  });

  // -------------------------------------------------------------------------
  // init() — session wiring
  // -------------------------------------------------------------------------

  group('init()', () {
    late FakeAudioSession fakeSession;
    late FakeAudioPlayer bell;
    late FakeAudioPlayer music;
    late AudioService sessionService;

    setUp(() {
      fakeSession = FakeAudioSession();
      bell = FakeAudioPlayer();
      music = FakeAudioPlayer(playStaysPending: true);
      sessionService = AudioService.withPlayers(
        bellPlayer: bell,
        musicPlayer: music,
        sessionFactory: () async => fakeSession,
      );
    });

    tearDown(() async {
      await fakeSession.close();
    });

    test('31. configures session with media usage and gain focus type, no duckOthers',
        () async {
      await sessionService.init();

      expect(fakeSession.lastConfiguration, isNotNull);
      final cfg = fakeSession.lastConfiguration!;
      expect(cfg.androidAudioAttributes?.usage, AndroidAudioUsage.media);
      expect(cfg.androidAudioFocusGainType, AndroidAudioFocusGainType.gain);
      expect(cfg.avAudioSessionCategoryOptions,
          isNot(AVAudioSessionCategoryOptions.duckOthers));
    });

    test('32. interruption event from stream triggers handleInterruption',
        () async {
      await sessionService.init();
      await sessionService.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      music.calls.clear();

      fakeSession.emitInterruption(
        AudioInterruptionEvent(true, AudioInterruptionType.pause),
      );
      await Future<void>.delayed(Duration.zero);

      expect(music.calls, contains('pause'));
      expect(sessionService.isMusicInterrupted, isTrue);
    });

    test('33. calling init() twice registers only one active subscription',
        () async {
      await sessionService.init();
      await sessionService.init();
      await sessionService.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      music.calls.clear();

      fakeSession.emitInterruption(
        AudioInterruptionEvent(true, AudioInterruptionType.pause),
      );
      await Future<void>.delayed(Duration.zero);

      expect(music.calls.where((c) => c == 'pause').length, 1);
    });

    test('38. AudioInterruptionType.unknown via stream triggers non-transient path — stops both players',
        () async {
      await sessionService.init();
      await sessionService.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      music.calls.clear();

      fakeSession.emitInterruption(
        AudioInterruptionEvent(true, AudioInterruptionType.unknown),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bell.calls, contains('stop'));
      expect(music.calls, contains('stop'));
      expect(sessionService.isMusicPlaying, isFalse);
      expect(sessionService.isMusicInterrupted, isFalse);
    });

    test('39. focus-regained event after transient interruption resumes playback via stream',
        () async {
      await sessionService.init();
      await sessionService.startBackgroundMusic(const AudioSource.custom('/music.mp3'));
      fakeSession.emitInterruption(
        AudioInterruptionEvent(true, AudioInterruptionType.pause),
      );
      await Future<void>.delayed(Duration.zero);
      music.calls.clear();

      fakeSession.emitInterruption(
        AudioInterruptionEvent(false, AudioInterruptionType.pause),
      );
      await Future<void>.delayed(Duration.zero);

      expect(music.calls, contains('play'));
      expect(sessionService.isMusicInterrupted, isFalse);
      expect(sessionService.isMusicPlaying, isTrue);
    });

    test(
        '55. unplugging headphones silences music until an explicit resume, '
        'even after a later interruption ends', () async {
      final noisy = StreamController<void>.broadcast();
      addTearDown(noisy.close);
      sessionService = AudioService.withPlayers(
        bellPlayer: bell,
        musicPlayer: music,
        sessionFactory: () async => fakeSession,
        noisyEvents: () => noisy.stream,
      );
      await sessionService.init();
      await sessionService
          .startBackgroundMusic(const AudioSource.custom('/music.mp3'));

      noisy.add(null);
      await pumpEventQueue();
      expect(music.isPlaying, isFalse);

      await sessionService.handleInterruption(began: true, transient: true);
      await sessionService.handleInterruption(began: false, transient: true);
      expect(music.isPlaying, isFalse);

      sessionService.resumeBackgroundMusic();
      expect(music.isPlaying, isTrue);
    });

    test('40. init() swallows a session factory exception', () async {
      sessionService = AudioService.withPlayers(
        bellPlayer: FakeAudioPlayer(),
        musicPlayer: FakeAudioPlayer(),
        sessionFactory: () async => throw Exception('factory failed'),
      );

      await expectLater(sessionService.init(), completes);
    });
  });
}
