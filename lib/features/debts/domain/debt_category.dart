import '../../../core/database/database.dart';
import 'debt_math.dart';

/// The three ways something is owed in installments.
enum DebtCategory { loans, purchases, services }

/// The debts of [all] that belong to [category]; each is in one only.
List<DebtState> inCategory(DebtCategory category, List<DebtState> all) => [
  for (final s in all)
    if (_categoryOf(s.debt) == category) s,
];

DebtCategory _categoryOf(Debt debt) => debt.kind == DebtKind.loan
    ? DebtCategory.loans
    : debt.serviceId != null
    ? DebtCategory.services
    : DebtCategory.purchases;

/// What a category card says. [thisMonth] is null when nothing is scheduled.
({int left, int? thisMonth, int overdue}) categorySummary(
  List<DebtState> states,
) {
  var left = 0, month = 0, overdue = 0;
  var scheduled = false;
  for (final state in states) {
    if (state.remaining > 0) left += state.remaining;
    if (state.upcoming.isNotEmpty) scheduled = true;
    month += state.dueByMonthEnd;
    overdue += state.overdue;
  }
  return (left: left, thisMonth: scheduled ? month : null, overdue: overdue);
}

/// The first installment still owed among [states]; null without one.
DateTime? nearestDue(Iterable<DebtState> states) {
  DateTime? nearest;
  for (final state in states) {
    final due = state.remaining > 0 ? state.nextDue : null;
    if (due != null && (nearest == null || due.isBefore(nearest))) {
      nearest = due;
    }
  }
  return nearest;
}

/// [items] with the nearest day first; those without one keep their order, last.
List<T> nearestFirst<T>(List<T> items, DateTime? Function(T) due) {
  final order = List.generate(items.length, (i) => i)
    ..sort((a, b) {
      final first = due(items[a]), second = due(items[b]);
      final byDate = first == null || second == null
          ? (first == null ? 1 : 0) - (second == null ? 1 : 0)
          : first.compareTo(second);
      return byDate != 0 ? byDate : a - b;
    });
  return [for (final i in order) items[i]];
}
