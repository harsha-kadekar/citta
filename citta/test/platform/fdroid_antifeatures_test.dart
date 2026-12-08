import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:yaml/yaml.dart';

// Issue #115: F-Droid labels apps with anti-features (Ads, Tracking,
// NonFreeNet, ...). docs/fdroid-antifeatures.md records which ones apply to
// Citta and why. These tests keep that review complete and in line with the
// F-Droid recipe: every key has exactly one verdict, the summary matches the
// verdicts, the evidence it links to still exists, and the recipe declares
// exactly the anti-features the review says apply.
//
// The Markdown is read with package:markdown's GitHub-flavoured parser, so
// code blocks, code spans, escapes, HTML comments and tables are read the
// way GitHub renders them. The review needs a `## Review` table with one row
// per key, `` | `Key` | Name | Verdict | Evidence | ``, and a `## Result`
// section with one paragraph starting `**Result:**`. Both sections must be
// plain Markdown: strikethrough, footnotes, images and raw HTML (comments
// included) fail the test, since they hide or withdraw text from the reader.
// The Result section holds only that paragraph.

// `flutter test` runs with citta/ as the working directory; docs/ and
// fdroid/ live at the repo root.
const _docsDir = '../docs';
const _reviewDoc = '$_docsDir/fdroid-antifeatures.md';

/// Where this repository may keep F-Droid metadata (issue #116): an
/// fdroiddata-style metadata file, or a `.fdroid.yml` for in-source builds.
/// Every one that exists is checked, and so is the draft recipe in
/// docs/fdroid-build.md while that page still has one.
const _metadataFiles = [
  '../fdroid/metadata/com.hkadekar.citta.yml',
  '../metadata/com.hkadekar.citta.yml',
  '../.fdroid.yml',
  '../citta/.fdroid.yml',
];
const _buildDoc = '$_docsDir/fdroid-build.md';
const _recipeStart = '<!-- fdroid-recipe:start -->';
const _recipeEnd = '<!-- fdroid-recipe:end -->';

/// Every anti-feature F-Droid accepts, by key, with its display name: the
/// ten on https://f-droid.org/docs/Anti-Features/ (checked 2026-12-07) plus
/// `NSFW` and `UpstreamNonFree`, which fdroidserver 2.4.6's antiFeatures.yml
/// also lists. The names are fdroidserver's. Update this (and the review)
/// when F-Droid adds a key.
const fdroidAntiFeatures = {
  'Ads': 'Ads',
  'DisabledAlgorithm': 'Signed Using An Unsafe Algorithm',
  'KnownVuln': 'Known Vulnerability',
  'NSFW': 'NSFW',
  'NoSourceSince': 'Newer Source Not Available',
  'NonFreeAdd': 'Non-Free Addons',
  'NonFreeAssets': 'Non-Free Assets',
  'NonFreeDep': 'Non-Free Dependencies',
  'NonFreeNet': 'Non-Free Network Services',
  'TetheredNet': 'Tethered Network Services',
  'Tracking': 'Tracking',
  'UpstreamNonFree': 'Upstream Non-Free',
};

const verdictApplies = 'Applies';
const verdictDoesNotApply = 'Does not apply';

/// The phrase the review's summary starts with when no anti-feature applies.
const noneApplyPhrase = 'no anti-features apply';

/// [markdown] parsed as GitHub-flavoured Markdown. Text and code are
/// HTML-escaped (see [unescape]), so raw HTML, such as a comment, is the
/// only text that still holds a `<`. Attributes (`href`, `src`) are stored
/// decoded and need no [unescape].
List<md.Node> parseMarkdown(String markdown) =>
    md.Document(extensionSet: md.ExtensionSet.gitHubFlavored)
        .parse(markdown.replaceAll('\r\n', '\n'));

/// [html] with the entities package:markdown's escaping writes decoded.
String unescape(String html) => html
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// Every element in [nodes] and their descendants, in document order.
Iterable<md.Element> elements(List<md.Node>? nodes) sync* {
  for (final node in nodes ?? const <md.Node>[]) {
    if (node is md.Element) {
      yield node;
      yield* elements(node.children);
    }
  }
}

/// Whether [text] has a letter or digit, so it shows something on the page.
bool hasVisibleWords(String text) =>
    text.contains(RegExp(r'[\p{L}\p{N}]', unicode: true));

/// The text of [node], with entities decoded and line breaks as spaces.
String visibleText(md.Node node) => switch (node) {
      md.Element(tag: 'br') => ' ',
      md.Element(tag: 'code') => unescape(node.textContent),
      md.Element(:final children) =>
        (children ?? const <md.Node>[]).map(visibleText).join(),
      _ => unescape(node.textContent),
    };

/// Throws unless the [nodes] of the review's `## <heading>` section are
/// plain Markdown: no strikethrough, footnotes, images or raw HTML
/// (comments included).
/// GitHub hides or strikes such content, so rather than guess what a reader
/// sees, the review keeps to plain text: delete stale text instead.
void requirePlainMarkdown(List<md.Node> nodes, String heading) {
  for (final node in [...nodes.whereType<md.Text>(), ...elements(nodes)]) {
    final children = node is md.Element ? node.children ?? const [] : [node];
    // A footnote (`sup`) moves its text out of the section, out of reach.
    // An image's alt text shows only when the image fails to load.
    final struck = node is md.Element &&
        const {'del', 's', 'strike', 'sup', 'img'}.contains(node.tag);
    // Parsed HTML-escaped, so only raw HTML leaves a `<` in a Text node.
    final html = children.whereType<md.Text>().any((t) => t.text.contains('<'));
    if (struck || html) {
      throw StateError('## $heading uses ${struck ? 'strikethrough, a '
              'footnote or an image' : 'raw HTML'}; the review must be plain '
          'Markdown');
    }
  }
}

