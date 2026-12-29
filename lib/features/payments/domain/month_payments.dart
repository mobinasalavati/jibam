import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/domain/installment_plan.dart';
import '../../recurring/domain/recurring_schedule.dart';

/// Daily and weekly costs come too often to be listed one by one.
bool isFrequent(RecurrenceFrequency frequency) =>
    frequency == RecurrenceFrequency.daily ||
    frequency == RecurrenceFrequency.weekly;

/// One line of a month still to be paid.
sealed class PaymentLine {
  const PaymentLine();
  DateTime get date;
  int get amount;
}

/// A recurring cost: one time of a monthly or yearly rule, or all of a month's
/// times of a daily or weekly one.
class RecurringLine extends PaymentLine {
  const RecurringLine(this.dues);

  /// Oldest first, all of one rule.
  final List<UnpaidDue> dues;

  RecurringTransaction get rule => dues.first.rule;

  @override
  DateTime get date => dues.first.day;

  @override
  int get amount => dues.fold(0, (sum, d) => sum + d.amount);

  /// Those whose day has come.
  List<UnpaidDue> dueBy(DateTime now) => [
    for (final d in dues)
      if (daysUntil(d.day, now) <= 0) d,
  ];
}

class InstallmentLine extends PaymentLine {
  const InstallmentLine(this.state, this.installment, {required this.isNext});
  final DebtState state;
  final Installment installment;

  /// Only the next one of a debt can be paid, as payments cover them in order.
  final bool isNext;

  @override
  DateTime get date => installment.date;

  @override
  int get amount => installment.amount;
}

class PaymentMonth {
  const PaymentMonth(this.month, this.lines);
  final JalaliMonth month;
  final List<PaymentLine> lines;

  int get total => lines.fold(0, (sum, l) => sum + l.amount);
}

/// How many months are offered when no installment goes further.
const _ahead = 12;

/// The last month to show, for the installments of [states].
JalaliMonth lastPaymentMonth(List<DebtState> states, DateTime now) {
  var last = JalaliMonth.of(now);
  for (var k = 1; k < _ahead; k++) {
    last = last.next;
  }
  for (final state in states) {
    for (final i in state.upcoming) {
      final month = JalaliMonth.of(i.date);
      if (month.compareTo(last) > 0) last = month;
    }
  }
  return last;
}

/// What is unpaid, month by month from this one, which holds the late ones too.
List<PaymentMonth> paymentMonths({
  required List<DebtState> states,
  required List<UnpaidDue> unpaid,
  required DateTime now,
}) {
  final current = JalaliMonth.of(now);
  JalaliMonth placed(DateTime date) {
    final month = JalaliMonth.of(date);
    return month.compareTo(current) < 0 ? current : month;
  }

  final lines = <JalaliMonth, List<PaymentLine>>{};
  void add(JalaliMonth month, PaymentLine line) =>
      lines.putIfAbsent(month, () => []).add(line);

  final frequent = <(JalaliMonth, int), List<UnpaidDue>>{};
  for (final due in unpaid) {
    if (isFrequent(due.rule.frequency)) {
      frequent.putIfAbsent((placed(due.day), due.rule.id), () => []).add(due);
    } else {
      add(placed(due.day), RecurringLine([due]));
    }
  }
  for (final MapEntry(key: (month, _), value: dues) in frequent.entries) {
    add(month, RecurringLine(dues));
  }
  for (final state in states) {
    for (var k = 0; k < state.upcoming.length; k++) {
      final i = state.upcoming[k];
      add(placed(i.date), InstallmentLine(state, i, isNext: k == 0));
    }
  }

  final last = lastPaymentMonth(states, now);
  return [
    for (var m = current; m.compareTo(last) <= 0; m = m.next)
      PaymentMonth(
        m,
        (lines[m] ?? [])..sort((a, b) => a.date.compareTo(b.date)),
      ),
  ];
}

/// The name a recurring rule goes by: its note, else its category.
String ruleName(RecurringTransaction rule, Map<int, String> categoryNames) =>
    rule.note.isNotEmpty
    ? rule.note
    : categoryNames[rule.categoryId] ?? 'بدون دسته';

/// A payment made, as the list of this month's shows it. All of a month's
/// payments of one daily or weekly cost are one line.
class PaidLine {
  const PaidLine({
    required this.name,
    required this.date,
    required this.amount,
    this.count = 1,
    this.dues = const [],
    this.transactionId,
    this.investmentPaymentId,
    this.varies = false,
  });

  final String name;

  /// The newest, when there are several.
  final DateTime date;
  final int amount;
  final int count;

  /// The recurring costs paid; empty for an installment.
  final List<RecurringDue> dues;
  final int? transactionId;
  final int? investmentPaymentId;

  /// An installment whose amount differs from month to month.
  final bool varies;
}

