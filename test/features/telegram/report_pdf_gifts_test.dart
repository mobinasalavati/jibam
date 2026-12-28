import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:financial_management/features/telegram/domain/report_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

Gift _gift(
  int id, {
  String person = 'مریم',
  String title = 'عطر',
  String occasion = '',
  GiftSource source = GiftSource.earlier,
  DateTime? date,
}) => Gift(
  id: id,
  person: person,
  title: title,
  source: source,
  date: date,
  name: '',
  occasion: occasion,
  toInvestments: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final inside = DateTime(2026, 12, 25);
  ReportDocument document(List<Gift> gifts) => ReportDocument(
    period: ReportPeriod.of(PeriodKind.month, inside),
    data: BackupData(
      accounts: const [],
      categories: const [],
      transactions: const [],
      recurring: const [],
      gifts: gifts,
    ),
    now: DateTime(2027, 3, 1),
  );

  test('only the gifts of the period, each way apart, newest first', () {
    final gifts = document([
      _gift(1, date: inside),
      _gift(2, date: inside.add(const Duration(days: 2))),
      _gift(3, date: inside, source: GiftSource.received),
      _gift(4, date: DateTime(2027, 2, 1)),
      _gift(5),
    ]).gifts;

    expect([for (final g in gifts.given) g.id], [2, 1]);
    expect([for (final g in gifts.received) g.id], [3]);
  });

  test('many gifts run over the page', () {
    final pages = drawReport(
      document([for (var i = 1; i <= 60; i++) _gift(i, date: inside)]),
    );

    expect(pages.length, greaterThan(1));
  });

  test('a long name, thing and occasion are written in full', () {
    final person = 'خانم ابراهیمی‌نژاد همسایه‌ی طبقه‌ی سوم ' * 3;
    final title = 'سرویس کامل چینی گل‌سرخی دوازده‌نفره ' * 4;
    final occasion = 'سالگرد ازدواج و خانه‌ی نو با هم ' * 4;
    final written = <String, bool>{};

    drawReport(
      document([
        _gift(
          1,
          person: person,
          title: title,
          occasion: occasion,
          date: inside,
        ),
      ]),
      onText: (value, clipped) => written[value] = clipped,
    );

    expect(written[person], false);
    expect(written[title], false);
    expect(written[occasion], false);
  });
}
