import '../../../core/utils/currency_format.dart';
import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';
import '../../investments/domain/investment_labels.dart';
import '../../transactions/domain/money_log.dart';
import 'report_period.dart';

/// One row of a report: a transaction, or an investment bought or sold.
sealed class ReportEntry {
  DateTime get date;

  /// When it was typed in, if that is known.
  DateTime? get enteredAt;
  int get amount;
  TransactionType get type;

  /// What it is a share of: a category id or an [InvestmentKind], which
  /// never equal each other. Null for a transaction without a category.
  Object? get shareKey;
}

class TransactionReportEntry extends ReportEntry {
  TransactionReportEntry(this.entry);
  final TransactionEntry entry;
  @override
  DateTime get date => entry.date;
  @override
  DateTime? get enteredAt => entry.enteredAt;
  @override
  int get amount => entry.amount;
  @override
  TransactionType get type => entry.type;
  @override
  Object? get shareKey => entry.categoryId;
}

/// Money put into an investment, counted like an expense.
class PurchaseReportEntry extends ReportEntry {
  PurchaseReportEntry(this.purchase, {this.counted});
  final Investment purchase;

  /// What was paid when it was bought, if it was bought in installments.
  final int? counted;
  @override
  DateTime get date => purchase.date;
  @override
  DateTime? get enteredAt => purchase.enteredAt;
  @override
  int get amount => counted ?? purchase.amount;
  @override
  TransactionType get type => TransactionType.expense;
  @override
  Object get shareKey => purchase.kind;
}

/// A later payment for an investment bought in installments, counted on its
/// own date.
class InstallmentReportEntry extends ReportEntry {
  InstallmentReportEntry(this.payment, this.purchase, this.debt);
  final InvestmentPayment payment;
  final Investment purchase;
  final Debt debt;
  @override
  DateTime get date => payment.date;
  @override
  DateTime? get enteredAt => payment.enteredAt;
  @override
  int get amount => payment.amount;
  @override
  TransactionType get type => TransactionType.expense;
  @override
  Object get shareKey => purchase.kind;
}

/// More money for a purchase made earlier, counted on its own date.
class TopUpReportEntry extends ReportEntry {
  TopUpReportEntry(this.topUp, this.purchase);
  final InvestmentTopUp topUp;
  final Investment purchase;
  @override
  DateTime get date => topUp.date;
  @override
  DateTime? get enteredAt => topUp.enteredAt;
  @override
  int get amount => topUp.amount;
  @override
  TransactionType get type => TransactionType.expense;
  @override
  Object get shareKey => purchase.kind;
}

/// The money that went into and came out of investments, as it moved: an
/// installment purchase counts what was paid, when it was paid.
List<ReportEntry> investmentEntriesOf(
  List<Investment> investments,
  List<InvestmentSale> sales,
  List<Debt> debts,
  List<InvestmentPayment> payments, {
  List<InvestmentTopUp> topUps = const [],
}) {
  final byInvestment = {
    for (final d in debts)
      if (d.investmentId != null) d.investmentId!: d,
  };
  final byId = {for (final d in debts) d.id: d};
  final purchases = {for (final p in investments) p.id: p};
  return [
    for (final p in investments)
      if (byInvestment[p.id] case final debt?) ...[
        if (debt.paidBefore > 0)
          PurchaseReportEntry(p, counted: debt.paidBefore),
      ] else
        PurchaseReportEntry(p),
    for (final payment in payments)
      if (byId[payment.debtId] case final debt?)
        if (purchases[debt.investmentId] case final purchase?)
          InstallmentReportEntry(payment, purchase, debt),
    for (final t in topUps)
      if (purchases[t.investmentId] case final purchase?)
        TopUpReportEntry(t, purchase),
    for (final s in sales) SaleReportEntry(s),
  ];
}

/// Money a sale brought back, counted like income.
class SaleReportEntry extends ReportEntry {
  SaleReportEntry(this.sale);
  final InvestmentSale sale;
  @override
  DateTime get date => sale.date;
  @override
  DateTime? get enteredAt => sale.enteredAt;
  @override
  int get amount => sale.amount;
  @override
  TransactionType get type => TransactionType.income;
  @override
  Object get shareKey => sale.kind;
}

class CategoryShare {
  const CategoryShare({
    required this.key,
    required this.name,
    required this.amount,
    required this.percent,
    required this.previous,
  });

  /// The [ReportEntry.shareKey] of its entries.
  final Object key;
  final String name;
  final int amount;
  final int percent;

  /// What the same category came to in the period before.
  final int previous;
}

class BucketTotal {
  const BucketTotal(this.bucket, this.amount, this.entries);
  final Bucket bucket;
  final int amount;
  final List<ReportEntry> entries;
}

