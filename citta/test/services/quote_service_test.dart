import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:citta/models/quote_model.dart';
import 'package:citta/models/config_model.dart';
import 'package:citta/models/session_model.dart';
import 'package:citta/services/storage_service.dart';
import 'package:citta/services/quote_service.dart';

import '../support/fake_quotes_bundle.dart';

// ---------------------------------------------------------------------------
// Fake StorageService
// ---------------------------------------------------------------------------

class FakeStorageService extends StorageService {
  List<QuoteModel> _quotes = [];
  List<QuoteModel>? savedQuotes; // last value passed to saveUserQuotes
  int saveUserQuotesCallCount = 0;

  void seedQuotes(List<QuoteModel> quotes) {
    _quotes = List.of(quotes);
  }

  @override
  Future<List<QuoteModel>> loadUserQuotes() async => List.of(_quotes);

  @override
  Future<void> saveUserQuotes(List<QuoteModel> quotes) async {
    _quotes = List.of(quotes);
    savedQuotes = List.of(quotes);
    saveUserQuotesCallCount++;
  }

  // Unused by QuoteService — provide no-op stubs to satisfy the class.
  @override
  Future<ConfigModel> loadConfig() async => ConfigModel();
  @override
  Future<void> saveConfig(ConfigModel config) async {}
  @override
  Future<List<SessionModel>> loadSessions() async => [];
  @override
  Future<void> saveSessions(List<SessionModel> sessions) async {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

QuoteModel _makeQuote(String id, {String source = 'personal'}) => QuoteModel(
      id: id,
      source: source,
      reference: '1.1',
      originalText: 'text',
      translation: 'translation',
      userAdded: true,
    );

/// A settable clock for QuoteService's `clock:` parameter (issue #224).
class _FakeClock {
  DateTime now = DateTime(2026, 3, 1, 9);
  DateTime call() => now;
}

/// Collects the source of every quote selected across [picks] consecutive
/// days (moving [clock] forward one day at a time), including the initial
/// selection.
Set<String> _selectedSources(QuoteService service, _FakeClock clock,
    {int picks = 60}) {
  final sources = <String>{service.todayQuote!.source};
  final start = clock.now;
  for (var i = 1; i <= picks; i++) {
    clock.now = DateTime(start.year, start.month, start.day + i, start.hour);
    service.updateForToday();
    sources.add(service.todayQuote!.source);
  }
  return sources;
}

List<QuoteModel> _makeQuotes(int count) =>
    List.generate(count, (i) => _makeQuote('q${i + 1}'));

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  late FakeStorageService storage;
  late QuoteService service;
  late _FakeClock clock;

  setUp(() {
    storage = FakeStorageService();
    clock = _FakeClock();
    service = QuoteService(storage, clock: clock.call);
  });

  // -------------------------------------------------------------------------
  // initialize()
  // -------------------------------------------------------------------------

  group('initialize()', () {
    test('1. loads user quotes from storage on init', () async {
      storage.seedQuotes([_makeQuote('q1'), _makeQuote('q2')]);

      await service.initialize();

      expect(service.userQuotes.length, 2);
      expect(service.userQuotes.map((q) => q.id).toList(), ['q1', 'q2']);
    });

    test('2. sets todayQuote to null when no quotes exist', () async {
      // storage is empty and no bundled quotes are loaded in unit test env
      await service.initialize();

      expect(service.todayQuote, isNull);
    });

    test('3. sets todayQuote to a valid quote when user quotes exist', () async {
      storage.seedQuotes([_makeQuote('q1')]);

      await service.initialize();

      expect(service.todayQuote, isNotNull);
      expect(service.todayQuote!.id, 'q1');
    });
  });

  // -------------------------------------------------------------------------
  // allQuotes getter
  // -------------------------------------------------------------------------

  group('allQuotes getter', () {
    test('4. returns only user quotes when bundled quotes are empty', () async {
      storage.seedQuotes([_makeQuote('q1'), _makeQuote('q2')]);
      await service.initialize();

      expect(service.allQuotes.map((q) => q.id).toList(), ['q1', 'q2']);
    });

    test('5. returns empty list when both sources are empty', () async {
      await service.initialize();

      expect(service.allQuotes, isEmpty);
    });

    test('6. includes newly added user quote in allQuotes', () async {
      await service.initialize();
      await service.addUserQuote(_makeQuote('q-new'));

      expect(service.allQuotes.any((q) => q.id == 'q-new'), isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // One quote per local calendar day (issue #224)
  // -------------------------------------------------------------------------

  group('daily quote (issue #224)', () {
    test('the same day gives the same quote across restarts', () async {
      storage.seedQuotes(_makeQuotes(30));
      await service.initialize();
      final first = service.todayQuote!.id;

      for (final hour in [0, 8, 13, 23]) {
        clock.now = DateTime(2026, 3, 1, hour, 59);
        final restarted = QuoteService(storage, clock: clock.call);
        await restarted.initialize();
        expect(restarted.todayQuote!.id, first,
            reason: 'a restart at $hour:59 on the same day must show the '
                'same quote');
      }
    });

    test('the quote changes from day to day and spreads over the pool',
        () async {
      storage.seedQuotes(_makeQuotes(69));
      final counts = <String, int>{};
      var changes = 0;
      String? previous;
      for (var day = 0; day < 365; day++) {
        clock.now = DateTime(2026, 1, 1 + day, 9);
        final restarted = QuoteService(storage, clock: clock.call);
        await restarted.initialize();
        final id = restarted.todayQuote!.id;
        counts[id] = (counts[id] ?? 0) + 1;
        if (previous != null && id != previous) changes++;
        previous = id;
      }

      expect(counts.length, greaterThanOrEqualTo(40),
          reason: 'a year of days should show most of the pool');
      expect(counts.values.reduce((a, b) => a > b ? a : b),
          lessThanOrEqualTo(15),
          reason: 'no quote should dominate the year');
      expect(changes, greaterThan(300));
    });

    test('the pick depends only on the local calendar date', () {
      // US DST starts on 2026-03-08 and ends on 2026-11-01: the day key must
      // not drift with 23- or 25-hour days or with the time of day.
      for (final day in [
        DateTime(2026, 3, 7), DateTime(2026, 3, 8), DateTime(2026, 3, 9),
        DateTime(2026, 11, 1), DateTime(2026, 11, 2),
      ]) {
        expect(QuoteService.calendarDay(day),
            DateTime.utc(day.year, day.month, day.day));
        expect(
            QuoteService.calendarDay(
                DateTime(day.year, day.month, day.day, 23, 59, 59)),
            DateTime.utc(day.year, day.month, day.day));
      }
    });

    test('dailyScore is stable and differs between days and ids', () {
      final d1 = DateTime.utc(2026, 3, 1);
      final d2 = DateTime.utc(2026, 3, 2);
      expect(QuoteService.dailyScore(d1, 'a'), QuoteService.dailyScore(d1, 'a'));
      expect(QuoteService.dailyScore(d1, 'a'),
          isNot(QuoteService.dailyScore(d2, 'a')));
      expect(QuoteService.dailyScore(d1, 'a'),
          isNot(QuoteService.dailyScore(d1, 'b')));
    });

    test('adding a quote that does not win today keeps today\'s quote',
        () async {
      storage.seedQuotes(_makeQuotes(10));
      await service.initialize();
      final shown = service.todayQuote!;
      final today = QuoteService.calendarDay(clock.now);
      final loserId = List.generate(100, (i) => 'new$i').firstWhere((id) =>
          QuoteService.dailyScore(today, id) >
          QuoteService.dailyScore(today, shown.id));

      await service.addUserQuote(_makeQuote(loserId));

      expect(service.todayQuote, shown);
    });

    test('adding a quote that wins today shows it, as a restart would',
        () async {
      storage.seedQuotes(_makeQuotes(10));
      await service.initialize();
      final shown = service.todayQuote!;
      final today = QuoteService.calendarDay(clock.now);
      final winnerId = List.generate(1000, (i) => 'new$i').firstWhere((id) =>
          QuoteService.dailyScore(today, id) <
          QuoteService.dailyScore(today, shown.id));

      await service.addUserQuote(_makeQuote(winnerId));

      expect(service.todayQuote!.id, winnerId);
      final restarted = QuoteService(storage, clock: clock.call);
      await restarted.initialize();
      expect(restarted.todayQuote!.id, winnerId);
    });

    test('removing today\'s quote shows what a restart would show', () async {
      storage.seedQuotes(_makeQuotes(10));
      await service.initialize();
      final shown = service.todayQuote!.id;

      await service.removeUserQuote(shown);

      final restarted = QuoteService(storage, clock: clock.call);
      await restarted.initialize();
      expect(service.todayQuote!.id, isNot(shown));
      expect(service.todayQuote!.id, restarted.todayQuote!.id);
    });

    test('updateForToday keeps the quote on the same day', () async {
      storage.seedQuotes(_makeQuotes(20));
      await service.initialize();
      final shown = service.todayQuote;

      clock.now = DateTime(2026, 3, 1, 23, 59);

      expect(service.updateForToday(), isFalse);
      expect(service.todayQuote, same(shown));
    });

    test('updateForToday picks the next day\'s quote after midnight',
        () async {
      storage.seedQuotes(_makeQuotes(20));
      await service.initialize();

      // Find a following day whose quote differs from today's.
      var day = 2;
      String nextId;
      while (true) {
        clock.now = DateTime(2026, 3, day, 0, 1);
        final fresh = QuoteService(storage, clock: clock.call);
        await fresh.initialize();
        nextId = fresh.todayQuote!.id;
        if (nextId != service.todayQuote!.id) break;
        day++;
      }

      expect(service.updateForToday(), isTrue);
      expect(service.todayQuote!.id, nextId);
    });

    test('a single eligible quote is shown every day', () async {
      storage.seedQuotes([_makeQuote('only')]);
      await service.initialize();

      for (var i = 0; i < 5; i++) {
        clock.now = DateTime(2026, 3, 2 + i, 9);
        service.updateForToday();
        expect(service.todayQuote!.id, 'only');
      }
    });
  });

  // -------------------------------------------------------------------------
  // Source filtering (issue #139)
  // -------------------------------------------------------------------------

  group('quote source filtering', () {
    late QuoteService bundledService;

    setUp(() {
      bundledService = QuoteService(storage,
          bundle: FakeQuotesBundle.allDefaultSources(), clock: clock.call);
    });

    test('with the default sources, quotes from every bundled source are eligible',
        () async {
      await bundledService.initialize();

      expect(bundledService.eligibleQuotes.length, defaultSourcesPool().length);
      expect(_selectedSources(bundledService, clock, picks: 200),
          ConfigModel.defaultQuoteSources.toSet());
    });

    test('only bundled quotes from enabled sources are selected', () async {
      await bundledService
          .initialize(enabledSources: ['ramayana', 'yoga_sutras']);

      expect(bundledService.eligibleQuotes.map((q) => q.source).toSet(),
          {'ramayana', 'yoga_sutras'});
      expect(_selectedSources(bundledService, clock), {'ramayana', 'yoga_sutras'});
    });

    test('user-added quotes are always eligible, whatever their source',
        () async {
      storage.seedQuotes([_makeQuote('mine', source: 'personal')]);

      await bundledService.initialize(enabledSources: ['ramayana']);

      expect(bundledService.eligibleQuotes.map((q) => q.id),
          containsAll(['mine', 'ramayana-0', 'ramayana-1']));
      expect(bundledService.eligibleQuotes.length, 3);
      expect(_selectedSources(bundledService, clock), {'ramayana', 'personal'});
    });

    test('user-added quotes stay eligible when no sources are enabled',
        () async {
      storage.seedQuotes([_makeQuote('mine', source: 'personal')]);

      await bundledService.initialize(enabledSources: []);

      expect(bundledService.eligibleQuotes.map((q) => q.id), ['mine']);
      expect(_selectedSources(bundledService, clock), {'personal'});
    });

    test('falls back to all quotes when the filter leaves nothing', () async {
      await bundledService.initialize(enabledSources: ['not_a_source']);

      expect(bundledService.todayQuote, isNotNull,
          reason: 'an empty filtered pool must not blank the quote card');
      expect(bundledService.eligibleQuotes.length, defaultSourcesPool().length);
    });

    test('todayQuote stays null when there are no quotes at all', () async {
      await service.initialize(enabledSources: ['ramayana']);

      expect(service.todayQuote, isNull);
    });

    test('setEnabledSources reselects when the current quote is disabled',
        () async {
      await bundledService.initialize(enabledSources: ['ramayana']);
      expect(bundledService.todayQuote!.source, 'ramayana');

      bundledService.setEnabledSources(['mahabharata']);

      expect(bundledService.enabledSources, ['mahabharata']);
      expect(bundledService.todayQuote!.source, 'mahabharata');
      expect(_selectedSources(bundledService, clock), {'mahabharata'});
    });

    test('setEnabledSources keeps the current quote when narrowing the filter '
        'leaves it eligible', () async {
      await bundledService.initialize();
      final current = bundledService.todayQuote!;

      bundledService.setEnabledSources([current.source]);

      expect(bundledService.todayQuote, current);
    });

    test('setEnabledSources widening the filter shows what a restart with '
        'that filter would show', () async {
      await bundledService.initialize(enabledSources: ['ramayana']);

      bundledService.setEnabledSources(['ramayana', 'mahabharata']);

      final restarted = QuoteService(storage,
          bundle: FakeQuotesBundle.allDefaultSources(), clock: clock.call);
      await restarted.initialize(enabledSources: ['ramayana', 'mahabharata']);
      expect(bundledService.todayQuote, restarted.todayQuote);
    });

    test('reloadUserQuotes reselects when the shown user quote was removed',
        () async {
      storage.seedQuotes([_makeQuote('mine', source: 'personal')]);
      await service.initialize();
      expect(service.todayQuote!.id, 'mine');

      storage.seedQuotes([_makeQuote('replacement', source: 'personal')]);
      await service.reloadUserQuotes();

      expect(service.todayQuote!.id, 'replacement',
          reason: 'todayQuote must not keep pointing at a quote that no '
              'longer exists after a reload');
    });

    test('reloadUserQuotes shows what a restart with the new quotes would show',
        () async {
      await bundledService.initialize(enabledSources: ['ramayana']);

      storage.seedQuotes([_makeQuote('new', source: 'personal')]);
      await bundledService.reloadUserQuotes();

      final restarted = QuoteService(storage,
          bundle: FakeQuotesBundle.allDefaultSources(), clock: clock.call);
      await restarted.initialize(enabledSources: ['ramayana']);
      expect(bundledService.todayQuote, restarted.todayQuote);
    });

    test('removing the shown user quote picks another quote', () async {
      storage.seedQuotes([_makeQuote('a'), _makeQuote('b')]);
      await service.initialize();
      final shown = service.todayQuote!.id;

      await service.removeUserQuote(shown);

      expect(service.todayQuote, isNotNull);
      expect(service.todayQuote!.id, isNot(shown));
    });

    test('adding a user quote while the empty-filter fallback is active '
        'switches to the now-eligible user quote', () async {
      await bundledService.initialize(enabledSources: []);
      expect(bundledService.todayQuote!.userAdded, isFalse,
          reason: 'fallback shows a bundled quote');

      await bundledService.addUserQuote(_makeQuote('mine'));

      expect(bundledService.todayQuote!.id, 'mine');
    });

    test('reloadUserQuotes(enabledSources:) applies the sources and reloads '
        'in one step', () async {
      storage.seedQuotes([_makeQuote('mine')]);
      await bundledService.initialize(enabledSources: []);
      expect(bundledService.todayQuote!.id, 'mine');

      storage.seedQuotes([]);
      await bundledService.reloadUserQuotes(enabledSources: ['mahabharata']);

      expect(bundledService.enabledSources, ['mahabharata']);
      expect(bundledService.todayQuote!.source, 'mahabharata');
    });

    test('allQuotes is not filtered by source', () async {
      await bundledService.initialize(enabledSources: ['ramayana']);

      expect(bundledService.allQuotes.length, defaultSourcesPool().length);
    });
  });

  // -------------------------------------------------------------------------
  // addUserQuote()
  // -------------------------------------------------------------------------

  group('addUserQuote()', () {
    test('14. adds quote to userQuotes', () async {
      await service.initialize();
      await service.addUserQuote(_makeQuote('q1'));

      expect(service.userQuotes.length, 1);
      expect(service.userQuotes.first.id, 'q1');
    });

    test('15. persists the quote via StorageService.saveUserQuotes', () async {
      await service.initialize();
      await service.addUserQuote(_makeQuote('q1'));

      expect(storage.saveUserQuotesCallCount, 1);
      expect(storage.savedQuotes!.map((q) => q.id), contains('q1'));
    });

    test('16. adding multiple quotes accumulates them all', () async {
      await service.initialize();
      await service.addUserQuote(_makeQuote('q1'));
      await service.addUserQuote(_makeQuote('q2'));
      await service.addUserQuote(_makeQuote('q3'));

      expect(service.userQuotes.length, 3);
      expect(service.userQuotes.map((q) => q.id).toList(), ['q1', 'q2', 'q3']);
    });

    test('17. allQuotes includes newly added user quote', () async {
      await service.initialize();
      await service.addUserQuote(_makeQuote('q-new'));

      expect(service.allQuotes.any((q) => q.id == 'q-new'), isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // removeUserQuote()
  // -------------------------------------------------------------------------

  group('removeUserQuote()', () {
    test('18. removes quote by ID from userQuotes', () async {
      storage.seedQuotes([_makeQuote('q1'), _makeQuote('q2')]);
      await service.initialize();

      await service.removeUserQuote('q1');

      expect(service.userQuotes.length, 1);
      expect(service.userQuotes.first.id, 'q2');
    });

    test('19. persists updated list via StorageService.saveUserQuotes',
        () async {
      storage.seedQuotes([_makeQuote('q1'), _makeQuote('q2')]);
      await service.initialize();

      await service.removeUserQuote('q1');

      expect(storage.savedQuotes!.map((q) => q.id).toList(), ['q2']);
    });

    test('20. does nothing when removing a non-existent ID', () async {
      storage.seedQuotes([_makeQuote('q1')]);
      await service.initialize();

      await service.removeUserQuote('non-existent');

      expect(service.userQuotes.length, 1);
      expect(service.userQuotes.first.id, 'q1');
    });

    test('21. removing one quote leaves the others intact', () async {
      storage.seedQuotes(
          [_makeQuote('q1'), _makeQuote('q2'), _makeQuote('q3')]);
      await service.initialize();

      await service.removeUserQuote('q2');

      expect(service.userQuotes.map((q) => q.id).toList(), ['q1', 'q3']);
    });
  });

  // -------------------------------------------------------------------------
  // reloadUserQuotes()
  // -------------------------------------------------------------------------

  group('reloadUserQuotes()', () {
    test('22. reloads quotes from StorageService', () async {
      storage.seedQuotes([_makeQuote('q1')]);
      await service.initialize();

      // Simulate an external change to storage.
      storage.seedQuotes([_makeQuote('q1'), _makeQuote('q2')]);
      await service.reloadUserQuotes();

      expect(service.userQuotes.length, 2);
      expect(service.userQuotes.map((q) => q.id).toList(), ['q1', 'q2']);
    });

    test('23. replaces in-memory quotes with freshly loaded ones', () async {
      await service.initialize();
      // Seed storage directly without going through addUserQuote.
      storage.seedQuotes([_makeQuote('q-from-storage')]);

      await service.reloadUserQuotes();

      expect(service.userQuotes.length, 1);
      expect(service.userQuotes.first.id, 'q-from-storage');
    });
  });

  // -------------------------------------------------------------------------
  // addUserQuote() vs. a concurrent import
  // -------------------------------------------------------------------------
  //
  // These use a real, disk-backed StorageService (not FakeStorageService)
  // since they need addUserQuote and StorageService.importValidated to share
  // the same write lock.

  group('addUserQuote() vs. a concurrent import', () {
    late Directory tmpDir;
    late StorageService realStorage;
    late QuoteService realService;

    setUp(() async {
      tmpDir = Directory.systemTemp.createTempSync('citta_quote_service_test_');
      realStorage = StorageService.withBasePath(tmpDir.path);
      realService = QuoteService(realStorage);
      await realService.initialize();
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    test(
        'a quote added while a replace-all import is in flight is applied on top of the imported quotes, not dropped',
        () async {
      final importContent = jsonEncode({
        'version': 1,
        'config': ConfigModel().toJson(),
        'sessions': [],
        'userQuotes': [
          _makeQuote('imported1').toJson(),
          _makeQuote('imported2').toJson(),
        ],
      });

      // Submitted synchronously back-to-back so addUserQuote's write is
      // queued behind the import via StorageService's shared lock.
      final importFuture =
          realStorage.importValidated(importContent, replaceAll: true);
      final addFuture = realService.addUserQuote(_makeQuote('concurrent'));

      await Future.wait([importFuture, addFuture]);

      final ids = realService.userQuotes.map((q) => q.id).toSet();
      expect(ids, {'imported1', 'imported2', 'concurrent'},
          reason: 'addUserQuote must read the post-import quotes before '
              'appending, not overwrite them with a save computed from a '
              'pre-import snapshot');
    });
  });
}
