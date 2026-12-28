import 'package:intl/intl.dart';

import 'digit_normalizer.dart';

final _formatter = NumberFormat('#,###', 'en_US');

/// Amounts are stored in hundredths of the unit, so that cents fit in an int.
/// Set to 1 by the tests that write amounts one to one.
int moneyScale = 100;

/// The smallest amount a calculation should produce. Cents can be typed in
/// every unit, but what the app works out in toman stays whole.
int get moneyStep => currencyUnit == CurrencyUnit.toman ? moneyScale : 1;

/// [amount] to the nearest [moneyStep].
int roundMoney(int amount) => (amount / moneyStep).round() * moneyStep;

/// A stored amount as text; cents are shown only when there are some.
String formatNumber(int amount) {
  final size = amount.abs();
  final cents = size % moneyScale;
  return '${amount < 0 ? '-' : ''}${_formatter.format(size ~/ moneyScale)}'
      '${cents == 0 ? '' : '.${cents.toString().padLeft(2, '0')}'}';
}

/// The stored amount for typed text, or null when there is no number in it.
/// Digits past the second decimal place are dropped.
int? parseMoney(String text) {
  final clean = normalizeDigits(
    text,
  ).replaceAll('٫', '.').replaceAll(RegExp(r'[,٬\s]'), '');
  final match = RegExp(r'^(-?)(\d*)(?:\.(\d*))?$').firstMatch(clean);
  if (match == null) return null;
  final whole = match[2]!;
  final part = match[3] ?? '';
  if (whole.isEmpty && part.isEmpty) return null;
  final units = whole.isEmpty ? 0 : int.tryParse(whole);
  if (units == null) return null;
  final cents = moneyScale == 1 ? 0 : int.parse(part.padRight(2, '0')[0] + part.padRight(2, '0')[1]);
  final amount = units * moneyScale + cents;
  return match[1] == '-' ? -amount : amount;
}

/// The one unit the whole app is written in. Only the name changes: amounts
/// are never converted.
enum CurrencyUnit {
  toman('تومان'),
  dollar('دلار'),
  euro('یورو');

  const CurrencyUnit(this.label);

  final String label;
}

/// Set through `currencyProvider`, which also redraws the app. It is a plain
/// variable so that the pure text and PDF builders can read it too.
CurrencyUnit currencyUnit = CurrencyUnit.toman;

String formatToman(int amount) =>
    '${formatNumber(amount)} ${currencyUnit.label}';
