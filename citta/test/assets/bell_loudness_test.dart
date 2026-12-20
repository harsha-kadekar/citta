import 'dart:convert';
import 'dart:io';

import 'package:citta/services/audio_service.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the bundled bells about equally loud (issue #201).
///
/// Measuring loudness needs an audio decoder, so CI doesn't do it. Instead
/// `scripts/even-bell-loudness.py` records each file's measurements next to
/// its hash, and these tests check the recorded numbers and that they belong
/// to the files actually present.

const _manifestPath = 'test/assets/bell_loudness.json';
const _licensesDoc = 'ASSETS_LICENSES.md';

/// Loudest 0.4 seconds of a bell (EBU R128 momentary maximum, mono mix).
const _targetLufs = -12.0;
const _toleranceLu = 1.0;
const _maxTruePeakDb = -1.0;

const _rerun = 'Run scripts/even-bell-loudness.py (assets/sounds/README.md).';

void main() {
  final bells = ((jsonDecode(File(_manifestPath).readAsStringSync())
          as Map<String, dynamic>)['bells'] as Map<String, dynamic>)
      .cast<String, Map<String, dynamic>>();

  double number(String bell, String key) =>
      (bells[bell]![key] as num).toDouble();

  test('every bundled bell has a loudness measurement, and nothing else does',
      () {
    final bundled = AudioService.bundledSounds.values
        .map((path) => path.split('/').last)
        .toSet();
    expect(bells.keys.toSet(), bundled, reason: _rerun);
  });

  test('measurements belong to the files actually present', () {
    for (final bell in bells.keys) {
      final bytes = File('assets/sounds/$bell').readAsBytesSync();
      final hash = const DartSha256()
          .hashSync(bytes)
          .bytes
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join();
      expect(bells[bell]!['sha256'], hash,
          reason: '$bell changed since it was measured. $_rerun');
    }
  });

  test('all bells are about equally loud', () {
    for (final bell in bells.keys) {
      expect(number(bell, 'momentaryMaxLufs'),
          closeTo(_targetLufs, _toleranceLu),
          reason: '$bell is too loud or too quiet. $_rerun');
    }
  });

  test('no bell peaks high enough to distort', () {
    for (final bell in bells.keys) {
      expect(number(bell, 'truePeakDb'), lessThanOrEqualTo(_maxTruePeakDb),
          reason: '$bell peaks too high. $_rerun');
    }
  });

  test('the fade-in of the default start bell is not skipped by the app', () {
    // AudioService seeks 1 ms in before playing, and the player may drop the
    // whole MP3 frame (26 ms) that holds that point.
    final processing = bells['bright-tibetan-bell.mp3']!['processing'] as Map;
    final delay = RegExp(r'adelay=(\d+)').firstMatch(processing['prepare']);
    expect(int.parse(delay?.group(1) ?? '0'), greaterThan(26));
  });

  test('$_licensesDoc lists exactly the bells whose loudness was changed', () {
    final changed = bells.keys
        .where((bell) => bells[bell]!['processing'] != null)
        .toSet();
    final parts =
        File(_licensesDoc).readAsStringSync().split('### Loudness changes');
    expect(parts, hasLength(2), reason: 'no "Loudness changes" section');
    final section = parts.last.split('\n## ').first;
    final listed = RegExp(r'^\| `([\w-]+\.mp3)`', multiLine: true)
        .allMatches(section)
        .map((m) => m.group(1)!)
        .toSet();
    expect(listed, changed);
  });
}
