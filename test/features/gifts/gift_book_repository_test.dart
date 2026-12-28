import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/gifts/data/gift_repository.dart';
import 'package:financial_management/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final day = DateTime(2026, 11, 1);

void main() {
  late AppDatabase db;
  late GiftRepository gifts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    gifts = GiftRepository(db);
  });
  tearDown(() => db.close());

  GiftsCompanion got({
    int? amount,
    InvestmentKind? kind,
    CoinType? coinType,
    double? quantity,
    bool toInvestments = false,
    DateTime? date,
    bool undated = false,
  }) => GiftsCompanion.insert(
    person: 'مریم',
    title: 'هدیه',
    source: GiftSource.received,
    date: Value(undated ? null : date ?? day),
    amount: Value(amount),
    kind: Value(kind),
    coinType: Value(coinType),
    quantity: Value(quantity),
    toInvestments: Value(toInvestments),
  );

  Future<List<TransactionEntry>> entries() =>
      db.select(db.transactionEntries).get();
  Future<Gift> only() async => (await db.select(db.gifts).get()).single;

  /// The saved gift with [change] written over it.
  Future<void> edit(GiftsCompanion change) async => gifts.save(
    change.copyWith(id: Value((await only()).id)),
  );

  test('cash adds one «هدیه» income', () async {
    await gifts.save(got(amount: 500));

    final entry = (await entries()).single;
    expect(
      (entry.type, entry.amount, entry.date, entry.note, entry.giftId),
      (TransactionType.income, 500, day, 'هدیه از مریم', (await only()).id),
    );
    final category = (await db.select(db.categories).get()).firstWhere(
      (c) => c.id == entry.categoryId,
    );
    expect((category.name, category.kind), ('هدیه', CategoryKind.income));
  });

  test('editing cash rewrites that income and deleting removes it', () async {
    await gifts.save(got(amount: 500));
    await edit(got(amount: 700));
    expect((await entries()).single.amount, 700);

    await gifts.delete((await only()).id);
    expect(await entries(), isEmpty);
  });

  test('the income cannot be edited or deleted from transactions', () async {
    await gifts.save(got(amount: 500));
    final entry = (await entries()).single;
    final repository = TransactionRepository(db);

    await expectLater(
      repository.update(entry.copyWith(amount: 1)),
      throwsStateError,
    );
    await expectLater(repository.delete(entry.id), throwsStateError);
    expect((await entries()).single.amount, 500);
  });

  test('creates the income category when it is missing', () async {
    await (db.delete(
      db.categories,
    )..where((c) => c.kind.equalsValue(CategoryKind.income))).go();

    await gifts.save(got(amount: 500));

    final entry = (await entries()).single;
    final category = (await db.select(db.categories).get()).firstWhere(
      (c) => c.id == entry.categoryId,
    );
    expect((category.name, category.kind), ('هدیه', CategoryKind.income));
  });

  test('the kind of a received gift cannot change', () async {
    await gifts.save(got(amount: 500));
    await expectLater(edit(got()), throwsStateError);
    await gifts.delete((await only()).id);

    await gifts.save(got());
    await expectLater(
      edit(
        got(
          kind: InvestmentKind.coin,
          coinType: CoinType.quarter,
          quantity: 1,
        ),
      ),
      throwsStateError,
    );
    await gifts.delete((await only()).id);

    await gifts.save(
      got(kind: InvestmentKind.coin, coinType: CoinType.quarter, quantity: 1),
    );
    await expectLater(
      edit(got(kind: InvestmentKind.goldMelted, quantity: 1000)),
      throwsStateError,
    );
    await gifts.delete((await only()).id);

    await gifts.save(got(kind: InvestmentKind.goldMelted, quantity: 1000));
    await edit(got(kind: InvestmentKind.goldJewelry, quantity: 1000));
    expect((await only()).kind, InvestmentKind.goldJewelry);
  });

  test('refuses an incomplete received gift', () async {
    for (final row in [
      got(undated: true),
      got(kind: InvestmentKind.coin, quantity: 1),
      got(kind: InvestmentKind.goldMelted, quantity: 0),
      got(toInvestments: true),
    ]) {
      await expectLater(gifts.save(row), throwsArgumentError);
    }
    expect(await db.select(db.gifts).get(), isEmpty);
    expect(await entries(), isEmpty);
  });
}