/// The top-level nodes of [doc]'s section headed `## <heading>`, up to the
/// next heading of level 1 or 2 or the page's footnotes, or null if it has
/// none. Throws if [doc] has more than one such section.
List<md.Node>? section(List<md.Node> doc, String heading) {
  bool isHeading(md.Node n) =>
      n is md.Element && n.tag == 'h2' && visibleText(n).trim() == heading;
  final start = doc.indexWhere(isHeading);
  if (start < 0) return null;
  if (doc.lastIndexWhere(isHeading) != start) {
    throw StateError('more than one ## $heading section');
  }
  // package:markdown appends the page's footnotes as a last `section`.
  final end = doc.indexWhere(
      (n) =>
          n is md.Element &&
          (n.tag == 'h1' || n.tag == 'h2' || n.tag == 'section'),
      start + 1);
  return doc.sublist(start + 1, end < 0 ? doc.length : end);
}

/// One row of the review table.
class AntiFeatureRow {
  const AntiFeatureRow(this.key, this.name, this.verdict, this.evidence);
  final String key;
  final String name;
  final String verdict;
  final String evidence;
}

/// The rows of the top-level tables in [doc]'s `## Review` section whose
/// first cell is a code span alone, such as
/// `` | `Ads` | Ads | Does not apply | ... | ``, read as visible text.
/// Tables nested in a blockquote or list are examples, not verdicts. Throws
/// if [doc] has no such section, or if a body row of a top-level table has
/// anything else in its first cell or (in a table narrower than four
/// columns) fewer than four cells. GFM pads a short row to the header's
/// width, so a short row in the review table gets empty cells, which the
/// evidence check catches.
List<AntiFeatureRow> antiFeatureRows(String doc) {
  final review = section(parseMarkdown(doc), 'Review') ??
      (throw StateError('the review has no ## Review section'));
  requirePlainMarkdown(review, 'Review');
  final rows = elements([
    for (final n in review)
      if (n is md.Element && n.tag == 'table')
        for (final part in n.children!)
          if (part is md.Element && part.tag == 'tbody') part,
  ]).where((e) => e.tag == 'tr');
  return [
    for (final row in rows)
      switch (row.children!.whereType<md.Element>().toList()) {
        [
          md.Element(children: [md.Element(tag: 'code') && final code]),
          final name,
          final verdict,
          final evidence,
          ...
        ] =>
          AntiFeatureRow(visibleText(code), visibleText(name).trim(),
              visibleText(verdict).trim(), visibleText(evidence).trim()),
        _ => throw StateError('a ## Review table row needs four cells and a '
            '`Key` code span alone in the first: ${visibleText(row)}'),
      },
  ];
}

/// The review's summary: the paragraph in its `## Result` section that
/// starts with `**Result:**`.
class ResultSummary {
  const ResultSummary(this.text, this.namedKeys);

  /// The paragraph's text after `Result:`, with whitespace collapsed.
  final String text;

  /// The text of every code span in the paragraph.
  final Set<String> namedKeys;
}

/// The `**Result:**` paragraph of [doc]'s `## Result` section, or null if
/// the section or the paragraph is missing. Throws if the section holds
/// anything else, so nothing beside the checked sentence can contradict it.
ResultSummary? resultSummary(String doc) {
  final result = section(parseMarkdown(doc), 'Result');
  if (result != null) requirePlainMarkdown(result, 'Result');
  final paragraphs = [
    for (final e in result?.whereType<md.Element>() ?? const <md.Element>[])
      if (e.tag == 'p')
        if (e.children case [md.Element(tag: 'strong') && final s, ...])
          if (visibleText(s).trim() == 'Result:') e,
  ];
  if (paragraphs.length > 1) {
    throw StateError('## Result has more than one **Result:** paragraph');
  }
  final paragraph = paragraphs.firstOrNull;
  if (paragraph == null) return null;
  if (result!.length != 1) {
    throw StateError('## Result must hold only its **Result:** paragraph');
  }
  final rest = paragraph.children!.skip(1).toList();
  return ResultSummary(
    rest.map(visibleText).join().replaceAll(RegExp(r'\s+'), ' ').trim(),
    {
      for (final e in elements(rest))
        if (e.tag == 'code') visibleText(e),
    },
  );
}

/// The summary sentence for the [applying] keys, in order: "no
/// anti-features apply", "A applies", "A and B apply" or "A, B and C apply".
String expectedSummary(List<String> applying) => switch (applying) {
      [] => noneApplyPhrase,
      [final key] => '$key applies',
      [...final first, final last] => '${first.join(', ')} and $last apply',
    };

/// The problems with [summary] given the [applying] keys, in table order. Its
/// text must be the [expectedSummary] sentence (ignoring case and the final
/// period), and it must name exactly the applying keys as code spans.
List<String> summaryProblems(ResultSummary summary, List<String> applying) {
  final expected = expectedSummary(applying);
  final text = summary.text.toLowerCase().replaceAll(RegExp(r'\.$'), '');
  return [
    if (text != expected.toLowerCase())
      'the result is not "$expected." for the verdicts',
    for (final key in applying)
      if (!summary.namedKeys.contains(key)) 'the result does not name `$key`',
    for (final key in summary.namedKeys)
      if (!applying.contains(key))
        'the result names `$key`, whose verdict is not "$verdictApplies"',
  ];
}

