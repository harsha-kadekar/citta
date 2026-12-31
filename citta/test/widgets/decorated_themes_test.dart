import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:provider/provider.dart';

import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/l10n/fallback_localizations_delegate.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/quote_model.dart';
import 'package:citta/models/timer_mode.dart';
import 'package:citta/providers/app_state.dart';
import 'package:citta/screens/main_shell.dart';
import 'package:citta/screens/session_complete_screen.dart';
import 'package:citta/screens/splash_screen.dart';
import 'package:citta/services/audio_service.dart';
import 'package:citta/services/quote_service.dart';
import 'package:citta/services/stats_service.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/theme/app_palette.dart';
import 'package:citta/theme/app_theme.dart';
import 'package:citta/widgets/pre_session_config.dart';
import 'package:citta/widgets/quote_card.dart';
import 'package:citta/widgets/timer_controls.dart';
import 'package:citta/widgets/timer_display.dart';

import '../support/contrast.dart';
import '../support/fake_quotes_bundle.dart';

class _FakeAudioPlayer implements AudioPlayerBase {
  @override Future<void> setAsset(String path) async {}
  @override Future<void> setFilePath(String path) async {}
  @override Future<void> setLoopMode(LoopMode mode) async {}
  @override Future<void> setVolume(double volume) async {}
  @override Future<void> seek(Duration position) async {}
  @override Future<void> play() async {}
  @override Future<void> pause() async {}
  @override Future<void> stop() async {}
  @override Future<void> dispose() async {}
}

class _FakeAudioSession implements AudioSessionBase {
  @override Future<void> configure(AudioSessionConfiguration _) async {}
  @override Stream<AudioInterruptionEvent> get interruptionEventStream =>
      const Stream.empty();
}

const _decorated = ['hoysala', 'rangoli', 'ilkal'];
const _plain = [
  'sage',
  'ocean',
  'lavender',
  'clay',
  'slate',
  'amber',
  'forest',
];

const _phone = Size(390, 844);
const _smallPhones = [Size(320, 568), Size(360, 640)];

/// Every piece of decoration carries one of these keys.
const _ring = ValueKey('ornament-ring');
const _frieze = ValueKey('ornament-frieze');
const _edge = ValueKey('ornament-edge');
const _headerDots = ValueKey('ornament-header');
const _openingBand = ValueKey('ornament-opening-band');
const _dotTimer = ValueKey('ornament-dot-timer');
const _allKeys = [
  _ring,
  _frieze,
  _edge,
  _headerDots,
  _openingBand,
  _dotTimer,
];

const _shortText = 'Be still.';
const _longText =
    'You have a right to perform your prescribed duties, but you are not '
    'entitled to the fruits of your actions. Never consider yourself the '
    'cause of the results of your activities, and never be attached to '
    'not doing your duty.';

QuoteModel _quote(String text) => QuoteModel(
      id: 'q',
      source: 'bhagavad_gita',
      reference: '6.5',
      originalText: text,
      translation: text,
    );

Future<AppState> _makeAndInit(
  String basePath, {
  required ConfigModel config,
  String quote = _shortText,
}) async {
  final storage = StorageService.withBasePath(basePath);
  await storage.saveConfig(config);
  final appState = AppState(
    storageService: storage,
    quoteService: QuoteService(storage,
        bundle: FakeQuotesBundle([
          {
            'id': 'q',
            'source': 'bhagavad_gita',
            'reference': '6.5',
            'originalText': quote,
            'translation': quote,
          }
        ])),
    audioService: AudioService.withPlayers(
      bellPlayer: _FakeAudioPlayer(),
      musicPlayer: _FakeAudioPlayer(),
      sessionFactory: () async => _FakeAudioSession(),
    ),
    statsService: const StatsService(),
  );
  await appState.initialize();
  return appState;
}

/// Wraps [home] the way main.dart does.
Widget _app(
  String palette,
  Widget home, {
  bool dark = false,
  double textScale = 1,
  Locale locale = const Locale('en'),
}) {
  final resolved = AppPaletteStorage.fromStorageString(palette);
  return MaterialApp(
    theme: AppTheme.lightTheme(resolved),
    darkTheme: AppTheme.darkTheme(resolved),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    themeAnimationDuration: Duration.zero,
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      FallbackMaterialLocalizationsDelegate(),
      GlobalWidgetsLocalizations.delegate,
      FallbackCupertinoLocalizationsDelegate(),
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  );
}

