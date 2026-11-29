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

/// Collects the source of every quote selected across [picks] refreshes,
/// including the initial selection.
Set<String> _selectedSources(QuoteService service, {int picks = 60}) {
  final sources = <String>{service.todayQuote!.source};
  for (var i = 0; i < picks; i++) {
    service.refreshQuote();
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

  setUp(() {
    storage = FakeStorageService();
    service = QuoteService(storage);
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
  // refreshQuote() and recent history
  // -------------------------------------------------------------------------

  group('refreshQuote() and recent history', () {
    test('10. refreshQuote() changes todayQuote when pool has multiple quotes',
        () async {
      // With 20 quotes the probability of picking the same one 50 times in a
      // row is astronomically small, so this is effectively deterministic.
      storage.seedQuotes(_makeQuotes(20));
      await service.initialize();
      final first = service.todayQuote!.id;

      String? different;
      for (var i = 0; i < 50; i++) {
        service.refreshQuote();
        if (service.todayQuote!.id != first) {
          different = service.todayQuote!.id;
          break;
        }
      }

      expect(different, isNotNull,
          reason: 'Expected at least one refresh to pick a different quote');
    });

    test('11. avoids recently shown quotes when candidates are available',
        () async {
      // With 5 quotes, 5 refreshes should spread across all of them since each
      // pick is excluded from the next selection.
      storage.seedQuotes(_makeQuotes(5));
      await service.initialize();

      final seenIds = <String>{service.todayQuote!.id};
      for (var i = 0; i < 4; i++) {
        service.refreshQuote();
        seenIds.add(service.todayQuote!.id);
      }

      expect(seenIds.length, greaterThan(1));
    });

    test('12. falls back to full pool when all quotes are in recent history',
        () async {
      // Only 2 quotes — both enter recent history quickly, so the service must
      // fall back to the full pool and still return a non-null quote.
      storage.seedQuotes(_makeQuotes(2));
      await service.initialize();

      for (var i = 0; i < 15; i++) {
        service.refreshQuote();
        expect(service.todayQuote, isNotNull);
      }
    });

    test('13. recent history is capped at 10 entries', () async {
      // With 11 quotes and a history cap of 10, after 11 selections the oldest
      // entry is evicted and becomes eligible again — meaning IDs must repeat
      // within any 30-pick window.
      storage.seedQuotes(_makeQuotes(11));
      await service.initialize();

      final ids = <String>[];
      for (var i = 0; i < 30; i++) {
        service.refreshQuote();
        ids.add(service.todayQuote!.id);
      }

      // If the cap were absent, all 11 IDs would eventually be exhausted and
      // the same quote would repeat only from the fallback. With the cap,
      // repeats are guaranteed well within 30 picks.
      expect(ids.toSet().length, lessThan(ids.length));
    });
  });


  // -------------------------------------------------------------------------
  // Source filtering (issue #139)
  // -------------------------------------------------------------------------

  group('quote source filtering', () {
    late QuoteService bundledService;

    setUp(() {
      bundledService =
          QuoteService(storage, bundle: FakeQuotesBundle.allDefaultSources());
    });

    test('with the default sources, quotes from every bundled source are eligible',
        () async {
      await bundledService.initialize();

      expect(bundledService.eligibleQuotes.length, defaultSourcesPool().length);
      expect(_selectedSources(bundledService, picks: 200),
          ConfigModel.defaultQuoteSources.toSet());
    });

    test('only bundled quotes from enabled sources are selected', () async {
      await bundledService
          .initialize(enabledSources: ['ramayana', 'yoga_sutras']);

      expect(bundledService.eligibleQuotes.map((q) => q.source).toSet(),
          {'ramayana', 'yoga_sutras'});
      expect(_selectedSources(bundledService), {'ramayana', 'yoga_sutras'});
    });

    test('user-added quotes are always eligible, whatever their source',
        () async {
      storage.seedQuotes([_makeQuote('mine', source: 'personal')]);

      await bundledService.initialize(enabledSources: ['ramayana']);

      expect(bundledService.eligibleQuotes.map((q) => q.id),
          containsAll(['mine', 'ramayana-0', 'ramayana-1']));
      expect(bundledService.eligibleQuotes.length, 3);
      expect(_selectedSources(bundledService), {'ramayana', 'personal'});
    });

    test('user-added quotes stay eligible when no sources are enabled',
        () async {
      storage.seedQuotes([_makeQuote('mine', source: 'personal')]);

      await bundledService.initialize(enabledSources: []);

      expect(bundledService.eligibleQuotes.map((q) => q.id), ['mine']);
      expect(_selectedSources(bundledService), {'personal'});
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
      expect(_selectedSources(bundledService), {'mahabharata'});
    });

    test('setEnabledSources keeps the current quote when it is still eligible',
        () async {
      await bundledService.initialize(enabledSources: ['ramayana']);
      final current = bundledService.todayQuote;

      bundledService.setEnabledSources(['ramayana', 'mahabharata']);

      expect(bundledService.todayQuote, same(current));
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

    test('reloadUserQuotes keeps the current quote when it is still eligible',
        () async {
      await bundledService.initialize(enabledSources: ['ramayana']);
      final current = bundledService.todayQuote;

      storage.seedQuotes([_makeQuote('new', source: 'personal')]);
      await bundledService.reloadUserQuotes();

      expect(bundledService.todayQuote, same(current));
    });

    test('refresh never repeats the shown quote once a small pool is exhausted',
        () async {
      // Two eligible quotes and a 10-entry history: after two picks every
      // candidate is "recent", which used to fall back to the whole pool
      // (current quote included) and repeat half the time.
      await bundledService.initialize(enabledSources: ['ramayana']);

      for (var i = 0; i < 50; i++) {
        final before = bundledService.todayQuote!.id;
        bundledService.refreshQuote();
        expect(bundledService.todayQuote!.id, isNot(before),
            reason: 'refresh #$i must show a different quote');
      }
    });

    test('a single eligible quote is still shown on every refresh', () async {
      storage.seedQuotes([_makeQuote('only')]);
      await service.initialize();

      for (var i = 0; i < 5; i++) {
        service.refreshQuote();
        expect(service.todayQuote!.id, 'only');
      }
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
