import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/config_model.dart';
import '../models/quote_model.dart';
import 'storage_service.dart';

class QuoteService {
  final StorageService _storageService;
  final AssetBundle _bundle;
  List<QuoteModel> _bundledQuotes = [];
  // Bundled quote sources enabled via ConfigModel.quoteSources (issue #139).
  // User-added quotes are never filtered by this.
  List<String> _enabledSources = ConfigModel.defaultQuoteSources;
  List<QuoteModel> _userQuotes = [];
  QuoteModel? _todayQuote;
  // The local calendar day [_todayQuote] was picked for (issue #224).
  DateTime? _todayQuoteDay;
  final DateTime Function() _clock;

  /// [bundle] defaults to [rootBundle]; tests pass their own to control the
  /// bundled quote pool. [clock] defaults to [DateTime.now]; tests pass their
  /// own to control which day it is.
  QuoteService(this._storageService,
      {AssetBundle? bundle, DateTime Function()? clock})
      : _bundle = bundle ?? rootBundle,
        _clock = clock ?? DateTime.now;

  QuoteModel? get todayQuote => _todayQuote;
  List<QuoteModel> get userQuotes => List.unmodifiable(_userQuotes);
  List<QuoteModel> get allQuotes => [..._bundledQuotes, ..._userQuotes];
  List<String> get enabledSources => _enabledSources;

  /// The quotes [todayQuote] is picked from: bundled quotes whose source is
  /// enabled, plus every user-added quote. Falls back to [allQuotes] when
  /// that leaves nothing (e.g. every source disabled, or only ids that match
  /// no bundled source), so the quote card isn't blanked by the filter.
  List<QuoteModel> get eligibleQuotes {
    final filtered = [
      ..._bundledQuotes.where((q) => _enabledSources.contains(q.source)),
      ..._userQuotes,
    ];
    return filtered.isNotEmpty ? filtered : allQuotes;
  }

  /// Loads quotes and picks [todayQuote]. [enabledSources] is the config's
  /// `quoteSources`; when omitted, all default sources are enabled.
  Future<void> initialize({List<String>? enabledSources}) async {
    if (enabledSources != null) {
      _enabledSources = List.unmodifiable(enabledSources);
    }
    await _loadBundledQuotes();
    await _loadUserQuotes();
    _selectTodayQuote();
  }

  Future<void> _loadBundledQuotes() async {
    try {
      final jsonString =
          await _bundle.loadString('assets/data/quotes.json');
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      _bundledQuotes = (json['quotes'] as List<dynamic>)
          .map((e) => QuoteModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _bundledQuotes = [];
    }
  }

  Future<void> _loadUserQuotes() async {
    _userQuotes = await _storageService.loadUserQuotes();
  }

  /// The local calendar day of [time], as a UTC midnight so DST shifts
  /// can't move it (the same day key as StatsService, issue #219).
  static DateTime calendarDay(DateTime time) {
    final local = time.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  /// A fixed 32-bit score of quote [id] on calendar [day]. The day's quote
  /// is the eligible quote with the lowest score ("rendezvous hashing"), so
  /// it stays the same all day and across restarts, and adding or removing
  /// other quotes changes it only when the change involves the winner
  /// (issue #224). FNV-1a, then murmur3's fmix32 so neighbouring days aren't
  /// correlated; [String.hashCode] isn't guaranteed stable between runs.
  @visibleForTesting
  static int dailyScore(DateTime day, String id) {
    final y = day.year.toString().padLeft(4, '0');
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    var h = 0x811c9dc5;
    for (final byte in utf8.encode('$y-$m-$d|$id')) {
      h = ((h ^ byte) * 0x01000193) & 0xffffffff;
    }
    h ^= h >> 16;
    h = (h * 0x85ebca6b) & 0xffffffff;
    h ^= h >> 13;
    h = (h * 0xc2b2ae35) & 0xffffffff;
    h ^= h >> 16;
    return h;
  }

  /// The quote that would be shown at [time] with the current pool.
  @visibleForTesting
  QuoteModel? pickFor(DateTime time) => _pick(calendarDay(time));

  QuoteModel? _pick(DateTime day) {
    QuoteModel? best;
    var bestScore = 0;
    for (final quote in eligibleQuotes) {
      final score = dailyScore(day, quote.id);
      // Ties (practically never) go to the smaller id, so the pick doesn't
      // depend on the pool's order.
      if (best == null ||
          score < bestScore ||
          (score == bestScore && quote.id.compareTo(best.id) < 0)) {
        best = quote;
        bestScore = score;
      }
    }
    return best;
  }

  void _selectTodayQuote() {
    final day = calendarDay(_clock());
    _todayQuoteDay = day;
    final pick = _pick(day);
    // Keep the same instance when the pick is unchanged, so listeners
    // comparing by identity don't see a change.
    if (pick != _todayQuote) _todayQuote = pick;
  }

  /// Re-picks [todayQuote] if the local day has changed since it was picked
  /// (e.g. the app was resumed after midnight). Returns whether
  /// [todayQuote] changed.
  bool updateForToday() {
    if (_todayQuoteDay == calendarDay(_clock())) return false;
    final before = _todayQuote;
    _selectTodayQuote();
    return _todayQuote != before;
  }

  /// Replaces the enabled bundled sources after a runtime config change
  /// (AppState's config writes). Imports use
  /// [reloadUserQuotes]`(enabledSources:)` instead, so user quotes and the
  /// filter update together. Re-picks [todayQuote] from the new pool, so the
  /// screen shows what a restart would show; the pick only moves if today's
  /// quote left the pool or a newly eligible quote outscores it, so an
  /// unrelated config change doesn't swap the visible quote.
  void setEnabledSources(List<String> sources) {
    _enabledSources = List.unmodifiable(sources);
    _selectTodayQuote();
  }

  // addUserQuote/removeUserQuote read the current list from storage inside
  // the same lock as their write, rather than mutating the (possibly stale)
  // in-memory _userQuotes cache — otherwise a concurrent import replacing
  // the quotes file could be silently overwritten by a save computed from
  // a snapshot taken before the import committed.
  Future<void> addUserQuote(QuoteModel quote) async {
    _userQuotes = await _storageService.runExclusive(() async {
      final current = await _storageService.loadUserQuotes();
      final updated = [...current, quote];
      await _storageService.saveUserQuotes(updated);
      return updated;
    });
    _selectTodayQuote();
  }

  Future<void> removeUserQuote(String quoteId) async {
    _userQuotes = await _storageService.runExclusive(() async {
      final current = await _storageService.loadUserQuotes();
      final updated = current.where((q) => q.id != quoteId).toList();
      await _storageService.saveUserQuotes(updated);
      return updated;
    });
    _selectTodayQuote();
  }

  /// Reloads user quotes from storage (e.g. after an import) and re-picks
  /// [todayQuote] from the new pool. Pass
  /// [enabledSources] to apply a new source filter in the same step, so the
  /// reselection (if any) happens once, against the final filter.
  Future<void> reloadUserQuotes({List<String>? enabledSources}) async {
    if (enabledSources != null) {
      _enabledSources = List.unmodifiable(enabledSources);
    }
    await _loadUserQuotes();
    _selectTodayQuote();
  }
}
