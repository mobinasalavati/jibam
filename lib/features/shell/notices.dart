import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/database/database_provider.dart';

/// The keys of the things still to be told to the user.
final noticesProvider = StreamProvider<Set<String>>((ref) {
  final db = ref.watch(databaseProvider);
  return db
      .select(db.notices)
      .watch()
      .map((rows) => {for (final row in rows) row.key});
});

Future<void> dismissNotice(AppDatabase db, String key) =>
    (db.delete(db.notices)..where((n) => n.key.equals(key))).go();