/// What one period says about either expenses or income.
class PeriodReport {
  const PeriodReport({
    required this.period,
    required this.type,
    required this.income,
    required this.expense,
    required this.previousTotal,
    required this.dailyAverage,
    required this.categories,
    required this.buckets,
    required this.entries,
    required this.largest,
    required this.hasInvestments,
  });
  final ReportPeriod period;
  final TransactionType type;
  final int income;
  final int expense;

  /// Of [type], up to the same day of the period before while this one runs.
  final int previousTotal;
  final int dailyAverage;

  /// Largest first.
  final List<CategoryShare> categories;
  final List<BucketTotal> buckets;

  /// Of [type], newest first.
  final List<ReportEntry> entries;
  final List<ReportEntry> largest;

  /// Whether something was bought or sold in the period, counted or not.
  final bool hasInvestments;

  int get total => type == TransactionType.income ? income : expense;
}

/// How much more, or less, [now] is than [before] in whole percent. Null when
/// there is nothing to compare with.
int? changePercent(int now, int before) =>
    before == 0 ? null : ((now - before) * 100 / before).round();

PeriodReport buildPeriodReport({
  required ReportPeriod period,
  required DateTime now,
  required List<TransactionEntry> transactions,
  required List<Category> categories,
  TransactionType type = TransactionType.expense,
  List<Investment> investments = const [],
  List<InvestmentSale> sales = const [],
  List<Debt> debts = const [],
  List<InvestmentPayment> investmentPayments = const [],
  List<InvestmentTopUp> investmentTopUps = const [],
  bool withInvestments = false,
}) {
  final running = period.contains(now);
  final elapsed = running ? daysBetween(period.start, now) + 1 : period.days;

  // In the order the other lists show: the newest day first, and within a day
  // the last entered first.
  final all = moneyLog(
    [
      for (final t in transactions)
        if (t.type != TransactionType.transfer) t,
    ],
    withInvestments
        ? investmentEntriesOf(
            investments,
            sales,
            debts,
            investmentPayments,
            topUps: investmentTopUps,
          )
        : const [],
  );
  final inPeriod = [
    for (final e in all)
      if (period.contains(e.date)) e,
  ];
  int sum(Iterable<ReportEntry> entries, TransactionType of) => entries
      .where((e) => e.type == of)
      .fold(0, (total, e) => total + e.amount);

  final entries = [
    for (final e in inPeriod)
      if (e.type == type) e,
  ];

  final before = period.previous;
  final cut = DateTime(
    before.start.year,
    before.start.month,
    before.start.day + elapsed,
  );
  final previous = [
    for (final e in all)
      if (e.type == type &&
          before.contains(e.date) &&
          (!running || e.date.isBefore(cut)))
        e,
  ];

  Map<Object, int> byShare(List<ReportEntry> list) {
    final totals = <Object, int>{};
    for (final e in list) {
      if (e.shareKey case final key?) {
        totals[key] = (totals[key] ?? 0) + e.amount;
      }
    }
    return totals;
  }

  final totals = byShare(entries).entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final earlier = byShare(previous);
  final percents = calculatePercentages([for (final t in totals) t.value]);
  final names = <Object, String>{
    for (final c in categories) c.id: c.name,
    for (final kind in InvestmentKind.values) kind: kindName(kind),
  };

  return PeriodReport(
    period: period,
    type: type,
    income: sum(inPeriod, TransactionType.income),
    expense: sum(inPeriod, TransactionType.expense),
    previousTotal: sum(previous, type),
    dailyAverage:
        sum(entries, type) ~/
        ((elapsed < 1 ? 1 : elapsed) * moneyStep) *
        moneyStep,
    categories: [
      for (var i = 0; i < totals.length; i++)
        CategoryShare(
          key: totals[i].key,
          name: names[totals[i].key] ?? '؟',
          amount: totals[i].value,
          percent: percents[i],
          previous: earlier[totals[i].key] ?? 0,
        ),
    ],
    buckets: [for (final bucket in period.buckets) _bucket(bucket, entries)],
    entries: entries,
    largest: ([
      ...entries,
    ]..sort((a, b) => b.amount.compareTo(a.amount))).take(5).toList(),
    hasInvestments:
        investments.any((p) => period.contains(p.date)) ||
        sales.any((s) => period.contains(s.date)) ||
        investmentPayments.any((p) => period.contains(p.date)) ||
        investmentTopUps.any((t) => period.contains(t.date)),
  );
}

BucketTotal _bucket(Bucket bucket, List<ReportEntry> entries) {
  final inside = [
    for (final t in entries)
      if (bucket.contains(t.date)) t,
  ];
  return BucketTotal(
    bucket,
    inside.fold(0, (total, t) => total + t.amount),
    inside,
  );
}
