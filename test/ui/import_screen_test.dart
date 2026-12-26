import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/features/import/data/import_file_service.dart';
import 'package:financial_management/features/import/presentation/import_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Files implements ImportFileService {
  _Files(this.bytes);
  final List<int> bytes;

  @override
  Future<void> exportTemplate() async {}

  @override
  Future<List<int>?> pick() async => bytes;
}

void main() {
  Future<void> pick(WidgetTester tester, List<int> bytes) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProviderOverride(db),
          importFileServiceProvider.overrideWithValue(_Files(bytes)),
        ],
        child: const MaterialApp(home: ImportScreen()),
      ),
    );
    await tester.tap(find.text('انتخاب فایل پرشده'));
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong file is explained', (tester) async {
    await pick(tester, [1, 2, 3]);

    expect(find.textContaining('خوانده نشد'), findsOneWidget);
  });

  testWidgets('an empty template cannot be saved', (tester) async {
    await pick(
      tester,
      File('assets/templates/expenses-template.xlsx').readAsBytesSync(),
    );

    expect(find.text('ردیف‌های قابل ثبت: 0'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'ثبت'),
      ).onPressed,
      isNull,
    );
  });
}
