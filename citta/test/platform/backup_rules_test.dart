import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Issue #220: picked bell and music files are copied into the app's documents
// folder (`app_flutter/custom_audio/`, in the app's data dir). Android Auto
// Backup would include them, and one large music file can push the app past
// the 25 MB backup quota, which stops backups of the sessions and config too.
// file_picker's cache copy, used before, was never backed up. The copies are
// kept out of backup and device transfer; after a restore, Settings shows
// "File missing" and the default bell plays.

// `flutter test` runs with citta/ as the working directory.
const _manifestPath = 'android/app/src/main/AndroidManifest.xml';
const _backupRulesPath = 'android/app/src/main/res/xml/backup_rules.xml';
const _extractionRulesPath =
    'android/app/src/main/res/xml/data_extraction_rules.xml';

// getApplicationDocumentsDirectory() on Android is `<dataDir>/app_flutter`,
// which is under the "root" domain, not "file" (that is `<dataDir>/files`).
final _excludeCustomAudio = RegExp(
    r'<exclude\s+domain="root"\s+path="app_flutter/custom_audio/?"\s*/>');

void main() {
  test('the manifest points at both backup rule files', () {
    final manifest = File(_manifestPath).readAsStringSync();
    final application =
        RegExp(r'<application\b[^>]*>', dotAll: true).firstMatch(manifest)![0]!;

    expect(application,
        contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(application,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
  });

  test('Android 11 and lower: backup excludes the custom audio copies', () {
    final rules = File(_backupRulesPath).readAsStringSync();

    expect(rules, contains('<full-backup-content>'));
    expect(_excludeCustomAudio.allMatches(rules), hasLength(1));
  });

  test('Android 12 and higher: cloud backup and device transfer exclude them',
      () {
    final rules = File(_extractionRulesPath).readAsStringSync();

    for (final section in ['cloud-backup', 'device-transfer']) {
      final body = RegExp('<$section>(.*?)</$section>', dotAll: true)
          .firstMatch(rules)?[1];
      expect(body, isNotNull, reason: section);
      expect(_excludeCustomAudio.hasMatch(body!), isTrue, reason: section);
    }
  });
}