/// The repository paths of the relative links and images in [markdown], as
/// GitHub renders them, without any `?query` or `#anchor`, %-escapes kept
/// (see [linkedFileExists]). External (`scheme:` or `//host`) and in-page
/// (`#...`) links are skipped. Raw HTML links (`<a href>`) aren't read, and
/// a relative path whose first segment has a colon (`notes:v2.md`) reads as
/// a scheme and is skipped.
List<String> relativeLinks(String markdown) => [
      for (final e in elements(parseMarkdown(markdown)))
        if (e.attributes[switch (e.tag) {
          'a' => 'href',
          'img' => 'src',
          _ => '',
        }]
            case final String href)
          if (!RegExp(r'^([a-z][a-z0-9+.-]*:|#|//)', caseSensitive: false)
              .hasMatch(href))
            href.split(RegExp('[?#]')).first,
    ];

String _decode(String path) {
  try {
    return Uri.decodeComponent(path);
  } on ArgumentError {
    return path;
  } on FormatException {
    return path;
  }
}

/// Whether the repository root (`..`) is a git checkout (not, say, a `git
/// archive` export) and git is installed. The link check needs both and
/// skips otherwise; any other git failure fails it (see [trackedPaths]).
final bool inGitCheckout = () {
  if (FileSystemEntity.typeSync('../.git') == FileSystemEntityType.notFound) {
    return false;
  }
  try {
    Process.runSync('git', ['--version']);
    return true;
  } on ProcessException {
    return false; // git isn't installed.
  }
}();

/// The repository's tracked files and their parent directories, as paths
/// from the repository root (`docs`, `docs/fdroid-build.md`, ...).
final Set<String> trackedPaths = () {
  final git =
      Process.runSync('git', ['ls-files', '-z'], workingDirectory: '..');
  final top = Process.runSync('git', ['rev-parse', '--show-toplevel'],
      workingDirectory: '..');
  if (git.exitCode != 0 || top.exitCode != 0) {
    throw StateError('git failed in the repository root: '
        '${git.stderr}${top.stderr}');
  }
  if (Directory(top.stdout.toString().trim()).resolveSymbolicLinksSync() !=
      Directory('..').resolveSymbolicLinksSync()) {
    throw StateError('.. is not the root of its git repository');
  }
  final files = git.stdout.toString().split('\x00').where((f) => f.isNotEmpty);
  return {
    for (final f in files)
      for (var parts = f.split('/'), i = 1; i <= parts.length; i++)
        parts.take(i).join('/'),
  };
}();

/// Whether a page under docs/ that links to [link] points at a file or
/// directory that git tracks and that is still on disk, so the link works on
/// GitHub once committed. Stage a newly linked file before running the
/// test. Paths compare case-sensitively, as on GitHub, even where the local
/// filesystem is not.
bool linkedFileExists(String link) {
  final segments = <String>[];
  for (final name in [
    if (!link.startsWith('/')) 'docs',
    // Decode each segment on its own, so `%2F` stays inside a name, as on
    // GitHub, and a decoded `#` or `?` is part of the name.
    for (final raw in link.split('/')) _decode(raw),
  ]) {
    if (name.contains('/')) return false; // An encoded `%2F` isn't a slash.
    if (name == '..') {
      if (segments.isEmpty) return false; // Outside the repository.
      segments.removeLast();
    } else if (name.isNotEmpty && name != '.') {
      segments.add(name);
    }
  }
  final path = segments.join('/');
  if (segments.isEmpty) return true; // The repository root.
  final type = FileSystemEntity.typeSync('../$path');
  return trackedPaths.contains(path) &&
      type != FileSystemEntityType.notFound &&
      // A link ending in `/`, `/.` or `/..` names a directory; GitHub 404s
      // it on a file.
      (!const {'', '.', '..'}.contains(_decode(link.split('/').last)) ||
          type == FileSystemEntityType.directory);
}

/// The elements whose direct Text children are block-level raw HTML.
const _blockContainers = {'blockquote', 'ul', 'ol', 'li', 'section', 'div'};

