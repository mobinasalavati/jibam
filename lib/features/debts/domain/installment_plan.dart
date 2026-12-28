import 'dart:convert';

/// One installment of a purchase whose amount differs from month to month.
typedef Installment = ({DateTime date, int amount});

/// The text kept in the debt's row: `[[seconds, amount], …]`, oldest first.
String encodePlan(List<Installment> plan) => jsonEncode([
  for (final i in [...plan]..sort((a, b) => a.date.compareTo(b.date)))
    [i.date.millisecondsSinceEpoch ~/ 1000, i.amount],
]);

/// Throws [FormatException] for anything [encodePlan] would not write.
List<Installment> decodePlan(String text) {
  final rows = jsonDecode(text);
  if (rows is! List || rows.isEmpty) throw const FormatException('no plan');
  return [
    for (final row in rows)
      if (row case [final int seconds, final int amount] when amount > 0)
        (
          date: DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
          amount: amount,
        )
      else
        throw const FormatException('bad installment'),
  ];
}
