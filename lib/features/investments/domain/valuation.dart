import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../debts/domain/debt_math.dart';
import 'holdings.dart';

/// A price older than this many days gets a gentle hint.
const priceStaleDays = 14;

/// The key a price is stored under: one for each thing that can be held.
String priceKey(ItemKey item) =>
    '${item.kind.index}|${item.coinType?.index ?? -1}|'
    '${item.coinSoot ?? 0}|${item.name}';

bool _isGold(InvestmentKind kind) =>
    kind == InvestmentKind.goldMelted || kind == InvestmentKind.goldJewelry;

/// What [quantity] of [item] is worth at [price] for one unit. Gold is held
/// in soot and priced by the gram.
int worthOf(ItemKey item, double quantity, int price) => roundMoney(
  (_isGold(item.kind) ? quantity * price / 1000 : quantity * price).round(),
);

/// The investments at today's prices.
class Valuation {
  const Valuation({
    required this.total,
    required this.worth,
    required this.unpriced,
    required this.stale,
  });

  /// Priced items at their worth, everything else at what was paid.
  final int total;

  /// The priced items only, by [priceKey].
  final Map<String, int> worth;

  /// Held items without a price, and purchases without a quantity.
  final int unpriced;

  /// Some price used is older than [priceStaleDays].
  final bool stale;
}

Valuation valueOf(
  Portfolio portfolio,
  Map<String, ItemPrice> prices, {
  required DateTime now,
}) {
  final today = DateTime.utc(now.year, now.month, now.day);
  final worth = <String, int>{};
  var total = portfolio.unquantifiedCost;
  var unpriced = portfolio.unquantifiedCount;
  var stale = false;
  for (final holding in portfolio.holdings) {
    final key = priceKey(holding.item);
    final price = prices[key];
    if (price == null) {
      total += holding.cost;
      unpriced++;
      continue;
    }
    final value = worthOf(holding.item, holding.quantity, price.price);
    worth[key] = value;
    total += value;
    final date = price.date;
    final age = today.difference(DateTime.utc(date.year, date.month, date.day));
    if (age.inDays > priceStaleDays) stale = true;
  }
  return Valuation(
    total: total,
    worth: worth,
    unpriced: unpriced,
    stale: stale,
  );
}

/// The money a goal that counts the investments has in them: their worth less
/// what is still owed for them.
int goalMoney(Valuation value, List<DebtState> debts) {
  final owed = debts
      .where((s) => s.investment != null)
      .fold(0, (sum, s) => sum + s.remaining);
  final money = value.total - owed;
  return money > 0 ? money : 0;
}

/// A price this far from what was paid is likely typed wrong.
bool farFromCost(int worth, int cost) =>
    cost > 0 && (worth > cost * 5 || worth * 5 < cost);