/// Every F-Droid recipe in the repository as YAML, by path: each of
/// [metadataFiles] that exists, and every fenced code block tagged `yaml` or
/// `yml` between a pair of recipe markers in [buildDoc], nested ones
/// included. A marker counts on a block-level raw-HTML line of its own,
/// outside code and outside paragraphs, headings and tables. Throws if
/// there is no recipe, if a marker is unpaired, or if a pair holds no yaml
/// block.
Map<String, String> readRecipes(List<File> metadataFiles, File buildDoc) {
  final recipes = {
    for (final f in metadataFiles)
      if (f.existsSync()) f.path: f.readAsStringSync(),
  };
  final drafts = <String>[];
  List<String>? open; // The yaml blocks of the marker pair being read.
  void marker(String line) {
    if (line == _recipeStart) {
      if (open != null) {
        throw StateError('${buildDoc.path} has an unpaired recipe marker');
      }
      open = [];
    } else if (line == _recipeEnd) {
      final blocks = open;
      if (blocks == null) {
        throw StateError('${buildDoc.path} has an unpaired recipe marker');
      }
      if (blocks.isEmpty) {
        throw StateError('${buildDoc.path} has recipe markers with no '
            'yaml block between them');
      }
      drafts.addAll(blocks);
      open = null;
    }
  }

  // Walk the document in order. Markers are raw-HTML lines anywhere outside
  // code (escaped text shown on the page reads `&lt;!--`, so it never
  // matches); yaml blocks may be nested in lists, blockquotes and the like.
  void walk(List<md.Node>? nodes) {
    for (final node in nodes ?? const <md.Node>[]) {
      if (node is md.Text) {
        node.text.split('\n').map((l) => l.trim()).forEach(marker);
      } else if (node is md.Element && node.tag == 'pre') {
        if (node.children?.firstOrNull
            case md.Element(tag: 'code', :final attributes) && final code) {
          final language = attributes['class']?.toLowerCase();
          if (open != null &&
              (language == 'language-yaml' || language == 'language-yml')) {
            open!.add(unescape(code.textContent));
          }
        }
      } else if (node is md.Element && _blockContainers.contains(node.tag)) {
        // Only block containers: raw HTML inside a paragraph, heading or
        // table cell is inline, not a marker line of its own.
        walk(node.children);
      }
    }
  }

  walk(parseMarkdown(buildDoc.existsSync() ? buildDoc.readAsStringSync() : ''));
  if (open != null) {
    throw StateError('${buildDoc.path} has an unpaired recipe marker');
  }
  for (final (n, draft) in drafts.indexed) {
    recipes[drafts.length == 1 ? buildDoc.path : '${buildDoc.path} #${n + 1}'] =
        draft;
  }
  if (recipes.isEmpty) {
    throw StateError('no F-Droid metadata file, and ${buildDoc.path} has no '
        'yaml block between $_recipeStart and $_recipeEnd');
  }
  return recipes;
}

/// The anti-feature keys [recipe] declares, app-wide (`AntiFeatures:`) or in
/// a build entry (`antifeatures:`), as a list or as a map from key to
/// per-locale reasons.
Set<String> declaredAntiFeatures(String recipe) {
  final metadata = loadYaml(recipe);
  if (metadata == null) return {};
  if (metadata is! Map) throw const FormatException('recipe is not a map');
  final builds = switch (metadata['Builds']) {
    null => const [],
    final List list => list,
    final other => throw FormatException('Builds is not a list: $other'),
  };
  return {
    ..._antiFeatureKeys(metadata['AntiFeatures']),
    for (final build in builds)
      if (build is Map)
        ..._antiFeatureKeys(build['antifeatures'])
      else
        throw FormatException('a build entry is not a map: $build'),
  };
}

Set<String> _antiFeatureKeys(Object? value) => switch (value) {
      null => {},
      final String keys => {
          for (final k in keys.split(','))
            if (k.trim().isNotEmpty) k.trim(),
        },
      final List keys => {
          for (final k in keys)
            if (k is String)
              k
            else
              throw FormatException('an anti-feature entry is not a key: $k'),
        },
      final Map reasons => {
          for (final k in reasons.keys)
            if (k is String)
              k
            else
              throw FormatException('an anti-feature key is not a key: $k'),
        },
      _ => throw FormatException('unexpected anti-features value: $value'),
    };

