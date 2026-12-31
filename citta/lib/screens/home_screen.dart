import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:citta/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/quote_model.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../providers/app_state.dart';
import '../services/audio_service.dart';
import '../services/timer_service.dart';
import '../models/session_model.dart';
import '../theme/adaptive_colors.dart';
import '../theme/theme_ornament.dart';
import '../widgets/ornaments.dart';
import '../widgets/quote_card.dart';
import '../widgets/timer_display.dart';
import '../widgets/timer_controls.dart';
import '../widgets/pre_session_config.dart';
import 'session_complete_screen.dart';
import 'package:uuid/uuid.dart';
import '../models/audio_source.dart';
import '../models/config_model.dart';

const _cittaTitles = [
  'Citta',       // English
  'चित्त',       // Sanskrit / Hindi
  'ಚಿತ್ತ',       // Kannada
  'சித்த',       // Tamil
  'చిత్త',       // Telugu
  'ചിത്ത',       // Malayalam
];

class HomeScreen extends StatefulWidget {
  final int visitCount;
  const HomeScreen({super.key, this.visitCount = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // How often (in elapsed seconds) an active session is checkpointed to
  // disk, so a crash mid-session loses at most this much progress without
  // needing the app to be backgrounded first.
  static const _checkpointIntervalSeconds = 30;

  static const _bodyPadding = 24.0;
  static const _startButtonSize = 160.0;
  static const _startButtonGap = 16.0;
  static const _quoteGap = 16.0;

  /// The gap between the timer and its controls.
  static const _controlsGap = 40.0;

  /// The body height the timer, the gap and the controls need one above the
  /// other. A shorter body, such as a phone in landscape, puts the controls
  /// beside the timer instead (issue #221).
  static const _stackedSessionHeight =
      TimerDisplay.extent + _controlsGap + TimerControls.buttonSize;

  /// The body width the timer and the controls need side by side.
  static const _sideBySideSessionWidth =
      TimerDisplay.extent + _controlsGap + TimerControls.buttonSize;

  late TimerService _timerService;
  // Kept for dispose(), where the context can no longer be read.
  late final AudioService _audioService;
  bool _showPreSessionConfig = false;
  // Ad-hoc overrides (null means use config default)
  TimerMode? _adHocMode;
  int? _adHocDuration;
  // Set when a session starts; used to write the in-progress marker.
  String? _sessionId;
  DateTime? _sessionStartDate;
  // Completes once the last finished session's store has settled: stored
  // and its marker cleared, or its marker updated to the ended session.
  // Until then, the next session's marker writes wait (issue #218): there is
  // one marker file, and it may be the only copy of the finished session.
  // The trade-off is that the new session has no crash-recovery marker
  // while that store is pending (normally milliseconds).
  Future<void> _previousSessionSettled = Future.value();
  String get _title => _cittaTitles[widget.visitCount % _cittaTitles.length];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timerService = TimerService();
    _audioService = context.read<AppState>().audioService;
    _setupTimerCallbacks();
  }

  void _setupTimerCallbacks() {
    final appState = context.read<AppState>();
    _timerService.onComplete = () {
      HapticFeedback.heavyImpact();
      if (mounted) unawaited(_onSessionComplete(completedFully: true));
    };
    _timerService.onIntervalBell = () {
      _playBell(appState.config.bellInterval,
          fallback: ConfigModel.defaultBellInterval);
    };
    _timerService.onStart = () {
      _playBell(appState.config.bellStart,
          fallback: ConfigModel.defaultBellStart);
      if (appState.config.backgroundMusic != null) {
        unawaited(_audioService
            .startBackgroundMusic(appState.config.backgroundMusic!));
      }
    };
    _timerService.onTick = () {
      if (_timerService.elapsedSeconds % _checkpointIntervalSeconds == 0) {
        unawaited(_saveInProgressMarker());
      }
    };
  }

  /// Plays [bellId], or [fallback] if its custom file is gone (issue #220).
  Future<void> _playBell(AudioSource bellId,
      {required AudioSource fallback}) async {
    final appState = context.read<AppState>();
    await appState.audioService.playBell(bellId, fallback: fallback);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_timerService.state == TimerState.running) {
        _pauseTimerAndMusic();
      }
      // Fire-and-forget real disk I/O — a test asserting on its completion
      // must poll the marker file (see _waitForMarker in home_screen_test.dart)
      // rather than relying on tester.pump(), which can't drive real I/O.
      unawaited(_saveInProgressMarker());
    } else if (state == AppLifecycleState.resumed) {
      // The daily verse follows the local date (issue #224).
      context.read<AppState>().refreshDailyQuote();
    }
  }

  void _startSession() {
    final appState = context.read<AppState>();
    final config = appState.config;

    final mode = _adHocMode ?? config.timerMode;
    final duration = _adHocDuration ?? config.countdownDuration;

    _timerService.configure(
      mode: mode,
      targetDuration: duration,
      intervalDuration: config.intervalDuration,
      intervalEnabled: config.intervalEnabled,
    );

    // A session that ended but could not be stored is kept in the marker
    // (issue #218); try storing it again before this session's marker
    // replaces it. Queued ahead of that marker save, so it runs first.
    unawaited(_previousSessionSettled
        .then((_) => appState.storeFinishedInProgressSession())
        .catchError((Object _) {}));

    _sessionId = const Uuid().v4();
    _sessionStartDate = DateTime.now();

    _setupTimerCallbacks();
    _timerService.start();
    WakelockPlus.enable().catchError(
      (Object _) {},
      test: (e) => e is PlatformException,
    );
    HapticFeedback.mediumImpact();
    setState(() {
      _showPreSessionConfig = false;
    });

    // Fire-and-forget real disk I/O — a test asserting on its completion
    // must poll the marker file (see _waitForMarker in home_screen_test.dart)
    // rather than relying on tester.pump(), which can't drive real I/O.
    unawaited(_saveInProgressMarker());
  }

  Future<void> _saveInProgressMarker() {
    if (_sessionId == null || !mounted) return Future.value();
    try {
      // Snapshot state now, not when the queued write eventually runs, so a
      // save enqueued at pause-time can't pick up seconds ticked after it.
      final appState = context.read<AppState>();
      final id = _sessionId!;
      final startDate = _sessionStartDate!;
      final elapsedSeconds = _timerService.elapsedSeconds;
      final timerMode = _timerService.mode;
      final targetDuration = _timerService.targetDuration;
      // AppState serializes every marker save and clear, whoever makes it,
      // so overlapping fire-and-forget calls (start, pause, resume,
      // background, periodic checkpoint, Session Notes' clear) can't
      // interleave their multi-step atomic writes on the same file, and one
      // failing op can't block later ones.
      // Also waits for the previous session's store to settle (see
      // _previousSessionSettled); queued in call order either way.
      return _previousSessionSettled
          .then((_) => appState.saveInProgressSession(
                id: id,
                startDate: startDate,
                elapsedSeconds: elapsedSeconds,
                timerMode: timerMode,
                targetDuration: targetDuration,
              ))
          .catchError((Object _) {
        // clearInProgressSession handles any partial writes from a failed save
      });
    } catch (_) {
      return Future.value();
    }
  }

  Future<void> _onSessionComplete({required bool completedFully}) async {
    // Guard against reentrancy (e.g. natural completion and a manual stop
    // firing close together): the second call becomes a no-op instead of a
    // null-check throw, which — now that this method is async and invoked
    // via unawaited() — would otherwise surface as an unhandled Future
    // rejection rather than a loud synchronous crash.
    if (_sessionId == null) return;

    // Capture and null immediately so no new marker saves start after this point.
    final sessionId = _sessionId!;
    final startDate = _sessionStartDate!;
    final targetDuration = _timerService.targetDuration;
    _sessionId = null;
    _sessionStartDate = null;

    WakelockPlus.disable().catchError(
      (Object _) {},
      test: (e) => e is PlatformException,
    );
    final appState = context.read<AppState>();
    unawaited(_audioService.stopBackgroundMusic());
    _playBell(appState.config.bellEnd, fallback: ConfigModel.defaultBellEnd);

    final session = SessionModel(
      id: sessionId,
      date: DateTime.now(),
      duration: _timerService.elapsedSeconds,
      timerMode: _timerService.mode,
      completedFully: completedFully,
    );

    // Store the session now (issue #218), not on the notes screen: Back
    // there, or Android killing the app while it is open, would otherwise
    // lose it. Started before the push so this write is queued ahead of any
    // Save/Skip; add-if-absent means it can never overwrite what Save/Skip
    // stored, and Save/Skip upsert, so the session is stored exactly once.
    // The handler is attached at once, so a failure can't surface as an
    // unhandled error while nothing is awaiting it yet.
    final stored = appState
        .addSessionIfAbsent(session)
        .then((_) => true, onError: (Object _) => false);

    // Push immediately so the UI transition isn't delayed by the writes
    // below.
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SessionCompleteScreen(session: session),
        ),
      ).then((_) {
        _timerService.reset();
        _adHocMode = null;
        _adHocDuration = null;
        setState(() {});
        // Back on Session Complete, or Session Notes replacing it: if the
        // store failed, try again from the marker. Waits for the store
        // first, since the user can get here before a slow store has failed.
        unawaited(stored
            .then((_) => appState.storeFinishedInProgressSession())
            .catchError((Object _) {}));
      }),
    );

    // Settles after the previous session has: this session's own held
    // marker saves wait for that, and its clear (or ended-marker write) must
    // come after them, or a held save would write its marker back.
    final settled = _previousSessionSettled.then((_) => _settleStore(
          appState,
          stored,
          session,
          startDate: startDate,
          targetDuration: targetDuration,
        ));
    _previousSessionSettled = settled;
    await settled;
  }

  /// Once [stored] completes: clears [session]'s marker if it was stored,
  /// otherwise records the ended session in the marker. Never throws.
  Future<void> _settleStore(
    AppState appState,
    Future<bool> stored,
    SessionModel session, {
    required DateTime startDate,
    required int targetDuration,
  }) async {
    try {
      if (await stored) {
        // Clears the marker only if it is still this session's. A kill
        // between the store and the clear leaves both; the id-dedup check in
        // SessionRecoveryService.recover then skips the marker.
        await appState.clearInProgressSessionFor(session.id);
      } else {
        // The marker is now the only copy of the session on disk. Record how
        // it ended, so a retry or start-up recovery rebuilds it as it
        // finished rather than from its last checkpoint.
        await appState.markInProgressSessionFinished(
          session,
          startDate: startDate,
          targetDuration: targetDuration,
        );
      }
    } catch (_) {
      // Best-effort: StorageService.recoverIfNeeded does NOT repair a marker
      // left behind by a failed delete here (it only repairs a missing main
      // file via a dangling .tmp/.bak). The real protection against a stale
      // marker resurrecting a duplicate session on next launch is the id-dedup
      // check in SessionRecoveryService.recover.
    }
  }

  void _pauseTimerAndMusic() {
    _timerService.pause();
    unawaited(_audioService.pauseBackgroundMusic());
  }

  void _pauseSession() {
    _pauseTimerAndMusic();
    HapticFeedback.lightImpact();
    // Pausing is a meaningful transition worth checkpointing immediately,
    // rather than waiting for the periodic on-tick cadence (which doesn't
    // fire while paused) or the app being backgrounded.
    unawaited(_saveInProgressMarker());
  }

  void _resumeSession() {
    _timerService.resume();
    _audioService.resumeBackgroundMusic();
    HapticFeedback.lightImpact();
    unawaited(_saveInProgressMarker());
  }

  void _stopSession() {
    _timerService.stop();
    HapticFeedback.mediumImpact();
    // Stopwatch sessions are always complete (no fixed target to miss).
    // Countdown sessions stopped early are incomplete.
    unawaited(_onSessionComplete(
      completedFully: _timerService.mode == TimerMode.stopwatch,
    ));
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError(
      (Object _) {},
      test: (e) => e is PlatformException,
    );
    WidgetsBinding.instance.removeObserver(this);
    _timerService.dispose();
    unawaited(_audioService.stopBackgroundMusic());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quote =
        context.select<AppState, QuoteModel?>((s) => s.quoteService.todayQuote);
    final timerMode =
        context.select<AppState, TimerMode>((s) => s.config.timerMode);
    final countdownDuration =
        context.select<AppState, int>((s) => s.config.countdownDuration);
    final isSessionActive = _timerService.state == TimerState.running ||
        _timerService.state == TimerState.paused;
    final textSecondary = context.adaptiveColors.textSecondary;
    final colorScheme = Theme.of(context).colorScheme;
    final ornament = context.ornament;
    final header = ornament?.header;

    return OrnamentEdge(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: header,
          // No tint on the red when a tall quote scrolls under the bar.
          scrolledUnderElevation: header == null ? null : 0,
          flexibleSpace: header == null
              ? null
              : OrnamentHeaderDots(color: ornament!.onHeader),
          title: Padding(
            padding: ornamentTitlePadding(ornament),
            child: Text(
              _title,
              style: TextStyle(
                color: header == null ? null : ornament!.onHeader,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
        body: ListenableBuilder(
          listenable: _timerService,
          builder: (context, _) {
            final summary =
                _getConfigSummary(timerMode, countdownDuration, l10n);
            final start = ornament != null &&
                    _timerService.state == TimerState.idle &&
                    !_showPreSessionConfig
                ? _buildOrnamentedStart(ornament, colorScheme, l10n, quote,
                    _buildSummaryButton(summary, textSecondary))
                : null;
            return SafeArea(
              child: Padding(
                padding: ornamentPadding(ornament, horizontal: _bodyPadding),
                child: start ??
                    _sideBySideIfShort(Column(
                      children: [
                        // Quote card (hidden during session), aligned to the bottom
                        // of the top flex section. SingleChildScrollView clips the
                        // card on narrow-height viewports without a layout error.
                        Expanded(
                          child: _buildTopRegion(
                              context, ornament, isSessionActive ? null : quote),
                        ),
                        // Timer display
                        if (isSessionActive ||
                            _timerService.state == TimerState.completed) ...[
                          TimerDisplay(timerService: _timerService),
                          const SizedBox(height: _controlsGap),
                          TimerControls(
                            timerService: _timerService,
                            onPause: _pauseSession,
                            onResume: _resumeSession,
                            onStop: _stopSession,
                          ),
                        ] else ...[
                          // Idle state — show start button
                          if (_showPreSessionConfig)
                            PreSessionConfig(
                              // PreSessionConfig is only visible after setState, so
                              // reading a snapshot here is always fresh enough.
                              config: context.read<AppState>().config,
                              adHocMode: _adHocMode,
                              adHocDuration: _adHocDuration,
                              onModeChanged: (mode) =>
                                  setState(() => _adHocMode = mode),
                              onDurationChanged: (dur) =>
                                  setState(() => _adHocDuration = dur),
                              onStart: _startSession,
                              onCancel: () =>
                                  setState(() => _showPreSessionConfig = false),
                            )
                          else ...[
                            _buildStartButton(colorScheme, l10n, false),
                            const SizedBox(height: _startButtonGap),
                            _buildSummaryButton(summary, textSecondary),
                          ],
                        ],
                        const Spacer(),
                      ],
                    )),
              ),
            );
          },
        ),
      ),
    );
  }

  /// [stacked], or during a session in a body too short for it (such as a
  /// phone in landscape) but wide enough, the timer with its controls beside
  /// it.
  Widget _sideBySideIfShort(Widget stacked) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _timerService.state != TimerState.idle &&
                  constraints.maxHeight < _stackedSessionHeight &&
                  constraints.maxWidth >= _sideBySideSessionWidth
              ? _buildSideBySideSession()
              : stacked,
    );
  }

  /// A session in a short body: the timer, shrunk to the height there is if
  /// need be, with the controls stacked beside it. The decoration around the
  /// timer is left out, as it is drawn for a timer below the quote area.
  Widget _buildSideBySideSession() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TimerDisplay(timerService: _timerService),
          ),
        ),
        const SizedBox(width: _controlsGap),
        TimerControls(
          timerService: _timerService,
          onPause: _pauseSession,
          onResume: _resumeSession,
          onStop: _stopSession,
          direction: Axis.vertical,
        ),
      ],
    );
  }

  /// The quote card, at the bottom of the area it gets. A card that is too
  /// tall for it is clipped at the top, without a layout error.
  Widget _buildQuoteArea(QuoteModel? quote) {
    return SingleChildScrollView(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      child: quote != null
          ? Padding(
              padding: const EdgeInsets.only(top: 8, bottom: _quoteGap),
              child: QuoteCard(quote: quote),
            )
          : const SizedBox.shrink(),
    );
  }

  /// The quote card above the timer or the options panel, plus the
  /// decoration in a decorated theme.
  Widget _buildTopRegion(
      BuildContext context, ThemeOrnament? ornament, QuoteModel? quote) {
    final quoteArea = _buildQuoteArea(quote);
    if (ornament == null) return quoteArea;
    return OrnamentedTopRegion(
      ornament: ornament,
      ring: _timerService.state == TimerState.idle
          ? null
          : TimerDisplay.ornamentRing(context, _timerService, ornament.style),
      horizontalPadding: _bodyPadding,
      contentGap: _quoteGap,
      content: quoteArea,
    );
  }

  /// The body before a session in a decorated theme, which places the Begin
  /// button lower than a plain palette does.
  Widget _buildOrnamentedStart(
    ThemeOrnament ornament,
    ColorScheme colorScheme,
    AppLocalizations l10n,
    QuoteModel? quote,
    Widget summaryButton,
  ) {
    return OrnamentedStartArea(
      ornament: ornament,
      ring: OrnamentRingTarget(
        extent: _startButtonSize,
        radius: _startButtonSize / 2,
        maxOverhang: ornament.style == OrnamentStyle.ilkal ? 30 : 38,
        dots: true,
      ),
      horizontalPadding: _bodyPadding,
      contentGap: _quoteGap,
      captionGap: _startButtonGap,
      content: _buildQuoteArea(quote),
      button: _buildStartButton(colorScheme, l10n, true),
      caption: summaryButton,
    );
  }

  Widget _buildSummaryButton(String summary, Color color) {
    return TextButton.icon(
      onPressed: () => setState(() => _showPreSessionConfig = true),
      icon: Icon(Icons.tune, size: 14, color: color),
      label: Text(summary, style: TextStyle(color: color, fontSize: 13)),
    );
  }

  Widget _buildStartButton(
      ColorScheme colorScheme, AppLocalizations l10n, bool ornamented) {
    return GestureDetector(
      onTap: _startSession,
      child: Container(
        width: _startButtonSize,
        height: _startButtonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary,
          // The shadow would smudge the line work around the button.
          boxShadow: ornamented
              ? null
              : [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            l10n.homeBegin,
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  String _getConfigSummary(
      TimerMode timerMode, int countdownDuration, AppLocalizations l10n) {
    final mode = timerMode == TimerMode.stopwatch
        ? l10n.homeStopwatch
        : l10n.homeCountdown;
    if (timerMode == TimerMode.stopwatch) return mode;
    final mins = countdownDuration ~/ 60;
    return '$mode \u00b7 $mins ${l10n.homeMin}';
  }
}
