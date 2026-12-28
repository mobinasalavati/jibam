import '../../../core/database/database.dart';

/// What was received, told by which columns are filled.
enum ReceivedKind { item, coin, gold, cash }

ReceivedKind receivedKind(Gift gift) => switch (gift.kind) {
  InvestmentKind.coin => ReceivedKind.coin,
  null => gift.amount != null ? ReceivedKind.cash : ReceivedKind.item,
  _ => ReceivedKind.gold,
};

/// Whether a received gift says all that its kind needs.
bool receivedIsComplete(Gift gift) {
  final amount = gift.amount;
  final kind = gift.kind;
  if (gift.date == null || (amount != null && amount <= 0)) return false;
  if (kind == null) return !gift.toInvestments;
  if (kind != InvestmentKind.goldMelted &&
      kind != InvestmentKind.goldJewelry &&
      kind != InvestmentKind.coin) {
    return false;
  }
  // Gold may wait to be weighed; coins are counted.
  if (kind != InvestmentKind.coin) return (gift.quantity ?? 1) > 0;
  if ((gift.quantity ?? 0) <= 0) return false;
  return gift.coinType != null &&
      (gift.coinType != CoinType.parsian || (gift.coinSoot ?? 0) > 0);
}
