import '../../../core/database/database.dart';
import '../../../core/finance/finance_calculator.dart';
import 'report_period.dart';

/// The icon of the categories that "without gold" leaves out.
const goldIcon = 'gold';

class CategoryShare {
  const CategoryShare({
    required this.id,
    required this.name,
    required this.amount,
    required this.percent,
    required this.previous,
  });
  final int id;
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
  final List<TransactionEntry> entries;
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
    required this.hasGold,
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
  final List<TransactionEntry> entries;
  final List<TransactionEntry> largest;

  /// Whether the period holds gold, left out or not.
  final bool hasGold;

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
  bool withoutGold = false,
}) {
  final gold = {
    for (final c in categories)
      if (c.icon == goldIcon) c.id,
  };
  final running = period.contains(now);
  final elapsed = running
      ? daysBetween(period.start, now) + 1
      : period.days;

  bool counted(TransactionEntry t) =>
      t.type != TransactionType.transfer &&
      !(withoutGold && gold.contains(t.categoryId));

  final inPeriod = [
    for (final t in transactions)
      if (period.contains(t.date)) t,
  ];
  int sum(Iterable<TransactionEntry> entries, TransactionType of) => entries
      .where((t) => t.type == of)
      .fold(0, (total, t) => total + t.amount);

  final shown = inPeriod.where(counted).toList();
  final entries = [
    for (final t in shown)
      if (t.type == type) t,
  ]..sort((a, b) => b.date.compareTo(a.date));

  final before = period.previous;
  final cut = DateTime(
    before.start.year,
    before.start.month,
    before.start.day + elapsed,
  );
  final previous = [
    for (final t in transactions)
      if (t.type == type &&
          counted(t) &&
          before.contains(t.date) &&
          (!running || t.date.isBefore(cut)))
        t,
  ];

  Map<int, int> byCategory(List<TransactionEntry> list) {
    final totals = <int, int>{};
    for (final t in list) {
      if (t.categoryId case final id?) {
        totals[id] = (totals[id] ?? 0) + t.amount;
      }
    }
    return totals;
  }

  final totals = byCategory(entries).entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final earlier = byCategory(previous);
  final percents = calculatePercentages([for (final t in totals) t.value]);
  final names = {for (final c in categories) c.id: c.name};

  return PeriodReport(
    period: period,
    type: type,
    income: sum(shown, TransactionType.income),
    expense: sum(shown, TransactionType.expense),
    previousTotal: sum(previous, type),
    dailyAverage: sum(entries, type) ~/ (elapsed < 1 ? 1 : elapsed),
    categories: [
      for (var i = 0; i < totals.length; i++)
        CategoryShare(
          id: totals[i].key,
          name: names[totals[i].key] ?? '؟',
          amount: totals[i].value,
          percent: percents[i],
          previous: earlier[totals[i].key] ?? 0,
        ),
    ],
    buckets: [
      for (final bucket in period.buckets)
        _bucket(bucket, entries),
    ],
    entries: entries,
    largest: ([...entries]..sort((a, b) => b.amount.compareTo(a.amount)))
        .take(5)
        .toList(),
    hasGold: inPeriod.any(
      (t) => t.type == type && gold.contains(t.categoryId),
    ),
  );
}

BucketTotal _bucket(Bucket bucket, List<TransactionEntry> entries) {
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
