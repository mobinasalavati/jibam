import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The PIN flag lives in the preferences DataStore. Android must not restore
/// it on another phone, where the PIN itself cannot be read: that would lock
/// the user out for good.
void main() {
  String read(String path) => File('android/app/src/main/$path').readAsStringSync();

  test('cloud backup and device transfer leave the preferences out', () {
    final manifest = read('AndroidManifest.xml');
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );

    const excluded = '<exclude domain="file" path="datastore/" />';
    expect(read('res/xml/backup_rules.xml'), contains(excluded));
    final modern = read('res/xml/data_extraction_rules.xml');
    expect(excluded.allMatches(modern), hasLength(2));
  });
}
