import '../../../core/utils/currency_format.dart';

/// One cost of an outing. People are int keys; a null share means "equal".
class CostSplit {
  const CostSplit({
    required this.payer,
    required this.amount,
    required this.shares,
  });

  final int payer;
  final int amount;
  final Map<int, int?> shares;
}

typedef Transfer = ({int from, int to, int amount});

/// What each participant of one cost owes, in the order of [people].
///
/// Null when the amount is not positive, a typed share is negative, the typed
/// shares cannot make the amount, or there is no participant.
Map<int, int>? costShares(List<int> people, CostSplit cost) {
  final participants = [
    for (final person in people)
      if (cost.shares.containsKey(person)) person,
  ];
  if (cost.amount <= 0 || participants.isEmpty) return null;

  final automatic = <int>[];
  var rest = cost.amount;
  for (final person in participants) {
    final typed = cost.shares[person];
    if (typed == null) {
      automatic.add(person);
    } else if (typed < 0) {
      return null;
    } else {
      rest -= typed;
    }
  }
  if (rest < 0 || (automatic.isEmpty && rest != 0)) return null;

  final each = automatic.isEmpty
      ? 0
      : rest ~/ (automatic.length * moneyStep) * moneyStep;
  final leftover = automatic.isEmpty ? 0 : rest - each * automatic.length;
  final extra = automatic.contains(cost.payer)
      ? cost.payer
      : automatic.firstOrNull;
  return {
    for (final person in participants)
      person: cost.shares[person] ?? each + (person == extra ? leftover : 0),
  };
}

/// What each person used, over all the costs.
Map<int, int> shareTotals(List<int> people, List<CostSplit> costs) {
  final totals = {for (final person in people) person: 0};
  for (final cost in costs) {
    costShares(people, cost)?.forEach((person, share) {
      totals[person] = totals[person]! + share;
    });
  }
  return totals;
}

/// Who pays whom so that everyone ends at zero: the largest debtor pays the
/// largest creditor, ties going to the earlier person.
List<Transfer> outingTransfers(List<int> people, List<CostSplit> costs) {
  final balance = {for (final person in people) person: 0};
  for (final cost in costs) {
    final shares = costShares(people, cost);
    if (shares == null) continue;
    balance[cost.payer] = balance[cost.payer]! + cost.amount;
    shares.forEach((person, share) {
      balance[person] = balance[person]! - share;
    });
  }

  final transfers = <Transfer>[];
  while (true) {
    var from = people.first;
    var to = people.first;
    for (final person in people) {
      if (balance[person]! < balance[from]!) from = person;
      if (balance[person]! > balance[to]!) to = person;
    }
    final owes = -balance[from]!;
    if (owes <= 0) return transfers;
    final amount = owes < balance[to]! ? owes : balance[to]!;
    transfers.add((from: from, to: to, amount: amount));
    balance[from] = balance[from]! + amount;
    balance[to] = balance[to]! - amount;
  }
}

/// What is left between [me] and [x] after what was already paid.
///
/// Positive: [x] still owes me. Negative: I owe [x].
int remainingWith(
  List<Transfer> transfers, {
  required int me,
  required int x,
  required int received,
  required int paidOut,
}) {
  var remaining = paidOut - received;
  for (final t in transfers) {
    if (t.from == x && t.to == me) remaining += t.amount;
    if (t.from == me && t.to == x) remaining -= t.amount;
  }
  return remaining;
}
