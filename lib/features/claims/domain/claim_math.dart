import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';

/// Where one claim stands. [payments] are oldest first.
class ClaimState {
  const ClaimState(this.claim, this.payments);
  final Claim claim;
  final List<ClaimPayment> payments;

  int get paid => payments.fold(0, (sum, p) => sum + p.amount);
  int get remaining => claim.amount - paid;

  /// Each settlement with what was still left after it.
  List<({ClaimPayment payment, int left})> get history {
    var left = claim.amount;
    return [for (final p in payments) (payment: p, left: left -= p.amount)];
  }
}

List<ClaimState> claimStates({
  required List<Claim> claims,
  required List<ClaimPayment> payments,
}) => [
  for (final claim in claims)
    ClaimState(
      claim,
      [
        for (final p in payments)
          if (p.claimId == claim.id) p,
      ]..sort((a, b) => a.date.compareTo(b.date)),
    ),
];

/// What is left on each side. The two are never netted.
({int owedToMe, int iOwe}) claimTotals(List<ClaimState> states) {
  var owedToMe = 0;
  var iOwe = 0;
  for (final s in states) {
    if (s.claim.direction == ClaimDirection.theyOwe) {
      owedToMe += s.remaining;
    } else {
      iOwe += s.remaining;
    }
  }
  return (owedToMe: owedToMe, iOwe: iOwe);
}

/// One group per person, spelled as in their newest claim, newest first.
List<({String person, List<ClaimState> states})> byPerson(
  List<ClaimState> open,
) {
  final newestFirst = [...open]
    ..sort((a, b) {
      final byDate = b.claim.date.compareTo(a.claim.date);
      return byDate != 0 ? byDate : b.claim.id.compareTo(a.claim.id);
    });
  final groups = <String, ({String person, List<ClaimState> states})>{};
  for (final s in newestFirst) {
    groups
        .putIfAbsent(
          foldName(s.claim.person),
          () => (person: s.claim.person, states: []),
        )
        .states
        .add(s);
  }
  return groups.values.toList();
}
