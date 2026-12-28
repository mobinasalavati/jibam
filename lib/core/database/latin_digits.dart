import 'package:drift/drift.dart';

import 'database.dart';

/// Rewrites Persian and Arabic digits in every stored text as Latin ones, so
/// that what was typed or imported earlier is shown like the rest. Safe to run
/// any number of times.
Future<void> latinizeStoredDigits(AppDatabase db) => db.transaction(() async {
  for (final table in db.allTables) {
    for (final column in table.$columns) {
      if (column.type != DriftSqlType.string) continue;
      final name = '"${column.name}"';
      var value = name;
      for (final digits in const ['۰۱۲۳۴۵۶۷۸۹', '٠١٢٣٤٥٦٧٨٩']) {
        for (var i = 0; i < 10; i++) {
          value = "replace($value, '${digits[i]}', '$i')";
        }
      }
      await db.customUpdate(
        'UPDATE "${table.actualTableName}" SET $name = $value '
        "WHERE $name GLOB '*[۰-۹٠-٩]*'",
        updates: {table},
      );
    }
  }
});
