import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:financial_management/core/calendar/jalali_month.dart';
import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/core/database/database_provider.dart';
import 'package:financial_management/core/time/now_provider.dart';
import 'package:financial_management/features/home/presentation/home_screen.dart';
import 'package:financial_management/features/transactions/presentation/transaction_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens the form the way the app does, so the snack bar outlives it.
class _Host extends StatelessWidget {
  const _Host({this.entry});
  final TransactionEntry? entry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TransactionFormScreen(entry: entry)),
      ),
      child: const Text('open'),
    ),
  );
}

void main() {
  late AppDatabase db;
  late int accountId;
  late Category food;

  setUp(() async {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    accountId = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(
            name: 'کیف پول',
            type: AccountType.cash,
            openingBalance: const Value(0),
          ),
        );
    food = (await db.select(db.categories).get()).firstWhere(
      (c) => c.kind == CategoryKind.expense,
    );
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            categoryId: Value(food.id),
            monthlyLimit: const Value(1000),
          ),
        );
  });

  tearDown(() => db.close());

  Future<TransactionEntry> addExpense(int amount, DateTime date) async {
    final id = await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: amount,
            date: date,
            accountId: accountId,
            categoryId: Value(food.id),
            type: TransactionType.expense,
          ),
        );
    return (db.select(
      db.transactionEntries,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget home, {
    DateTime Function()? now,
  }) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        databaseProviderOverride(db),
        if (now != null) nowProvider.overrideWith((ref) => now()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> editAmount(
    WidgetTester tester,
    TransactionEntry entry,
    String amount,
  ) async {
    await pump(tester, _Host(entry: entry));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, amount);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsNothing);
  }

  String monthName(DateTime date) => JalaliMonth.of(date).name;

  testWidgets('crossing the limit warns, naming the month of the entry', (
    tester,
  ) async {
    final date = DateTime(2026, 3, 1);
    final entry = await addExpense(500, date);

    await editAmount(tester, entry, '1500');

    expect(
      find.textContaining(
        'در ${monthName(date)}، 500 تومان از سقف بیشتر شده است.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('روز پس‌انداز'), findsNothing);
  });

  testWidgets('this month over the limit also says what it costs a goal', (
    tester,
  ) async {
    final now = DateTime.now();
    await db
        .into(db.goals)
        .insert(
          GoalsCompanion.insert(
            name: 'خانه',
            targetAmount: 3000,
            targetDate: now,
          ),
        );
    await db
        .into(db.savingPlans)
        .insert(
          SavingPlansCompanion.insert(id: const Value(1), monthly: 3000),
        );
    final entry = await addExpense(500, now);

    await editAmount(tester, entry, '1500');

    expect(find.textContaining('معادل حدود 5 روز'), findsOneWidget);
  });

  testWidgets('the worked out saving counts too', (tester) async {
    final now = DateTime.now();
    final last = JalaliMonth.of(now).previous.start;
    await db
        .into(db.investments)
        .insert(
          InvestmentsCompanion.insert(
            amount: 3000,
            date: last,
            kind: InvestmentKind.goldMelted,
            quantity: const Value(100),
          ),
        );
    final entry = await addExpense(500, now);

    await editAmount(tester, entry, '1500');

    expect(find.textContaining('معادل حدود 5 روز'), findsOneWidget);
  });

  testWidgets('editing back under the limit says nothing', (tester) async {
    final entry = await addExpense(1500, DateTime.now());

    await editAmount(tester, entry, '100');

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('correcting the amount takes the old warning away', (
    tester,
  ) async {
    final entry = await addExpense(500, DateTime.now());
    await editAmount(tester, entry, '1500');
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '100');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('income and transfers never warn', (tester) async {
    await addExpense(1500, DateTime.now());
    final id = await db
        .into(db.transactionEntries)
        .insert(
          TransactionEntriesCompanion.insert(
            amount: 100,
            date: DateTime.now(),
            accountId: accountId,
            type: TransactionType.income,
            categoryId: Value(
              (await db.select(db.categories).get())
                  .firstWhere((c) => c.kind == CategoryKind.income)
                  .id,
            ),
          ),
        );
    final income = await (db.select(
      db.transactionEntries,
    )..where((t) => t.id.equals(id))).getSingle();

    await editAmount(tester, income, '900');

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('home warns about this month only', (tester) async {
    final now = DateTime.now();
    await addExpense(1500, now);
    var current = now;
    final container = await pump(
      tester,
      const HomeScreen(),
      now: () => current,
    );
    expect(find.textContaining('از سقف بیشتر شده است'), findsOneWidget);

    current = now.add(const Duration(days: 40));
    container.invalidate(nowProvider);
    await tester.pumpAndSettle();

    expect(find.textContaining('از سقف بیشتر شده است'), findsNothing);
  });
}
