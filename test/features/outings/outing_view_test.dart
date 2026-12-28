import 'package:financial_management/core/database/database.dart';
import 'package:financial_management/features/outings/presentation/outing_view.dart';
import 'package:financial_management/features/outings/presentation/providers/outings_provider.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final outing = Outing(
  id: 1,
  title: 'شام',
  date: DateTime(2026, 12, 6),
  categoryId: 1,
);

/// Where [word] starts when [line] is drawn in a paragraph of [direction].
double _left(String line, String word, TextDirection direction) {
  final painter = TextPainter(
    text: TextSpan(text: line, style: const TextStyle(fontSize: 20)),
    textDirection: direction,
  )..layout();
  final start = line.indexOf(word);
  return painter
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + word.length),
      )
      .first
      .left;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // «A ← B» says A pays B only when A is drawn on the right.
  test('with Latin names the payer is still drawn on the right', () {
    final view = OutingView(
      outing: outing,
      people: const [
        OutingPerson(id: 1, outingId: 1, name: 'من', isMe: true),
        OutingPerson(id: 2, outingId: 1, name: 'Ali', isMe: false),
        OutingPerson(id: 3, outingId: 1, name: 'Sara', isMe: false),
      ],
      // Sara paid for Ali and for me.
      costs: const [
        OutingCost(id: 1, outingId: 1, payerId: 3, amount: 200000, note: ''),
      ],
      shares: const [
        OutingShare(id: 1, costId: 1, personId: 1),
        OutingShare(id: 2, costId: 1, personId: 2),
      ],
    );
    final lines = outingLines(view, const []);
    final mine = lines.singleWhere((l) => l.contains('من'));
    final friends = lines.singleWhere((l) => l.contains('Ali'));

    // The app lays out right to left; a chat app may not.
    for (final direction in TextDirection.values) {
      expect(
        _left(friends, 'Ali', direction),
        greaterThan(_left(friends, 'Sara', direction)),
        reason: '$direction',
      );
      expect(
        _left(mine, 'من', direction),
        greaterThan(_left(mine, 'Sara', direction)),
        reason: '$direction',
      );
    }
  });

  // The people arrive on their own stream, after the outing itself.
  test('an outing whose people have not arrived is not shown', () async {
    final container = ProviderContainer(
      overrides: [
        outingsProvider.overrideWith((ref) => Stream.value([outing])),
        outingPeopleProvider.overrideWith((ref) => Stream.value(const [])),
        outingCostsProvider.overrideWith((ref) => Stream.value(const [])),
        outingSharesProvider.overrideWith((ref) => Stream.value(const [])),
      ],
    );
    addTearDown(container.dispose);
    final views = container.listen(outingViewsProvider, (_, _) {});
    await pumpEventQueue();

    expect(views.read().value, isEmpty);
  });
}
