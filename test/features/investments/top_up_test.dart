import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/investments/domain/holdings.dart';
import 'package:financial_management/features/reports/domain/period_report.dart';
import 'package:flutter_test/flutter_test.dart';

final bought = DateTime(2026, 10, 1);
final later = DateTime(2026, 11, 1);

void main() {
  late AppDatabase db;
  late InvestmentRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = InvestmentRepository(db);
  });
  tearDown(() => db.close());

  Future<int> bracelet({double? quantity = 3000}) async {
    await repository.savePurchase(
      InvestmentsCompanion.insert(
        amount: 1000,
        date: bought,
        kind: InvestmentKind.goldMelted,
        quantity: Value(quantity),
      ),
    );
    return (await db.select(db.investments).get()).last.id;
  }

  Future<void> more(int id, int amount, {double? quantity, DateTime? date}) =>
      repository.saveTopUp(
        InvestmentTopUpsCompanion.insert(
          investmentId: id,
          amount: amount,
          date: date ?? later,
          quantity: Value(quantity),
        ),
      );

  Future<Portfolio> held({DateTime? before}) async => portfolioAsOf(
    await db.select(db.investments).get(),
    await db.select(db.investmentSales).get(),
    topUps: await db.select(db.investmentTopUps).get(),
    before: before,
  );

  Future<void> sell(double quantity, {DateTime? date}) => repository.saveSale(
    InvestmentSalesCompanion.insert(
      amount: 1,
      date: date ?? DateTime(2026, 12, 1),
      kind: InvestmentKind.goldMelted,
      quantity: quantity,
    ),
  );

  Matcher refused(TopUpRefusal reason) => throwsA(
    isA<TopUpError>().having((e) => e.reason, 'reason', reason),
  );

  test('more money adds to the same item, on its own date', () async {
    final id = await bracelet();
    await more(id, 200, quantity: 500);
    await more(id, 50);

    final now = await held();
    expect((now.totalCost, now.holdings.single.quantity), (1250, 3500));
    final then = await held(before: later);
    expect((then.totalCost, then.holdings.single.quantity), (1000, 3000));
  });

  test('a bracelet without a weight stays one purchase', () async {
    final id = await bracelet(quantity: null);
    await more(id, 200);

    final now = await held();
    expect((now.totalCost, now.unquantifiedCount), (1200, 1));
    expect(now.unquantifiedCost, 1200);
    await expectLater(
      more(id, 10, quantity: 100),
      refused(TopUpRefusal.noQuantity),
    );
  });

  test('money cannot be added before the purchase', () async {
    final id = await bracelet();
    await expectLater(
      more(id, 200, date: DateTime(2026, 9, 30)),
      refused(TopUpRefusal.beforePurchase),
    );
    await more(id, 200);
    // Nor may the purchase move past what was added to it.
    final row = (await db.select(db.investments).get()).single;
    await expectLater(
      repository.savePurchase(
        row.copyWith(date: DateTime(2026, 11, 2)).toCompanion(true),
      ),
      refused(TopUpRefusal.beforePurchase),
    );
  });

  test('an added weight keeps the purchase what it is', () async {
    final id = await bracelet();
    await more(id, 200, quantity: 500);
    final row = (await db.select(db.investments).get()).single;

    await expectLater(
      repository.savePurchase(
        row.copyWith(quantity: const Value(null)).toCompanion(true),
      ),
      refused(TopUpRefusal.changesItem),
    );
    await expectLater(
      repository.savePurchase(
        row.copyWith(kind: InvestmentKind.goldJewelry).toCompanion(true),
      ),
      refused(TopUpRefusal.changesItem),
    );
  });

  test('what was sold cannot be taken back out of an added weight', () async {
    final id = await bracelet();
    await more(id, 200, quantity: 500);
    await sell(3500);
    final top = (await db.select(db.investmentTopUps).get()).single;

    await expectLater(repository.deleteTopUp(top.id), throwsStateError);
    expect(await db.select(db.investmentTopUps).get(), hasLength(1));
  });

  test('money added after everything was sold is not still held', () async {
    final id = await bracelet();
    await sell(3000, date: DateTime(2026, 10, 15));
    await more(id, 200);

    expect((await held()).totalCost, 0);
  });

  test('deleting the purchase takes the added money with it', () async {
    final id = await bracelet();
    await more(id, 200);
    await repository.deletePurchase(id);

    expect(await db.select(db.investmentTopUps).get(), isEmpty);
  });

  test('the report counts added money when it was paid', () async {
    final id = await bracelet();
    await more(id, 200);

    final entries = investmentEntriesOf(
      await db.select(db.investments).get(),
      const [],
      const [],
      const [],
      topUps: await db.select(db.investmentTopUps).get(),
    );
    expect(
      [for (final e in entries) (e.date, e.amount)],
      [(bought, 1000), (later, 200)],
    );
    expect(entries.last.type, TransactionType.expense);
    expect(entries.last.shareKey, InvestmentKind.goldMelted);
  });
}
