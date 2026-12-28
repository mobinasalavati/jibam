import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../claims/domain/claim_math.dart';
import '../data/outing_repository.dart';
import '../domain/outing_math.dart';

/// An outing with its rows in entry order.
class OutingView {
  const OutingView({
    required this.outing,
    required this.people,
    required this.costs,
    required this.shares,
  });

  final Outing outing;
  final List<OutingPerson> people;
  final List<OutingCost> costs;

  /// Those of [costs] only.
  final List<OutingShare> shares;

  List<int> get ids => [for (final p in people) p.id];
  int get total => costs.fold(0, (sum, c) => sum + c.amount);
  String nameOf(int personId) =>
      people.firstWhere((p) => p.id == personId).name;

  List<OutingShare> sharesOf(OutingCost cost) => [
    for (final s in shares)
      if (s.costId == cost.id) s,
  ];

  List<CostSplit> get splits => [
    for (final cost in costs)
      CostSplit(
        payer: cost.payerId,
        amount: cost.amount,
        shares: {for (final s in sharesOf(cost)) s.personId: s.amount},
      ),
  ];

  /// What is stored, ready to be saved again with a change.
  OutingDraft toDraft() {
    int indexOf(int personId) => people.indexWhere((p) => p.id == personId);
    return OutingDraft(
      title: outing.title,
      date: outing.date,
      categoryId: outing.categoryId,
      people: [for (final p in people) PersonDraft(p.name, id: p.id)],
      costs: [
        for (final cost in costs)
          CostDraft(
            payer: indexOf(cost.payerId),
            amount: cost.amount,
            note: cost.note,
            shares: {
              for (final s in sharesOf(cost)) indexOf(s.personId): s.amount,
            },
          ),
      ],
    );
  }

  /// The claims that came from this outing.
  List<ClaimState> claimsOf(List<ClaimState> claims) {
    final own = ids.toSet();
    return [
      for (final state in claims)
        if (own.contains(state.claim.outingPersonId)) state,
    ];
  }
}

final _latin = RegExp('[A-Za-z]');

/// «[first][between][second][rest]», read right to left wherever it is shown:
/// a Latin name would otherwise turn the line, and the arrow, around.
String _line(String first, String between, String second, String rest) {
  if (!_latin.hasMatch(first) && !_latin.hasMatch(second)) {
    return '$first$between$second$rest';
  }
  // A right-to-left mark, and each name isolated from its surroundings.
  return '\u200F\u2068$first\u2069$between\u2068$second\u2069$rest';
}

/// Who still pays whom: between me and a friend what is left after settling,
/// between friends what the costs say.
List<String> outingLines(
  OutingView view,
  List<ClaimState> claims, {
  String Function(int) amount = formatToman,
}) {
  final me = view.people.firstWhere((p) => p.isMe);
  final transfers = outingTransfers(view.ids, view.splits);
  final mine = <String>[];
  for (final friend in view.people) {
    if (friend.isMe) continue;
    var received = 0;
    var paidOut = 0;
    for (final state in claims) {
      if (state.claim.outingPersonId != friend.id) continue;
      if (state.claim.direction == ClaimDirection.theyOwe) {
        received += state.paid;
      } else {
        paidOut += state.paid;
      }
    }
    final between = transfers.any(
      (t) =>
          (t.from == me.id && t.to == friend.id) ||
          (t.to == me.id && t.from == friend.id),
    );
    if (!between && received == 0 && paidOut == 0) continue;
    final left = remainingWith(
      transfers,
      me: me.id,
      x: friend.id,
      received: received,
      paidOut: paidOut,
    );
    mine.add(
      left == 0
          ? _line(friend.name, ' و ', me.name, ': تسویه شد')
          : left > 0
          ? _line(friend.name, ' ← ', me.name, ': ${amount(left)}')
          : _line(me.name, ' ← ', friend.name, ': ${amount(-left)}'),
    );
  }
  return [
    ...mine,
    for (final t in transfers)
      if (t.from != me.id && t.to != me.id)
        _line(
          view.nameOf(t.from),
          ' ← ',
          view.nameOf(t.to),
          ': ${amount(t.amount)}',
        ),
  ];
}

/// The text that is copied and sent to the friends.
String outingText(OutingView view, List<ClaimState> claims) =>
    [view.outing.title, ...outingLines(view, claims)].join('\n');
