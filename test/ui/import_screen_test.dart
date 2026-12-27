import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/utils/currency_format.dart';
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

/// The smallest workbook the reader accepts.
List<int> _xlsx(List<List<String>> rows) {
  const columns = 'ABCDE';
  final sheet = [
    for (var r = 0; r < rows.length; r++)
      '<row r="${r + 1}">${[for (var c = 0; c < rows[r].length; c++) '<c r="${columns[c]}${r + 1}" t="inlineStr"><is><t>${rows[r][c]}</t></is></c>'].join()}</row>',
  ].join();
  final archive = Archive();
  void add(String path, String body) {
    final bytes = utf8.encode(body);
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  add(
    'xl/workbook.xml',
    '<workbook xmlns:r="r"><sheets><sheet r:id="rId1"/></sheets></workbook>',
  );
  add(
    'xl/_rels/workbook.xml.rels',
    '<Relationships><Relationship Id="rId1" Target="worksheets/sheet1.xml"/>'
        '</Relationships>',
  );
  add(
    'xl/worksheets/sheet1.xml',
    '<worksheet><sheetData>$sheet</sheetData></worksheet>',
  );
  return ZipEncoder().encode(archive);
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

  testWidgets('gold is shown as investment, not expense', (tester) async {
    await pick(
      tester,
      _xlsx([
        ['تاریخ', 'مبلغ', 'دسته', 'نوع', 'یادداشت'],
        ['1405/02/11', '900', 'طلا و زیورآلات', '', 'انگشتر'],
        ['1405/02/11', '40', 'قبض', '', ''],
      ]),
    );

    expect(find.text('جمع سرمایه: ${formatToman(900)}'), findsOneWidget);
    expect(find.text('جمع هزینه: ${formatToman(40)}'), findsOneWidget);
  });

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
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'ثبت'))
          .onPressed,
      isNull,
    );
  });
}
