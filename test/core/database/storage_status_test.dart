import 'package:financial_management/core/database/storage_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nothing that only lives in memory counts as stored', () {
    expect(
      storageStatusFor(inMemory: true, persisted: true),
      StorageStatus.memoryOnly,
    );
  });

  test('storage is persistent only when the browser promises it', () {
    expect(
      storageStatusFor(inMemory: false, persisted: true),
      StorageStatus.persistent,
    );
    expect(
      storageStatusFor(inMemory: false, persisted: false),
      StorageStatus.notGuaranteed,
    );
  });
}
