import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/hidden_amounts.dart';

String kindName(InvestmentKind kind) => switch (kind) {
  InvestmentKind.goldMelted => 'طلای آب‌شده',
  InvestmentKind.goldJewelry => 'طلای زینتی',
  InvestmentKind.coin => 'سکه',
  InvestmentKind.currency => 'ارز',
  InvestmentKind.crypto => 'ارز دیجیتال',
  InvestmentKind.stock => 'بورس',
};

String coinName(CoinType type) => switch (type) {
  CoinType.emami => 'سکه امامی',
  CoinType.azadi => 'سکه بهار آزادی',
  CoinType.half => 'نیم سکه',
  CoinType.quarter => 'ربع سکه',
  CoinType.gram => 'سکه گرمی',
  CoinType.parsian => 'سکه پارسیان',
};

bool isGold(InvestmentKind kind) =>
    kind == InvestmentKind.goldMelted || kind == InvestmentKind.goldJewelry;

/// Currency, crypto and stock are told apart by their names.
bool isNamed(InvestmentKind kind) =>
    !isGold(kind) && kind != InvestmentKind.coin;

/// What the thing is, without how much of it there is.
String itemLabel(
  InvestmentKind kind,
  CoinType? coinType,
  int? coinSoot,
  String name,
) {
  if (kind == InvestmentKind.coin) {
    if (coinType == null) return kindName(kind);
    return [
      coinName(coinType),
      if (coinType == CoinType.parsian && coinSoot != null) '$coinSoot سوتی',
    ].join(' ');
  }
  if (isNamed(kind) && name.trim().isNotEmpty) return name.trim();
  return kindName(kind);
}

final _decimal = NumberFormat('#,##0.########', 'en_US');

String formatQuantity(double value) => _decimal.format(value);

/// Gold in grams, or in soot under one gram; coins by count.
String quantityText(InvestmentKind kind, double quantity) {
  if (isGold(kind)) {
    return quantity < 1000
        ? '${formatQuantity(quantity)} سوت'
        : '${formatQuantity(quantity / 1000)} گرم';
  }
  if (kind == InvestmentKind.coin) return '${formatQuantity(quantity)} عدد';
  return formatQuantity(quantity);
}

/// [text], unless amounts are hidden.
String maskable(BuildContext context, String text) =>
    HiddenAmounts.of(context) ? HiddenAmounts.mask : text;
