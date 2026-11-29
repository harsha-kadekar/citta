import 'dart:convert';
import 'dart:math';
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
  final _random = Random();
  final List<String> _recentQuoteIds = [];
  static const int _recentHistorySize = 10;

  /// [bundle] defaults to [rootBundle]; tests pass their own to control the
  /// bundled quote pool.
  QuoteService(this._storageService, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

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

  void _selectTodayQuote() {
    final all = eligibleQuotes;
    if (all.isEmpty) {
      _todayQuote = null;
      return;
    }

    // Try to pick a quote not in recent history. Once that's exhausted (a
    // pool no larger than the history, e.g. a single enabled source), still
    // avoid repeating the quote already on screen when there's an
    // alternative.
    final candidates =
        all.where((q) => !_recentQuoteIds.contains(q.id)).toList();
    final notCurrent = all.where((q) => q != _todayQuote).toList();
    final pool = candidates.isNotEmpty
        ? candidates
        : (notCurrent.isNotEmpty ? notCurrent : all);

    _todayQuote = pool[_random.nextInt(pool.length)];

    if (_todayQuote != null) {
      _recentQuoteIds.add(_todayQuote!.id);
      if (_recentQuoteIds.length > _recentHistorySize) {
        _recentQuoteIds.removeAt(0);
      }
    }
  }

  /// Force a new random quote selection.
  void refreshQuote() {
    _selectTodayQuote();
  }

  /// Replaces the enabled bundled sources after a runtime config change
  /// (AppState's config writes). Imports use
  /// [reloadUserQuotes]`(enabledSources:)` instead, so user quotes and the
  /// filter update together. Picks a new [todayQuote] only if the current one
  /// is no longer eligible, so an unrelated config change doesn't swap the
  /// visible quote.
  void setEnabledSources(List<String> sources) {
    _enabledSources = List.unmodifiable(sources);
    _reselectIfIneligible();
  }

  void _reselectIfIneligible() {
    final current = _todayQuote;
    if (current == null || !eligibleQuotes.contains(current)) {
      _selectTodayQuote();
    }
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
    _reselectIfIneligible();
  }

  Future<void> removeUserQuote(String quoteId) async {
    _userQuotes = await _storageService.runExclusive(() async {
      final current = await _storageService.loadUserQuotes();
      final updated = current.where((q) => q.id != quoteId).toList();
      await _storageService.saveUserQuotes(updated);
      return updated;
    });
    _reselectIfIneligible();
  }

  /// Reloads user quotes from storage (e.g. after an import) and picks a
  /// new [todayQuote] if the shown one is no longer eligible. Pass
  /// [enabledSources] to apply a new source filter in the same step, so the
  /// reselection (if any) happens once, against the final filter.
  Future<void> reloadUserQuotes({List<String>? enabledSources}) async {
    if (enabledSources != null) {
      _enabledSources = List.unmodifiable(enabledSources);
    }
    await _loadUserQuotes();
    _reselectIfIneligible();
  }
}
