import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/investments/data/investment_repository.dart';
import 'package:financial_management/features/investments/domain/quantity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late InvestmentRepository repository;

  InvestmentsCompanion purchase({
    int? id,
    InvestmentKind kind = InvestmentKind.goldMelted,
  }) => InvestmentsCompanion.insert(
    id: id == null ? const Value.absent() : Value(id),
    amount: 100,
    date: DateTime(2026, 1, 1),
    kind: kind,
    quantity: const Value(10),
  );

  InvestmentSalesCompanion sale(double quantity) =>
      InvestmentSalesCompanion.insert(
        amount: 50,
        date: DateTime(2026, 1, 2),
        kind: InvestmentKind.goldMelted,
        quantity: quantity,
      );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = InvestmentRepository(db);
  });
  tearDown(() => db.close());

  Future<(List<Investment>, List<InvestmentSale>)> all() async => (
    await db.select(db.investments).get(),
    await db.select(db.investmentSales).get(),
  );

  test('a change that leaves a sale without its gold is refused', () async {
    await repository.savePurchase(purchase());
    final id = (await db.select(db.investments).getSingle()).id;
    await repository.saveSale(sale(6));
    final before = await all();

    await expectLater(repository.saveSale(sale(5)), throwsStateError);
    await expectLater(repository.deletePurchase(id), throwsStateError);
    await expectLater(
      repository.savePurchase(
        purchase(id: id, kind: InvestmentKind.goldJewelry),
      ),
      throwsStateError,
    );

    final after = await all();
    expect(after.$1, before.$1);
    expect(after.$2, before.$2);
  });

  test('a save with an id replaces that row', () async {
    await repository.savePurchase(purchase());
    final id = (await db.select(db.investments).getSingle()).id;

    await repository.savePurchase(
      purchase(id: id, kind: InvestmentKind.goldJewelry),
    );

    expect(
      (await db.select(db.investments).getSingle()).kind,
      InvestmentKind.goldJewelry,
    );
  });

  test('quantities are read in Persian too', () {
    expect(parseQuantity('۱۲٫۵'), 12.5);
    expect(parseQuantity('0'), isNull);
    expect(parseQuantity('1,5'), isNull);
    expect(parseQuantity('Infinity'), isNull);
    expect(wholeQuantity(1.001 * 1000), 1001);
    expect(wholeQuantity(1234.5), isNull);
  });
}
