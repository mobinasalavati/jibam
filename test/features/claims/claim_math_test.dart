import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/claims/domain/claim_math.dart';
import 'package:flutter_test/flutter_test.dart';

Claim claim(
  int id,
  String person,
  int amount, {
  ClaimDirection direction = ClaimDirection.theyOwe,
  int day = 1,
}) => Claim(
  id: id,
  person: person,
  direction: direction,
  amount: amount,
  date: DateTime(2026, 5, day),
  note: '',
);

ClaimPayment payment(int id, int claimId, int amount, {int day = 2}) =>
    ClaimPayment(
      id: id,
      claimId: claimId,
      amount: amount,
      date: DateTime(2026, 5, day),
    );

void main() {
  test('payments go to their claim, oldest first', () {
    final states = claimStates(
      claims: [claim(1, 'علی', 300), claim(2, 'رضا', 50)],
      payments: [payment(1, 1, 40, day: 9), payment(2, 1, 100, day: 3)],
    );
    expect(states.first.payments.map((p) => p.amount), [100, 40]);
    expect(states.first.paid, 140);
    expect(states.first.remaining, 160);
    expect(states.last.remaining, 50);
  });

  test('totals count only what is left', () {
    final states = claimStates(
      claims: [
        claim(1, 'علی', 300),
        claim(2, 'رضا', 200, direction: ClaimDirection.iOwe),
      ],
      payments: [payment(1, 1, 100), payment(2, 2, 200)],
    );
    expect(claimTotals(states), (owedToMe: 200, iOwe: 0));
  });

  test('two spellings are one person', () {
    final groups = byPerson(
      claimStates(
        claims: [
          claim(1, 'علي', 10, day: 1),
          claim(2, 'رضا', 20, day: 2),
          claim(3, 'علی', 30, day: 3),
        ],
        payments: [],
      ),
    );
    expect(groups.map((g) => g.person), ['علی', 'رضا']);
    expect(groups.first.states.map((s) => s.claim.id), [3, 1]);
  });
}
