import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/backup/domain/backup_codec.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/investments/domain/valuation.dart';
import 'package:financial_management/features/reports/domain/report_period.dart';
import 'package:financial_management/features/telegram/domain/report_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goals are told at today\'s prices, without the bought ones', () {
    final now = DateTime(2026, 12, 29);
    Goal goal(int id, {DateTime? doneAt}) => Goal(
      isBig: true,
      stars: 1,
      id: id,
      name: 'هدف $id',
      targetAmount: 5000,
      savedAmount: 0,
      targetDate: DateTime(2027),
      countsInvestments: true,
      doneAt: doneAt,
      salePending: false,
    );
    final data = BackupData(
      accounts: const [],
      categories: const [],
      transactions: const [],
      recurring: const [],
      goals: [goal(1), goal(2, doneAt: now)],
      investments: [
        // Bought after the reported period: still held today.
        Investment(
          id: 1,
          amount: 1000,
          date: now,
          kind: InvestmentKind.goldMelted,
          name: '',
          quantity: 2000,
          note: '',
        ),
      ],
      prices: [
        ItemPrice(
          key: priceKey(itemKey(InvestmentKind.goldMelted, null, null, '')),
          price: 600,
          date: now,
        ),
      ],
    );

    final document = ReportDocument(
      period: ReportPeriod.of(PeriodKind.day, DateTime(2026, 12, 1)),
      data: data,
      now: now,
    );

    expect([for (final g in document.goals) (g.id, g.savedAmount)], [(1, 1200)]);
  });
}