/// The recurring costs and installments paid in this month, newest first. Not
/// what was paid before the schedule, or on the day of a purchase: that is
/// part of the buying.
List<PaidLine> paidThisMonth({
  required List<TransactionEntry> transactions,
  required List<InvestmentPayment> investmentPayments,
  required List<DebtState> states,
  required Map<int, String> categoryNames,
  required DateTime now,
  List<RecurringDue> dues = const [],
  List<RecurringTransaction> rules = const [],
}) {
  final month = JalaliMonth.of(now);
  final byDebt = {for (final s in states) s.debt.id: s};
  final dueById = {for (final d in dues) d.id: d};
  final frequent = {
    for (final r in rules)
      if (isFrequent(r.frequency)) r.id,
  };
  final lines = <PaidLine>[];
  final grouped = <int, List<(TransactionEntry, RecurringDue)>>{};

  bool atBuying(int? debtId, DateTime date) {
    final state = byDebt[debtId];
    if (state == null || state.debt.kind == DebtKind.loan) return false;
    return daysUntil(date, state.date) == 0;
  }

  String nameOf(TransactionEntry t) =>
      byDebt[t.debtId]?.name ??
      (t.note.isNotEmpty
          ? t.note
          : categoryNames[t.categoryId] ?? 'بدون دسته');

  for (final t in transactions) {
    if ((t.dueId == null && t.debtId == null) ||
        !month.contains(t.date) ||
        t.beforeSchedule == true ||
        atBuying(t.debtId, t.date)) {
      continue;
    }
    final due = dueById[t.dueId];
    if (due != null && frequent.contains(due.recurringId)) {
      grouped.putIfAbsent(due.recurringId, () => []).add((t, due));
      continue;
    }
    lines.add(
      PaidLine(
        name: nameOf(t),
        date: t.date,
        amount: t.amount,
        dues: [?due],
        transactionId: t.id,
        varies: byDebt[t.debtId]?.debt.installments != null,
      ),
    );
  }
  for (final paid in grouped.values) {
    paid.sort((a, b) => b.$1.date.compareTo(a.$1.date));
    lines.add(
      PaidLine(
        name: nameOf(paid.first.$1),
        date: paid.first.$1.date,
        amount: paid.fold(0, (sum, p) => sum + p.$1.amount),
        count: paid.length,
        dues: [for (final p in paid) p.$2],
      ),
    );
  }
  for (final p in investmentPayments) {
    if (!month.contains(p.date) ||
        p.beforeSchedule == true ||
        atBuying(p.debtId, p.date)) {
      continue;
    }
    lines.add(
      PaidLine(
        name: byDebt[p.debtId]?.name ?? 'قسط',
        date: p.date,
        amount: p.amount,
        investmentPaymentId: p.id,
        varies: byDebt[p.debtId]?.debt.installments != null,
      ),
    );
  }
  return lines..sort((a, b) => b.date.compareTo(a.date));
}

/// The times of one rule set aside in a month.
class SkippedLine {
  const SkippedLine(this.name, this.dues);
  final String name;

  /// Oldest first.
  final List<RecurringDue> dues;

  int get amount => dues.fold(0, (sum, d) => sum + d.amount);
  DateTime get day => dayOfKey(dues.first.day);
}

/// What was set aside of the costs of [month], by each due's own day. [late]
/// adds those of the month before, which this month shows while unpaid.
List<SkippedLine> skippedIn(
  JalaliMonth month, {
  required List<RecurringDue> dues,
  required List<RecurringTransaction> rules,
  required Set<int> paidDueIds,
  required Map<int, String> categoryNames,
  bool late = false,
}) {
  final byId = {for (final r in rules) r.id: r};
  final single = <SkippedLine>[];
  final grouped = <int, List<RecurringDue>>{};
  final sorted = [...dues]..sort((a, b) => a.day.compareTo(b.day));
  for (final due in sorted) {
    final rule = byId[due.recurringId];
    if (rule == null ||
        !due.skipped ||
        paidDueIds.contains(due.id) ||
        !(month.contains(dayOfKey(due.day)) ||
            late && month.previous.contains(dayOfKey(due.day)))) {
      continue;
    }
    if (isFrequent(rule.frequency)) {
      grouped.putIfAbsent(rule.id, () => []).add(due);
    } else {
      single.add(SkippedLine(ruleName(rule, categoryNames), [due]));
    }
  }
  return [
    ...single,
    for (final MapEntry(key: id, value: own) in grouped.entries)
      SkippedLine(ruleName(byId[id]!, categoryNames), own),
  ]..sort((a, b) => a.day.compareTo(b.day));
}

/// A recurring cost to bring to the user's eye.
class RecurringReminder {
  const RecurringReminder(this.first, this.daysLeft, this.dueCount);
  final UnpaidDue first;
  final int daysLeft;

  /// How many of its times have come and are unpaid.
  final int dueCount;
}

/// One for each rule: monthly and yearly from [reminderDays] before, daily and
/// weekly on the day.
List<RecurringReminder> recurringReminders(
  List<UnpaidDue> unpaid,
  DateTime now,
) {
  final byRule = <int, List<UnpaidDue>>{};
  for (final due in unpaid) {
    byRule.putIfAbsent(due.rule.id, () => []).add(due);
  }
  return [
    for (final dues in byRule.values)
      if (daysUntil(dues.first.day, now) case final left
          when left <= (isFrequent(dues.first.rule.frequency) ? 0 : reminderDays))
        RecurringReminder(
          dues.first,
          left,
          dues.where((d) => daysUntil(d.day, now) <= 0).length,
        ),
  ]..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
}
