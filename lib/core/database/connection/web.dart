import 'dart:js_interop';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import '../storage_status.dart';

/// Opened once; both functions below wait for the same result.
final Future<WasmDatabaseResult> _database = WasmDatabase.open(
  databaseName: 'app',
  sqlite3Uri: Uri.parse('sqlite3.wasm'),
  driftWorkerUri: Uri.parse('drift_worker.dart.js'),
);

QueryExecutor openConnection() =>
    LazyDatabase(() async => (await _database).resolvedExecutor);

Future<StorageStatus> storageStatus() async {
  final result = await _database;
  var persisted = false;
  try {
    persisted = (await web.window.navigator.storage.persist().toDart).toDart;
  } catch (_) {
    // Older browsers have no storage manager: nothing is promised.
  }
  return storageStatusFor(
    inMemory: result.chosenImplementation == WasmStorageImplementation.inMemory,
    persisted: persisted,
  );
}