/// The app shell, themed from the config on every change.
Widget _shell(
  AppState appState, {
  bool dark = false,
  double textScale = 1,
  Locale locale = const Locale('en'),
}) =>
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: Consumer<AppState>(
        builder: (context, appState, _) => _app(
          appState.config.colorPalette,
          const MainShell(),
          dark: dark,
          textScale: textScale,
          locale: locale,
        ),
      ),
    );

void _setSize(WidgetTester tester, Size size) {
  addTearDown(tester.view.reset);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

/// Phones turned on their side, with a status bar at the top (issue #221).
const _landscapePhones = [Size(800, 360), Size(640, 360)];

void _setLandscape(WidgetTester tester, Size size) {
  _setSize(tester, size);
  tester.view.padding = const FakeViewPadding(top: 24);
}

/// The 56px circle of the control showing [icon].
Rect _controlRect(WidgetTester tester, IconData icon) => tester.getRect(find
    .ancestor(of: find.byIcon(icon), matching: find.byType(Container))
    .first);

/// The part of the screen between the app bar and the bottom navigation bar.
Rect _visibleBody(WidgetTester tester) {
  final appBar = tester.getRect(find.byType(AppBar));
  final nav = tester.getRect(find.byType(BottomNavigationBar));
  return Rect.fromLTRB(0, appBar.bottom, nav.width, nav.top);
}

bool _contains(Rect outer, Rect inner) =>
    inner.left >= outer.left - 0.01 &&
    inner.top >= outer.top - 0.01 &&
    inner.right <= outer.right + 0.01 &&
    inner.bottom <= outer.bottom + 0.01;

/// Fails unless the timer and the controls showing [icons] are all fully
/// inside the visible body.
void _expectSessionVisible(WidgetTester tester, List<IconData> icons,
    {String? reason}) {
  final body = _visibleBody(tester);
  final timer = tester.getRect(find.byType(TimerDisplay));
  expect(_contains(body, timer), isTrue,
      reason: '${reason ?? ''} timer $timer outside $body');
  for (final icon in icons) {
    final rect = _controlRect(tester, icon);
    expect(_contains(body, rect), isTrue,
        reason: '${reason ?? ''} $icon $rect outside $body');
  }
}

/// The painted area of the decoration with [key], or null when it is absent
/// or was given no room.
Rect? _ornamentRect(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  if (finder.evaluate().isEmpty) return null;
  final rect = tester.getRect(finder);
  return rect.isEmpty ? null : rect;
}

Finder get _beginCircle =>
    find.ancestor(of: find.text('Begin'), matching: find.byType(Container));

void main() {
  late Directory tmpDir;

  setUp(() => tmpDir = Directory.systemTemp.createTempSync('citta_themes_'));
  tearDown(() => tmpDir.deleteSync(recursive: true));

  Future<AppState> start(
    WidgetTester tester,
    String palette, {
    TimerMode mode = TimerMode.countdown,
    String quote = _shortText,
    int duration = 1200,
  }) async {
    final dir = Directory('${tmpDir.path}/${palette}_${mode.name}')
      ..createSync();
    return (await tester.runAsync(() => _makeAndInit(
          dir.path,
          config: ConfigModel(
            colorPalette: palette,
            timerMode: mode,
            countdownDuration: duration,
          ),
          quote: quote,
        )))!;
  }

  // Lets the checkpoint writes a session starts finish before tearDown
  // deletes the directory.
  Future<void> settleIo(WidgetTester tester) => tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)));

  Future<void> begin(WidgetTester tester) async {
    await tester.tap(find.text('Begin'));
    await tester.pump();
    await settleIo(tester);
  }

  group('plain palettes', () {
    for (final id in _plain) {
      testWidgets('$id has no decoration on any screen', (tester) async {
        _setSize(tester, _phone);
        void expectPlain() {
          for (final key in _allKeys) {
            expect(find.byKey(key), findsNothing, reason: '$key');
          }
        }

        await tester.pumpWidget(_app(
            id, SplashScreen(quote: _quote(_shortText), onDismiss: () {})));
        expectPlain();

        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        expectPlain();
        await begin(tester);
        expectPlain();
      });
    }
  });

  group('decoration', () {
    for (final dark in [false, true]) {
      for (final id in _decorated) {
        final name = '$id ${dark ? 'dark' : 'light'}';

        testWidgets('$name decorates the opening screen', (tester) async {
          _setSize(tester, _phone);
          await tester.pumpWidget(_app(
              id, SplashScreen(quote: _quote(_shortText), onDismiss: () {}),
              dark: dark));
          expect(_ornamentRect(tester, _ring), isNotNull);
          expect(find.byKey(_edge),
              id == 'ilkal' ? findsOneWidget : findsNothing);
          expect(
              find.byKey(_openingBand),
              switch (id) {
                'hoysala' => findsOneWidget,
                'rangoli' => findsNWidgets(2),
                _ => findsNothing,
              });
        });

        testWidgets('$name decorates home and the timer', (tester) async {
          _setSize(tester, _phone);
          final appState = await start(tester, id);
          await tester.pumpWidget(_shell(appState, dark: dark));

          void expectDecorated() {
            expect(_ornamentRect(tester, _ring), isNotNull);
            expect(_ornamentRect(tester, _frieze),
                id == 'hoysala' ? isNotNull : isNull);
            expect(find.byKey(_headerDots),
                id == 'rangoli' ? findsOneWidget : findsNothing);
            expect(find.byKey(_edge),
                id == 'ilkal' ? findsOneWidget : findsNothing);
          }

          expectDecorated();
          await begin(tester);
          expectDecorated();
          expect(find.byKey(_dotTimer),
              id == 'rangoli' ? findsOneWidget : findsNothing);
        });
      }
    }

    testWidgets('other tabs get the colors only', (tester) async {
      _setSize(tester, _phone);
      for (final id in _decorated) {
        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pump();
        for (final key in _allKeys) {
          expect(find.byKey(key), findsNothing, reason: '$id $key');
        }
      }
    });
  });

  group('text contrast', () {
    for (final id in _decorated) {
      for (final dark in [false, true]) {
        testWidgets('$id ${dark ? 'dark' : 'light'} opening screen text',
            (tester) async {
          _setSize(tester, _phone);
          await tester.pumpWidget(_app(
              id, SplashScreen(quote: _quote(_shortText), onDismiss: () {}),
              dark: dark));
          final context = tester.element(find.text('Citta'));
          final background =
              tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
                  Theme.of(context).scaffoldBackgroundColor;
          for (final text in tester.widgetList<Text>(find.byType(Text))) {
            final color = Color.alphaBlend(text.style!.color!, background);
            expect(contrastRatio(color, background),
                greaterThanOrEqualTo(4.5),
                reason: text.data);
          }
          if (id == 'rangoli') {
            expect(
                background,
                isNot(Theme.of(context).scaffoldBackgroundColor),
                reason: 'the opening screen is solid red');
          }
        });

        testWidgets('$id ${dark ? 'dark' : 'light'} home title',
            (tester) async {
          _setSize(tester, _phone);
          final appState = await start(tester, id);
          await tester.pumpWidget(_shell(appState, dark: dark));
          final title = find.descendant(
              of: find.byType(AppBar).first, matching: find.text('Citta'));
          final background = tester
              .widget<Material>(find
                  .descendant(
                      of: find.byType(AppBar).first,
                      matching: find.byType(Material))
                  .first)
              .color!;
          final color = tester
              .renderObject<RenderParagraph>(find.descendant(
                  of: title, matching: find.byType(RichText)))
              .text
              .style!
              .color!;
          expect(contrastRatio(color, background), greaterThanOrEqualTo(4.5));
        });
      }
    }
  });

  group('layout', () {
    for (final size in [_phone, ..._smallPhones]) {
      testWidgets(
          'timer controls stay in place and the quote keeps its room at '
          '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        _setSize(tester, size);

        Future<Map<String, Rect>> measure(String id, String quote) async {
          final appState = await start(tester, id, quote: quote);
          await tester.pumpWidget(_shell(appState));
          final card = find.byType(QuoteCard);
          final rects = {
            'begin': tester.getRect(_beginCircle.first),
            'summary': tester.getRect(find.text('Countdown · 20 min')),
            'nav': tester.getRect(find.byType(BottomNavigationBar)),
            'card': tester.getRect(card),
            'cardViewport': tester.getRect(find
                .ancestor(
                    of: card, matching: find.byType(SingleChildScrollView))
                .first),
          };
          await begin(tester);
          rects['pause'] = tester.getRect(find.byIcon(Icons.pause_rounded));
          rects['stop'] = tester.getRect(find.byIcon(Icons.stop_rounded));
          rects['clock'] = tester.getRect(find.text('20:00'));
          await tester.pumpWidget(const SizedBox());
          return rects;
        }

        for (final quote in [_shortText, _longText]) {
          final plain = await measure('sage', quote);
          for (final id in _decorated) {
            final rects = await measure(id, quote);
            // Ilkal moves everything sideways, clear of its border.
            final shift = id == 'ilkal' ? const Offset(12, 0) : Offset.zero;
            for (final name in ['pause', 'stop', 'clock']) {
              expect(rects[name], plain[name]!.shift(shift),
                  reason: '$id $name');
            }
            // Begin moves down, which gives the quote more room, never less.
            for (final name in ['begin', 'summary']) {
              expect(
                  (rects[name]!.size - plain[name]!.size as Offset).distance,
                  lessThan(0.01),
                  reason: '$id $name');
              expect(rects[name]!.center.dx,
                  closeTo(plain[name]!.center.dx + shift.dx, 0.1),
                  reason: '$id $name');
              expect(rects[name]!.top, greaterThan(plain[name]!.top),
                  reason: '$id $name');
            }
            expect(rects['summary']!.top,
                greaterThanOrEqualTo(rects['begin']!.bottom + 16));
            expect(rects['summary']!.bottom,
                lessThanOrEqualTo(rects['nav']!.top));
            // Issue #195: decoration must not make a long quote wrap into
            // more lines, or hide more of it.
            expect(rects['card']!.size, plain['card']!.size, reason: id);
            double visible(Map<String, Rect> r) =>
                r['card']!.intersect(r['cardViewport']!).height;
            expect(visible(rects), greaterThanOrEqualTo(visible(plain)),
                reason: id);
          }
        }
      });
    }

    testWidgets('home matches the mock-up on a 390x844 phone',
        (tester) async {
      _setSize(tester, _phone);
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 24);
      for (final id in _decorated) {
        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        final begin = tester.getRect(_beginCircle.first);
        final ring = _ornamentRect(tester, _ring)!;
        final card = tester.getRect(find.byType(QuoteCard));
        expect(begin.center.dy, closeTo(548, 6), reason: id);
        expect((ring.center - begin.center).distance, lessThan(0.1));
        // Ilkal's towers end 8px short of the 236px drawing area.
        expect(ring.width, id == 'ilkal' ? 220 : 236, reason: id);
        expect(tester.getCenter(find.text('Countdown · 20 min')).dy,
            closeTo(710, 6),
            reason: id);
        expect(card.top, closeTo(163, 2), reason: id);
        expect(ring.top - card.bottom, greaterThan(60), reason: id);
        if (id == 'hoysala') {
          expect(_ornamentRect(tester, _frieze)!.height, 36);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    // The options panel replaces the Begin button, in the same area.
    for (final size in [_phone, ..._smallPhones]) {
      testWidgets(
          'the session options panel is where a plain palette has it at '
          '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        _setSize(tester, size);
        Future<(Rect, bool)> openPanel(String id) async {
          final appState = await start(tester, id);
          await tester.pumpWidget(_shell(appState));
          await tester.tap(find.text('Countdown · 20 min'));
          await tester.pump();
          final overflowed = tester.takeException() != null;
          expect(_ornamentRect(tester, _ring), isNull, reason: id);
          final panel = tester.getRect(find.byType(PreSessionConfig));
          final frieze = _ornamentRect(tester, _frieze);
          if (frieze != null) {
            expect(frieze.bottom,
                lessThanOrEqualTo(tester.getRect(find.byType(QuoteCard)).top));
          }
          await tester.pumpWidget(const SizedBox());
          return (panel, overflowed);
        }

        final (plain, plainOverflowed) = await openPanel('sage');
        for (final id in _decorated) {
          final (panel, overflowed) = await openPanel(id);
          expect(panel, plain.shift(Offset(id == 'ilkal' ? 12 : 0, 0)),
              reason: id);
          expect(overflowed, plainOverflowed, reason: id);
        }
      });
    }

    for (final size in [_phone, ..._smallPhones]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
            'decoration never touches text or controls at '
            '${size.width.toInt()}x${size.height.toInt()}, text x$scale',
            (tester) async {
          _setSize(tester, size);
          for (final id in _decorated) {
            for (final quote in [_shortText, _longText]) {
              final appState = await start(tester, id, quote: quote);
              await tester.pumpWidget(_shell(appState, textScale: scale));
              // The FlutterTest font is much wider than a real one, so plain
              // palettes may overflow here too. That isn't decoration's
              // doing.
              tester.takeException();

              final card = tester.getRect(find.byType(QuoteCard));
              final viewport = tester.getRect(find
                  .ancestor(
                      of: find.byType(QuoteCard),
                      matching: find.byType(SingleChildScrollView))
                  .first);
              final ring = _ornamentRect(tester, _ring);
              final frieze = _ornamentRect(tester, _frieze);
              if (ring != null) {
                expect(ring.top, greaterThanOrEqualTo(card.bottom));
                expect(
                    ring.bottom,
                    lessThanOrEqualTo(tester
                        .getRect(find.textContaining('Countdown'))
                        .top));
                expect(ring.left, greaterThanOrEqualTo(0));
                expect(ring.right, lessThanOrEqualTo(size.width));
              }
              if (frieze != null) {
                expect(frieze.top,
                    greaterThanOrEqualTo(tester.getRect(find.byType(AppBar).first).bottom));
                expect(frieze.bottom, lessThanOrEqualTo(card.top));
                expect(card.top, greaterThanOrEqualTo(viewport.top),
                    reason: 'a cut quote leaves no room for the frieze');
                if (ring != null) {
                  expect(frieze.bottom, lessThanOrEqualTo(ring.top));
                }
              }
              final edge = _ornamentRect(tester, _edge);
              if (edge != null) {
                expect(edge.right, lessThan(card.left));
                if (ring != null) {
                  expect(edge.right, lessThanOrEqualTo(ring.left));
                }
              }

              await begin(tester);
              tester.takeException();
              final timerRing = _ornamentRect(tester, _ring);
              if (timerRing != null) {
                for (final icon in [Icons.pause_rounded, Icons.stop_rounded]) {
                  final distance =
                      (tester.getCenter(find.byIcon(icon)) - timerRing.center)
                          .distance;
                  expect(distance, greaterThanOrEqualTo(timerRing.width / 2 + 28),
                      reason: '$id ring overlaps $icon');
                }
                expect(timerRing.left, greaterThanOrEqualTo(edge?.right ?? 0));
                expect(timerRing.right, lessThanOrEqualTo(size.width));
                final timerFrieze = _ornamentRect(tester, _frieze);
                if (timerFrieze != null) {
                  expect(timerFrieze.bottom, lessThanOrEqualTo(timerRing.top));
                }
              }
              if (scale == 2.0) {
                expect(timerRing, isNull,
                    reason: 'the clock no longer fits inside the ring');
              }
              await tester.pumpWidget(const SizedBox());
            }
          }
        });
      }
    }

    for (final size in _smallPhones) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
            'the opening screen fits or scrolls at '
            '${size.width.toInt()}x${size.height.toInt()}, text x$scale',
            (tester) async {
          _setSize(tester, size);
          Future<double> contentHeight(String id) async {
            await tester.pumpWidget(_app(
              id,
              SplashScreen(
                quote: _quote(_longText),
                userName: 'Padmanabhasubramanian',
                onDismiss: () {},
              ),
              textScale: scale,
            ));
            expect(tester.takeException(), isNull, reason: id);
            final position = tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position;
            return position.maxScrollExtent;
          }

          final plain = await contentHeight('sage');
          for (final id in _decorated) {
            final extent = await contentHeight(id);
            expect(extent, lessThanOrEqualTo(plain),
                reason: '$id pushes text further down than a plain palette');
            if (plain > 0) {
              final ring = _ornamentRect(tester, _ring);
              final greeting =
                  tester.getRect(find.textContaining('Padmanabha'));
              if (ring != null) {
                expect(ring.top, greaterThanOrEqualTo(greeting.bottom));
              }
            }
            await tester.dragUntilVisible(
              find.textContaining('begin'),
              find.byType(SingleChildScrollView),
              const Offset(0, -50),
            );
          }
        });
      }
    }

    testWidgets('the title fits inside the opening ring', (tester) async {
      _setSize(tester, _phone);
      for (final id in _decorated) {
        await tester.pumpWidget(_app(
            id, SplashScreen(quote: _quote(_shortText), onDismiss: () {})));
        final ring = _ornamentRect(tester, _ring)!;
        final title = tester.getRect(find.text('Citta'));
        if (id == 'rangoli') {
          expect(title.top, greaterThanOrEqualTo(ring.bottom));
        } else {
          expect((title.center - ring.center).dy.abs(), lessThan(1));
          // The title's own box is far lower than the space for the ring.
          expect(ring.shortestSide, greaterThan(200), reason: id);
        }
      }
    });
  });

  group('right-to-left', () {
    testWidgets("Ilkal's border moves to the right edge", (tester) async {
      _setSize(tester, _phone);
      for (final locale in ['ar', 'he', 'ur']) {
        await tester.pumpWidget(_app(
            'ilkal', SplashScreen(quote: _quote(_shortText), onDismiss: () {}),
            locale: Locale(locale)));
        expect(_ornamentRect(tester, _edge)!.right, _phone.width);

        final appState = await start(tester, 'ilkal');
        await tester.pumpWidget(_shell(appState, locale: Locale(locale)));
        await tester.pump();
        final edge = _ornamentRect(tester, _edge)!;
        expect(edge.right, _phone.width);
        expect(tester.getRect(find.byType(QuoteCard)).right,
            lessThan(edge.left));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets("Ilkal's border is on the left otherwise", (tester) async {
      _setSize(tester, _phone);
      await tester.pumpWidget(_app(
          'ilkal', SplashScreen(quote: _quote(_shortText), onDismiss: () {})));
      expect(_ornamentRect(tester, _edge)!.left, 0);
    });
  });

  group('switching themes on an open screen', () {
    testWidgets('keeps a running session', (tester) async {
      _setSize(tester, _phone);
      final appState = await start(tester, 'sage');
      await tester.pumpWidget(_shell(appState));
      await begin(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('19:55'), findsOneWidget);

      for (final id in [..._decorated, 'ocean']) {
        await tester.runAsync(() =>
            appState.mutateConfig((c) => c.copyWith(colorPalette: id)));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('19:55'), findsOneWidget, reason: id);
        expect(_ornamentRect(tester, _ring),
            id == 'ocean' ? isNull : isNotNull,
            reason: id);
      }
    });
  });

  // Found in code review: the decoration went away for a clock this wide, but
  // the ring stayed at its smaller, decorated size and crossed the digits.
  group('a clock too wide for the decoration gets the full-size ring', () {
    Size ringSize(WidgetTester tester) => tester.getSize(
        find.byKey(_dotTimer).evaluate().isNotEmpty
            ? find.byKey(_dotTimer)
            : find.byType(CircularProgressIndicator));

    for (final id in _decorated) {
      testWidgets(id, (tester) async {
        _setSize(tester, _phone);
        final appState = await start(tester, id, duration: 3600);
        await tester.pumpWidget(_shell(appState));
        await begin(tester);
        expect(find.text('01:00:00'), findsOneWidget);
        expect(_ornamentRect(tester, _ring), isNotNull);
        expect(ringSize(tester), const Size.square(224));

        for (final scale in [1.15, 1.3]) {
          await tester.pumpWidget(_shell(appState, textScale: scale));
          // At x1.3, FlutterTest's wide digits wrap and overflow the 240px
          // box, by the same 42px with a plain palette.
          if (scale == 1.3) tester.takeException();
          expect(_ornamentRect(tester, _ring), isNull, reason: 'x$scale');
          expect(ringSize(tester), const Size.square(240),
              reason: 'x$scale');
        }
      });
    }
  });

  group('timer states', () {
    Future<List<Color>> ringColors(WidgetTester tester) async {
      final dots = find.byKey(_dotTimer);
      if (dots.evaluate().isNotEmpty) {
        final painter = tester.widget<CustomPaint>(dots).painter as dynamic;
        return [painter.color as Color];
      }
      final arc = find.byType(CircularProgressIndicator);
      if (arc.evaluate().isNotEmpty) {
        return [
          tester.widget<CircularProgressIndicator>(arc).valueColor!.value!
        ];
      }
      return [
        for (final c in tester.widgetList<Container>(find.byType(Container)))
          if (c.decoration case final BoxDecoration d
              when d.shape == BoxShape.circle && d.border is Border)
            (d.border! as Border).top.color,
      ];
    }

    for (final mode in TimerMode.values) {
      for (final id in _decorated) {
        testWidgets('$id ${mode.name}: paused looks different from running',
            (tester) async {
          _setSize(tester, _phone);
          final appState = await start(tester, id, mode: mode);
          await tester.pumpWidget(_shell(appState));
          await begin(tester);
          expect(_ornamentRect(tester, _ring), isNotNull);
          final running = await ringColors(tester);
          await tester.tap(find.byIcon(Icons.pause_rounded));
          await tester.pump();
          await settleIo(tester);
          final paused = await ringColors(tester);
          expect(running, isNotEmpty);
          expect(paused, isNot(running));
          final l10n = lookupAppLocalizations(const Locale('en'));
          expect(find.text(l10n.timerPaused), findsOneWidget);
        });
      }
    }

    testWidgets("Rangoli's dots fill in as time passes", (tester) async {
      _setSize(tester, _phone);
      final appState = await start(tester, 'rangoli');
      await tester.pumpWidget(_shell(appState));
      await begin(tester);
      double progress() =>
          (tester.widget<CustomPaint>(find.byKey(_dotTimer)).painter as dynamic)
              .progress as double;
      expect(progress(), 0);
      await tester.pump(const Duration(seconds: 600));
      expect(progress(), closeTo(0.5, 0.01));
    });

    for (final id in _decorated) {
      testWidgets('$id does not repaint static decoration on a tick',
          (tester) async {
        _setSize(tester, _phone);
        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        await begin(tester);

        final statics = {
          for (final key in [_ring, _frieze, _edge, _headerDots])
            if (find.byKey(key).evaluate().isNotEmpty)
              tester.renderObject(find
                  .descendant(
                      of: find.byKey(key),
                      matching: find.byType(CustomPaint),
                      matchRoot: true)
                  .first),
        };
        expect(statics, isNotEmpty);
        final painted = <RenderObject>{};
        debugOnProfilePaint = painted.add;
        try {
          await tester.pump(const Duration(seconds: 1));
        } finally {
          debugOnProfilePaint = null;
        }
        expect(painted, isNotEmpty, reason: 'the clock repaints');
        expect(painted.intersection(statics), isEmpty);
      });
    }
  });

  group('accessibility', () {
    Set<String> labels(WidgetTester tester) {
      final found = <String>{};
      void visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        found.add('${data.label}|${data.value}|${data.role}');
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.binding.renderViews.first.owner!.semanticsOwner!
          .rootSemanticsNode!);
      return found;
    }

    testWidgets('screen readers hear the same as with a plain palette',
        (tester) async {
      final handle = tester.ensureSemantics();
      _setSize(tester, _phone);

      Future<List<Set<String>>> read(String id) async {
        final result = <Set<String>>[];
        await tester.pumpWidget(_app(
            id, SplashScreen(quote: _quote(_shortText), onDismiss: () {})));
        result.add(labels(tester));
        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        result.add(labels(tester));
        await begin(tester);
        await tester.pump(const Duration(seconds: 120));
        result.add(labels(tester));
        await tester.pumpWidget(const SizedBox());
        return result;
      }

      final plain = await read('sage');
      expect(plain.last.where((l) => l.contains('|10|')), isNotEmpty,
          reason: 'the timer progress is announced');
      for (final id in _decorated) {
        expect(await read(id), plain, reason: id);
      }
      handle.dispose();
    });

    testWidgets('decoration does not take taps', (tester) async {
      _setSize(tester, _phone);
      for (final id in _decorated) {
        var dismissed = 0;
        await tester.pumpWidget(_app(
            id,
            SplashScreen(
                quote: _quote(_shortText), onDismiss: () => dismissed++)));
        await tester.tapAt(_ornamentRect(tester, _ring)!.topCenter +
            const Offset(0, 4));
        await tester.tapAt(const Offset(4, 400));
        expect(dismissed, 2, reason: id);

        final appState = await start(tester, id);
        await tester.pumpWidget(_shell(appState));
        // Just outside the button, on the decoration.
        await tester.tapAt(_ornamentRect(tester, _ring)!.topCenter +
            const Offset(0, 4));
        await tester.pump();
        expect(find.text('Begin'), findsOneWidget, reason: id);
        await begin(tester);
        expect(find.text('20:00'), findsOneWidget, reason: id);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('status bar icons', () {
    testWidgets("are light over Rangoli's red and dark again after it",
        (tester) async {
      _setSize(tester, _phone);
      await tester.pumpWidget(_app('rangoli',
          SplashScreen(quote: _quote(_shortText), onDismiss: () {})));
      expect(SystemChrome.latestStyle?.statusBarIconBrightness,
          Brightness.light);

      final appState = await start(tester, 'rangoli');
      await tester.pumpWidget(_shell(appState));
      await tester.pump();
      expect(SystemChrome.latestStyle?.statusBarIconBrightness,
          Brightness.light);

      // The completion screen has no app bar of its own to reset them.
      await begin(tester);
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settleIo(tester);
      expect(find.byType(SessionCompleteScreen), findsOneWidget);
      expect(
          SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  // Issue #221: in landscape the stacked timer and controls are taller than
  // the body, which pushed Pause and Stop off the bottom of the screen.
  group('session controls on screen (issue #221)', () {
    for (final size in _landscapePhones) {
      for (final id in ['sage', ..._decorated]) {
        testWidgets('$id at $size shows the timer, Pause and Stop',
            (tester) async {
          _setLandscape(tester, size);
          final appState = await start(tester, id);
          await tester.pumpWidget(_shell(appState));
          await tester.pump();
          await begin(tester);
          expect(tester.takeException(), isNull);
          expect(find.text('20:00'), findsOneWidget);
          _expectSessionVisible(
              tester, [Icons.pause_rounded, Icons.stop_rounded],
              reason: id);
          // The outer ring follows a timer below the quote area, not one
          // beside the controls, so the short layout leaves it out.
          expect(_ornamentRect(tester, _ring), isNull, reason: id);
        });
      }
    }

    testWidgets('a stopwatch session fits too', (tester) async {
      _setLandscape(tester, const Size(640, 360));
      final appState = await start(tester, 'sage', mode: TimerMode.stopwatch);
      await tester.pumpWidget(_shell(appState));
      await tester.pump();
      await begin(tester);
      expect(tester.takeException(), isNull);
      _expectSessionVisible(tester, [Icons.pause_rounded, Icons.stop_rounded]);
    });

    testWidgets('fits at a larger text size', (tester) async {
      _setLandscape(tester, const Size(800, 360));
      final appState = await start(tester, 'sage');
      await tester.pumpWidget(_shell(appState, textScale: 1.3));
      await tester.pump();
      await begin(tester);
      expect(tester.takeException(), isNull);
      _expectSessionVisible(tester, [Icons.pause_rounded, Icons.stop_rounded]);
    });

    testWidgets('Pause, Resume and Stop work', (tester) async {
      _setLandscape(tester, const Size(800, 360));
      final appState = await start(tester, 'sage');
      await tester.pumpWidget(_shell(appState));
      await tester.pump();
      await begin(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('19:55'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await tester.pump();
      await settleIo(tester);
      expect(tester.takeException(), isNull);
      _expectSessionVisible(
          tester, [Icons.play_arrow_rounded, Icons.stop_rounded]);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('19:55'), findsOneWidget, reason: 'paused');

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pump();
      await settleIo(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('19:50'), findsOneWidget, reason: 'resumed');

      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settleIo(tester);
      expect(find.byType(SessionCompleteScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await settleIo(tester);
    });

    testWidgets('portrait keeps the controls in a row below the timer',
        (tester) async {
      _setSize(tester, _phone);
      final appState = await start(tester, 'sage');
      await tester.pumpWidget(_shell(appState));
      await tester.pump();
      await begin(tester);
      final timer = tester.getRect(find.byType(TimerDisplay));
      final controls = tester.getRect(find.byType(TimerControls));
      final pause = _controlRect(tester, Icons.pause_rounded);
      final stop = _controlRect(tester, Icons.stop_rounded);
      expect(timer.size, const Size(240, 240));
      expect(controls.top, timer.bottom + 40);
      expect(pause.center.dy, stop.center.dy);
      expect(stop.left - pause.right, 32);
      expect(controls.center.dx, closeTo(timer.center.dx, 0.01));
      expect(timer.center.dx, closeTo(_phone.width / 2, 0.01));
    });
  });
}
