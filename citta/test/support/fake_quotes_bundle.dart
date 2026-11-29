import 'dart:convert';

import 'package:citta/models/config_model.dart';
import 'package:flutter/services.dart';

/// Serves a fixed `assets/data/quotes.json` so tests can control the bundled
/// quote pool a QuoteService loads (pass it as `QuoteService(..., bundle:)`).
class FakeQuotesBundle extends CachingAssetBundle {
  final String _json;

  FakeQuotesBundle(List<Map<String, dynamic>> quotes)
      : _json = jsonEncode({'quotes': quotes});

  /// Two bundled quotes for each of [ConfigModel.defaultQuoteSources].
  FakeQuotesBundle.allDefaultSources() : this(defaultSourcesPool());

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(_json)));
}

Map<String, dynamic> bundledQuoteJson(String id, String source) => {
      'id': id,
      'source': source,
      'reference': '1.1',
      'originalText': 'text $id',
      'translation': 'translation $id',
    };

/// Two bundled quotes per source, for all six default sources, with ids
/// `<source>-0` and `<source>-1`.
List<Map<String, dynamic>> defaultSourcesPool() => [
      for (final source in ConfigModel.defaultQuoteSources)
        for (var i = 0; i < 2; i++) bundledQuoteJson('$source-$i', source),
    ];