void main() {
  group('antiFeatureRows', () {
    List<AntiFeatureRow> rowsOf(String table) =>
        antiFeatureRows('## Review\n\n| Key | Name | Verdict | Evidence |\n'
            '| --- | --- | --- | --- |\n$table');

    test('reads key, name, verdict and evidence from table rows', () {
      final rows = rowsOf('| `Ads` | Ads | Does not apply | [a](a.md) |\n'
          '| `Tracking` | Tracking | Applies | crash reports |\n');
      expect(rows.map((r) => r.key), ['Ads', 'Tracking']);
      expect(rows.map((r) => r.name), ['Ads', 'Tracking']);
      expect(rows.map((r) => r.verdict), ['Does not apply', 'Applies']);
      expect(rows.first.evidence, 'a');
    });

    test('fails on a table with fewer than four columns', () {
      expect(
          () => antiFeatureRows('## Review\n\n| Verdict | Meaning | Ex |\n'
              '| --- | --- | --- |\n| `Applies` | x | y |\n'),
          throwsStateError);
    });

    test('a short row is padded with empty cells, as GFM does', () {
      expect(rowsOf('| `Ads` | Ads | Does not apply |\n').single.evidence,
          isEmpty);
    });

    test('splits on a bare pipe inside a code span, as GFM does', () {
      final rows =
          rowsOf("| `Ads` | Ads | Does not apply | `grep -E 'a|b'` x |\n");
      expect(rows.single.evidence, isNot(contains('b')));
    });

    test('keeps escaped pipes, inside code spans too', () {
      final rows = rowsOf(
          r"| `Ads` | Ads | Does not apply | `grep -E 'a\|b'` and a \| b |"
          '\n');
      expect(rows.single.verdict, 'Does not apply');
      expect(rows.single.evidence, "grep -E 'a|b' and a | b");
    });

    test('reads a row without a trailing pipe', () {
      final rows = rowsOf('| `Ads` | Ads | Does not apply | evidence\n');
      expect(rows.single.evidence, 'evidence');
    });

    test('rejects strikethrough, footnotes and raw HTML in the section', () {
      for (final table in [
        '| `Ads` | Ads | Does not apply | <!-- TODO --> |\n',
        '| `Ads` | Ads | ~~Applies~~ | x |\n',
        '| `Ads` | Ads | Does not apply | <s/>x |\n',
        '| `Ads` | Ads | Does not apply[^1] | x |\n\n[^1]: it applies\n',
        '| `Ads` | Ads | ![Applies](x.png) | x |\n',
        '| `Ads` | Ads | Does not apply | x |\n\n<del>\n\nold\n\n</del>\n',
      ]) {
        expect(() => rowsOf(table), throwsStateError, reason: table);
      }
    });

    test('decodes entities and escaped HTML as plain text', () {
      final rows =
          rowsOf(r'| `Ads` | Ads | Does not apply | a &amp; b \<s> c |' '\n');
      expect(rows.single.evidence, 'a & b <s> c');
    });

    test('fails on a second ## Review section', () {
      expect(() => antiFeatureRows('## Review\n\nx\n\n## Review\n\ny\n'),
          throwsStateError);
    });

    test('ignores tables nested in a blockquote', () {
      final rows = antiFeatureRows('## Review\n\n'
          '| Key | Name | Verdict | Evidence |\n| --- | --- | --- | --- |\n'
          '| `Ads` | Ads | Does not apply | x |\n\n'
          '> | Key | Name | Verdict | Evidence |\n> | --- | --- | --- | --- |\n'
          '> | `NSFW` | NSFW | Applies | y |\n');
      expect(rows.map((r) => r.key), ['Ads']);
    });

    test('fails without a ## Review section', () {
      expect(() => antiFeatureRows('| `Ads` | Ads | Does not apply | x |\n'),
          throwsStateError);
    });

    test('a last section stops before the document\'s footnotes', () {
      final rows = antiFeatureRows('Intro[^1] and again[^1].\n\n## Review\n\n'
          '| Key | Name | Verdict | Evidence |\n| --- | --- | --- | --- |\n'
          '| `Ads` | Ads | Does not apply | x |\n\n[^1]: a note\n');
      expect(rows.single.key, 'Ads');
    });

    test('fails on a row whose key is not a lone code span', () {
      for (final row in [
        '| Tracking | Tracking | Applies | y |\n',
        '| `NSFW` (old) | NSFW | Applies | z |\n',
      ]) {
        expect(() => rowsOf('| `Ads` | Ads | Does not apply | x |\n$row'),
            throwsStateError,
            reason: row);
      }
    });

    test('reads only the Review section, ignoring code', () {
      const doc = '## Review\r\n\r\n```\r\n## Example\r\n```\r\n\r\n'
          '| Key | Name | Verdict | Evidence |\r\n| --- | --- | --- | --- |\r\n'
          '| `Ads` | Ads | Does not apply | x |\r\n\r\n'
          '# Appendix\n\n| Key | Name | Verdict | Evidence |\n'
          '| --- | --- | --- | --- |\n'
          '| `Tracking` | Tracking | Applies | y |\n';
      expect(antiFeatureRows(doc).map((r) => r.key), ['Ads']);
    });
  });

  group('resultSummary', () {
    test('reads only the Result section, across wrapped lines', () {
      const doc = '## Result\n\n'
          '**Result:** `Tracking` and\n`NonFreeNet` apply.\n\n'
          '## Notes\n\n**Result:** `Ads` applies.\n';
      final summary = resultSummary(doc)!;
      expect(summary.text, 'Tracking and NonFreeNet apply.');
      expect(summary.namedKeys, {'Tracking', 'NonFreeNet'});
    });

    test('rejects strikethrough, footnotes and raw HTML in the section', () {
      for (final result in [
        '**Result:** <!-- note --> no anti-features apply.',
        '**Result:** `Ads` and *~~`Tracking`~~* apply.',
        '**Result:** no anti-features apply. <del>`Tracking` applies</del>',
        '<del>\n\n**Result:** `Tracking` applies.\n\n</del>',
        '**Result:** no anti-features apply.[^1]\n\n[^1]: <!-- x --> note',
      ]) {
        expect(() => resultSummary('## Result\n\n$result\n'), throwsStateError,
            reason: result);
      }
    });

    test('needs the **Result:** paragraph alone in the section', () {
      for (final result in [
        'Intro.\n\n**Result:** a.',
        '**Result:** a.\n\nTracking still applies.',
        '**Result:** a.\n\n- Note\n- Tracking',
        '**Result:** a.\n\n```\nAds\n```',
      ]) {
        expect(() => resultSummary('## Result\n\n$result\n'), throwsStateError,
            reason: result);
      }
    });

    test('fails on a second **Result:** paragraph', () {
      expect(
          () => resultSummary('## Result\n\n**Result:** a.\n\n'
              '**Result:** b.\n'),
          throwsStateError);
    });

    test('is null without a **Result:** paragraph in ## Result', () {
      expect(resultSummary('## Result\n\nResult: none.\n'), isNull);
      expect(resultSummary('## Notes\n\n**Result:** none.\n'), isNull);
    });
  });

  group('hasVisibleWords', () {
    test('needs a letter or digit', () {
      expect(hasVisibleWords('See PRIVACY.md'), isTrue);
      expect(hasVisibleWords('\u200B \u00A0'), isFalse);
      expect(hasVisibleWords(''), isFalse);
    });
  });

  group('summaryProblems', () {
    ResultSummary summaryOf(String text) =>
        resultSummary('## Result\n\n**Result:** $text\n')!;

    test('requires the phrase to end its clause', () {
      expect(
          summaryProblems(
              summaryOf('No anti-features applying here except Tracking.'), []),
          isNotEmpty);
      expect(
          summaryProblems(
              summaryOf('No anti-features apply yet, pending.'), []),
          isNotEmpty);
      expect(
          summaryProblems(
              summaryOf('No anti-features apply. Tracking does, for now.'), []),
          isNotEmpty);
    });

    test('accepts "no anti-features apply" when none apply', () {
      expect(
          summaryProblems(summaryOf('No anti-features apply.'), []), isEmpty);
    });

    test('requires exactly the phrase when none apply', () {
      expect(summaryProblems(summaryOf('All good.'), []), hasLength(1));
      expect(
          summaryProblems(
              summaryOf('We could not confirm that no anti-features apply.'),
              []),
          hasLength(1));
    });

    test('rejects the phrase when one applies, and requires its name', () {
      expect(
          summaryProblems(summaryOf('No anti-features apply.'), ['Tracking']),
          contains('the result does not name `Tracking`'));
      expect(summaryProblems(summaryOf('`Tracking` applies.'), ['Tracking']),
          isEmpty);
    });

    test('rejects naming a key that does not apply', () {
      expect(
          summaryProblems(
              summaryOf('`Tracking` and `Ads` apply.'), ['Tracking']),
          contains('the result names `Ads`, whose verdict is not "Applies"'));
    });

    test('requires the keys that apply to be listed as applying', () {
      expect(
          summaryProblems(
              summaryOf('`Tracking` does not apply.'), ['Tracking']),
          isNotEmpty);
      expect(
          summaryProblems(
              summaryOf('`Tracking` and `Ads` apply'), ['Tracking', 'Ads']),
          isEmpty);
      expect(
          summaryProblems(summaryOf('`Ads`, `NSFW` and `Tracking` apply.'),
              ['Ads', 'NSFW', 'Tracking']),
          isEmpty);
    });

    test('reads a hard line break as a space', () {
      expect(
          summaryProblems(
              summaryOf('`Tracking` and  \n`Ads` apply.'), ['Tracking', 'Ads']),
          isEmpty);
    });

    test('an image in the paragraph is rejected', () {
      expect(
          () => resultSummary('## Result\n\n**Result:** no anti-features '
              'apply. ![Tracking](x.png)\n'),
          throwsStateError);
    });
  });

  group('relativeLinks', () {
    test(
        'keeps repository paths and drops anchors, queries, URLs and '
        'in-page links', () {
      const doc = '[a](../PRIVACY.md#no-network-use) [b](https://x.org/y) '
          '[c](#result) [d](fdroid-build.md) [e](mailto:a@b.c) '
          '[f](a.md?plain=1#L3)';
      expect(relativeLinks(doc), ['../PRIVACY.md', 'fdroid-build.md', 'a.md']);
    });

    test('reads titled, angle-bracket and reference-style links', () {
      const doc = '[a](../PRIVACY.md "P") [b](<RELEASING.md>) '
          "[c](c.md 'C') [d](d.md (D)) [e][audit] [n](notes(v2).md)\n\n"
          '[audit]: fdroid-dependency-audit.md\n';
      expect(relativeLinks(doc), [
        '../PRIVACY.md',
        'RELEASING.md',
        'c.md',
        'd.md',
        'fdroid-dependency-audit.md',
        'notes(v2).md',
      ]);
    });

    test('skips code, comments and footnotes, keeping %-escapes', () {
      const doc = '[^1]: Checked against fdroidserver\n\n'
          '````\n```\n[y](nor-this.md)\n```\n````\n\n'
          '    [z](indented.md)\n\n'
          '`[s](span.md)` <!-- [old](removed.md) -->\n\n'
          '[m](my%20file.md) [bad](a%FF.md) [pct](100%.md)\n';
      expect(relativeLinks(doc), ['my%20file.md', 'a%FF.md', '100%25.md']);
    });

    test('decodes entities in a target once, as CommonMark does', () {
      expect(relativeLinks('[x](notes&amp;lt;v2.md)'), ['notes&lt;v2.md']);
    });

    test('skips protocol-relative links', () {
      expect(relativeLinks('[f](//f-droid.org/docs/) [a](a.md)'), ['a.md']);
    });

    test('reads images, and keeps an empty target to report it', () {
      expect(relativeLinks('[e](?plain=1) ![i](missing.png)'),
          ['', 'missing.png']);
    });

    test('a code span holding <!-- does not hide later links', () {
      expect(
          relativeLinks('Keep the `<!--` markers.\n\n[x](gone.md)\n\n'
              '<!-- note -->\n'),
          ['gone.md']);
    });
  });

  group('linkedFileExists', skip: inGitCheckout ? false : 'not a git checkout',
      () {
    test('needs an exact-case path inside the repository', () {
      expect(linkedFileExists('../PRIVACY.md'), isTrue);
      expect(linkedFileExists('/PRIVACY.md'), isTrue);
      expect(linkedFileExists('fdroid-build.md'), isTrue);
      expect(linkedFileExists('../privacy.md'), isFalse);
      expect(linkedFileExists('../../citta/README.md'), isFalse);
      expect(linkedFileExists('missing.md'), isFalse);
      // Present locally but not tracked by git, so a 404 on GitHub.
      expect(
          linkedFileExists('../citta/.dart_tool/package_config.json'), isFalse);
      expect(linkedFileExists('../citta/test/platform/'), isTrue);
      expect(linkedFileExists('../citta%2FASSETS_LICENSES.md'), isFalse);
      expect(linkedFileExists('../'), isTrue);
      expect(linkedFileExists('/'), isTrue);
      expect(linkedFileExists('fdroid-build.md/'), isFalse);
      expect(linkedFileExists('fdroid-build.md/.'), isFalse);
      expect(linkedFileExists('../docs/.'), isTrue);
      expect(linkedFileExists('../docs/'), isTrue);
      expect(linkedFileExists('fdroid-build.md#v2'), isFalse);
      expect(linkedFileExists('fdroid-build.md?x'), isFalse);
      expect(linkedFileExists('./../docs/./fdroid-build.md'), isTrue);
      expect(
          linkedFileExists('fdroid-dependency-audit.md%2F..%2Ffdroid-build.md'),
          isFalse);
      expect(linkedFileExists('../citta/ASSETS%5FLICENSES.md'), isTrue);
    });
  });

  group('declaredAntiFeatures', () {
    test('finds none in a recipe without the field', () {
      const recipe = 'Builds:\n  - versionName: 1.0\n    commit: v1.0\n';
      expect(declaredAntiFeatures(recipe), isEmpty);
    });

    test('reads an app-wide block list', () {
      const recipe = 'AntiFeatures:\n  - Tracking\n  - NonFreeNet\n'
          'Categories:\n  - Sports & Health\n';
      expect(declaredAntiFeatures(recipe), {'Tracking', 'NonFreeNet'});
    });

    test('reads the map form with per-locale reasons', () {
      const recipe = 'AntiFeatures:\n  Tracking:\n    en-US: crash reports\n'
          'License: MIT\n';
      expect(declaredAntiFeatures(recipe), {'Tracking'});
    });

    test('reads a per-build list and the flow form', () {
      const recipe = 'Builds:\n  - versionName: 1.0\n'
          '    antifeatures:\n      - KnownVuln\n'
          '    commit: v1.0\n'
          'AntiFeatures: [Ads, NSFW]\n';
      expect(declaredAntiFeatures(recipe), {'KnownVuln', 'Ads', 'NSFW'});
    });

    test('reads antifeatures when it is the first key of a build entry', () {
      const recipe = 'Builds:\n  - antifeatures:\n      - KnownVuln\n'
          '    commit: v1\n  - versionName: 2\n    prebuild:\n'
          '      - export X=1\n';
      expect(declaredAntiFeatures(recipe), {'KnownVuln'});
    });

    test('reads a flow map with per-locale reasons, and null as none', () {
      expect(
          declaredAntiFeatures('AntiFeatures: {Tracking: '
              '{en-US: crash reports, de: Absturzberichte}}\n'),
          {'Tracking'});
      expect(declaredAntiFeatures('AntiFeatures: ~\n'), isEmpty);
      expect(declaredAntiFeatures('AntiFeatures: null\n'), isEmpty);
    });

    test('rejects Builds or a build entry of the wrong shape', () {
      expect(
          () =>
              declaredAntiFeatures('Builds:\n  x:\n    antifeatures: [Ads]\n'),
          throwsFormatException);
      expect(() => declaredAntiFeatures('Builds:\n  - Ads\n'),
          throwsFormatException);
    });

    test('rejects a list entry or map key that is not a plain key', () {
      for (final recipe in [
        'AntiFeatures:\n  - Tracking: crash reports\n',
        'AntiFeatures:\n  ~: reason\n',
        'AntiFeatures: {1: x}\n',
      ]) {
        expect(() => declaredAntiFeatures(recipe), throwsFormatException,
            reason: recipe);
      }
    });

    test('splits a comma-separated string value', () {
      expect(declaredAntiFeatures('AntiFeatures: Tracking,NonFreeNet\n'),
          {'Tracking', 'NonFreeNet'});
      expect(declaredAntiFeatures("AntiFeatures: ''\n"), isEmpty);
    });
  });

  group('readRecipes', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('recipe'));
    tearDown(() => tmp.deleteSync(recursive: true));

    File buildDoc(String text) =>
        File('${tmp.path}/build.md')..writeAsStringSync(text);
    Iterable<Set<String>> declared(Map<String, String> recipes) =>
        recipes.values.map(declaredAntiFeatures);

    test('reads every metadata file that exists, and the draft', () {
      final second = File('${tmp.path}/b.yml')
        ..writeAsStringSync('AntiFeatures:\n  - NSFW\n');
      final doc = buildDoc('before\n\n```yaml\nAntiFeatures: [Ads]\n```\n\n'
          '$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n$_recipeEnd\n');
      final recipes = readRecipes([File('${tmp.path}/a.yml'), second], doc);
      expect(recipes.keys, [second.path, doc.path]);
      expect(declared(recipes), [
        {'NSFW'},
        <String>{},
      ]);
    });

    test('reads every yaml block of every marker pair, in any fence', () {
      final doc = buildDoc('$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n'
          '~~~yml\nAntiFeatures: [Tracking]\n~~~\n\n$_recipeEnd\n\n'
          '$_recipeStart\n\n````YAML\nAntiFeatures: [Ads]\n````\n\n'
          '$_recipeEnd\n');
      expect(declared(readRecipes([], doc)), [
        <String>{},
        {'Tracking'},
        {'Ads'},
      ]);
    });

    test('ignores a marker inline in a paragraph', () {
      // A comment alone on a line would start an HTML block, even mid-
      // paragraph, and so be a real marker; this one is inline.
      final doc = buildDoc('Keep\n$_recipeStart above the block.\n\n'
          '$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n$_recipeEnd\n');
      expect(declared(readRecipes([], doc)), [<String>{}]);
      final list = buildDoc('- Keep the $_recipeStart marker\n- next\n\n'
          '$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n$_recipeEnd\n');
      expect(declared(readRecipes([], list)), [<String>{}]);
    });

    test('ignores markers shown inside code', () {
      final doc = buildDoc('````markdown\n$_recipeStart\n```yaml\n'
          'AntiFeatures: [Ads]\n```\n````\n\n'
          'Keep `$_recipeEnd` on its own line.\n\n'
          '$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n$_recipeEnd\n');
      expect(declared(readRecipes([], doc)), [<String>{}]);
    });

    test('finds markers next to other HTML and inside containers', () {
      final doc = buildDoc('$_recipeStart\n<!-- keep in sync -->\n\n'
          '- item\n\n  ```yaml\n  AntiFeatures: [Ads]\n  ```\n\n'
          '```yaml\nBuilds: []\n```\n\n$_recipeEnd\n<!-- end -->\n\n'
          '> $_recipeStart\n>\n> ```yaml\n> AntiFeatures: [NSFW]\n> ```\n>\n'
          '> $_recipeEnd\n');
      expect(declared(readRecipes([], doc)), [
        {'Ads'},
        <String>{},
        {'NSFW'},
      ]);
    });

    test('escaped marker text shown on the page is not a marker', () {
      final doc = buildDoc(
          '\\$_recipeStart\n\n```yaml\nAntiFeatures: [Ads]\n```\n\n'
          '${_recipeEnd.replaceAll('<', '&lt;')}\n\n'
          '$_recipeStart\n\n```yaml\nBuilds: [] # a "quoted" & <tag>\n```\n\n'
          '$_recipeEnd\n');
      final recipes = readRecipes([], doc);
      expect(recipes.values.single, 'Builds: [] # a "quoted" & <tag>\n');
    });

    test('fails on an unpaired marker', () {
      final metadata = File('${tmp.path}/b.yml')..writeAsStringSync('{}\n');
      for (final text in [
        '$_recipeStart\n\n```yaml\nAntiFeatures: [Ads]\n```\n',
        '$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n$_recipeEnd\n\n'
            '$_recipeEnd\n',
        '$_recipeStart\n\n$_recipeStart\n\n```yaml\nBuilds: []\n```\n\n'
            '$_recipeEnd\n',
      ]) {
        expect(() => readRecipes([metadata], buildDoc(text)), throwsStateError,
            reason: text);
      }
    });

    test('fails when the markers hold no yaml block', () {
      final metadata = File('${tmp.path}/b.yml')..writeAsStringSync('{}\n');
      final doc = buildDoc('$_recipeStart\n\nnothing\n\n$_recipeEnd\n');
      expect(() => readRecipes([metadata], doc), throwsStateError);
    });

    test('fails when there is no metadata file and no draft', () {
      expect(() => readRecipes([File('${tmp.path}/a.yml')], buildDoc('x\n')),
          throwsStateError);
    });
  });

  group('anti-features review (docs/fdroid-antifeatures.md)', () {
    late String doc;
    late List<AntiFeatureRow> rows;

    setUpAll(() {
      final file = File(_reviewDoc);
      expect(file.existsSync(), isTrue, reason: '$_reviewDoc is missing');
      doc = file.readAsStringSync();
      rows = antiFeatureRows(doc);
    });

    List<String> applying() => [
          for (final r in rows)
            if (r.verdict == verdictApplies) r.key,
        ];

    test('has exactly one row for every F-Droid anti-feature key', () {
      final keys = rows.map((r) => r.key).toList();
      expect(keys.toSet(), fdroidAntiFeatures.keys.toSet(),
          reason: 'one row per key in fdroidAntiFeatures');
      expect(keys, hasLength(keys.toSet().length),
          reason: 'a key is listed more than once');
    });

    test("every row's name is F-Droid's name for its key", () {
      for (final r in rows) {
        expect(r.name, fdroidAntiFeatures[r.key], reason: '`${r.key}` row');
      }
    });

    test('every verdict is "Applies" or "Does not apply"', () {
      for (final r in rows) {
        expect(r.verdict, isIn([verdictApplies, verdictDoesNotApply]),
            reason: '`${r.key}` row');
      }
    });

    test('every row gives evidence', () {
      for (final r in rows) {
        expect(hasVisibleWords(r.evidence), isTrue, reason: '`${r.key}` row');
      }
    });

    test('the result matches the verdicts', () {
      final summary = resultSummary(doc);
      expect(summary, isNotNull, reason: 'no **Result:** paragraph');
      expect(summaryProblems(summary!, applying()), isEmpty);
    });

    test('every repository file the review links to exists', () {
      final links = relativeLinks(doc);
      expect(links, isNotEmpty);
      for (final link in links) {
        expect(link, isNotEmpty, reason: 'a link with an empty target');
        expect(linkedFileExists(link), isTrue, reason: 'broken link $link');
      }
    }, skip: inGitCheckout ? false : 'not a git checkout');

    test('every F-Droid recipe declares exactly the anti-features that apply',
        () {
      final recipes = readRecipes(
          [for (final p in _metadataFiles) File(p)], File(_buildDoc));
      for (final MapEntry(:key, :value) in recipes.entries) {
        expect(declaredAntiFeatures(value), applying().toSet(), reason: key);
      }
    });
  });
}
