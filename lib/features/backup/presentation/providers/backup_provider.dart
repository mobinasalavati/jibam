import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/backup_file_service.dart';
import '../../data/backup_repository.dart';

const _lastBackupKey = 'last_backup_at';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(databaseProvider));
});

final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const PlatformBackupFileService(),
);

/// When a backup file was last saved on this device; null if never.
final lastBackupAtProvider = FutureProvider<DateTime?>((ref) async {
  final millis = await SharedPreferencesAsync().getInt(_lastBackupKey);
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
});

Future<void> rememberBackup(DateTime at) =>
    SharedPreferencesAsync().setInt(_lastBackupKey, at.millisecondsSinceEpoch);
