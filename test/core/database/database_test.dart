import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'seeds 18 default expense categories and 3 default income categories',
    () async {
      final allCategories = await db.select(db.categories).get();

      expect(allCategories.length, 21);
      expect(
        allCategories.where((c) => c.kind == CategoryKind.expense).length,
        18,
      );
      expect(
        allCategories.where((c) => c.kind == CategoryKind.income).length,
        3,
      );
      expect(allCategories.every((c) => c.isDefault), isTrue);
    },
  );
}
