import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/latin_digits.dart';
import 'package:financial_management/core/widgets/latin_digits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Persian and Arabic digits are typed as Latin ones', (
    tester,
  ) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextField(controller: controller, inputFormatters: latinDigits),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'قسط ۳ از ١٢');
    expect(controller.text, 'قسط 3 از 12');
  });

  test('every text field of the app takes it', () {
    final missing = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      final fields = RegExp(r'\bText(Form)?Field\(').allMatches(source).length;
      final formatted = 'inputFormatters:'.allMatches(source).length;
      if (fields > formatted) missing.add(file.path);
    }
    expect(missing, isEmpty);
  });

  test('digits already stored are rewritten, and nothing else', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.gifts)
        .insert(
          GiftsCompanion.insert(
            person: 'آقای ۲',
            title: 'سکه ۱۰۰ سوتی ٤',
            source: GiftSource.earlier,
            occasion: const Value('تولد ۳۰'),
          ),
        );

    await latinizeStoredDigits(db);
    await latinizeStoredDigits(db);

    final gift = (await db.select(db.gifts).get()).single;
    expect(
      (gift.person, gift.title, gift.occasion),
      ('آقای 2', 'سکه 100 سوتی 4', 'تولد 30'),
    );
  });
}
