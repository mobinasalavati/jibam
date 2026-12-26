import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How safe the database is where it is stored.
enum StorageStatus {
  persistent,

  /// Stored, but the browser may delete it to free space.
  notGuaranteed,

  /// Lost as soon as the app is closed.
  memoryOnly,
}

StorageStatus storageStatusFor({
  required bool inMemory,
  required bool persisted,
}) {
  if (inMemory) return StorageStatus.memoryOnly;
  return persisted ? StorageStatus.persistent : StorageStatus.notGuaranteed;
}

/// Overridden in `main` once the database has been opened.
final storageStatusProvider = Provider<StorageStatus>(
  (ref) => StorageStatus.persistent,
);
