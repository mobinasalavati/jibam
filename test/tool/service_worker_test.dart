import 'package:flutter_test/flutter_test.dart';

import '../../tool/service_worker.dart';

void main() {
  final sw = buildServiceWorker(['index.html', 'sqlite3.wasm'], 'abc');

  test('precaches every file under a versioned name, all or nothing', () {
    expect(sw, contains("'finance-abc'"));
    expect(sw, contains('sqlite3.wasm'));
    expect(sw, contains('addAll'));
  });

  test('waits for the next launch and never touches stored data', () {
    expect(sw, isNot(contains('skipWaiting')));
    expect(sw, isNot(contains('indexedDB')));
  });
}
