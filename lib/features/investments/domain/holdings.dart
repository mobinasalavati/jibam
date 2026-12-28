import 'package:drift/drift.dart' show Value;

import '../../../core/utils/currency_format.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/fold_name.dart';

/// What makes two purchases the same thing to sell.
typedef ItemKey = ({
  InvestmentKind kind,
  CoinType? coinType,
  int? coinSoot,
  String name,
});

ItemKey itemKey(
  InvestmentKind kind,
  CoinType? coinType,
  int? coinSoot,
  String name,
) {
  final coin = kind == InvestmentKind.coin;
  final named = switch (kind) {
    InvestmentKind.currency ||
    InvestmentKind.crypto ||
    InvestmentKind.stock => true,
    _ => false,
  };
  return (
    kind: kind,
    coinType: coin ? coinType : null,
    coinSoot: coin && coinType == CoinType.parsian ? coinSoot : null,
    name: named ? foldName(name).toLowerCase() : '',
  );
}

/// What is still held of one item, and the money that was paid for it.
class Holding {
  const Holding({
    required this.item,
    required this.name,
    required this.quantity,
    required this.cost,
  });
  final ItemKey item;
  final String name;
  final double quantity;
  final int cost;
}

class Portfolio {
  const Portfolio({
    required this.holdings,
    required this.totalCost,
    required this.unquantifiedCount,
    required this.unquantifiedCost,
    required this.unquantified,
  });
  final List<Holding> holdings;

  /// The money paid for everything not yet sold, with or without a quantity.
  final int totalCost;
  final int unquantifiedCount;
  final int unquantifiedCost;

  /// The items that have a purchase without a quantity.
  final Set<ItemKey> unquantified;
}

/// Smaller than this is what adding decimals leaves behind.
const _crumb = 1e-8;

class _Event {
  _Event.purchase(Investment row)
    : date = _day(row.date),
      sale = false,
      id = row.id,
      quantity = row.quantity!,
      amount = row.amount,
      name = row.name;
  _Event.sale(InvestmentSale row)
    : date = _day(row.date),
      sale = true,
      id = row.id,
      quantity = row.quantity,
      amount = 0,
      name = row.name;

  final DateTime date;
  final bool sale;
  final int id;
  final double quantity;
  final int amount;
  final String name;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  int compareTo(_Event other) {
    final byDay = date.compareTo(other.date);
    if (byDay != 0) return byDay;
    if (sale != other.sale) return sale ? 1 : -1;
    return id.compareTo(other.id);
  }
}

typedef _Replay = ({double held, int cost, String name, bool wentNegative});

/// Walks one item's purchases and sales by date. A sale takes away the share
/// of the money that matches the share sold, so the money it brought does not
/// matter here and a later purchase does not change it.
_Replay _replay(List<_Event> events) {
  events.sort((a, b) => a.compareTo(b));
  var held = 0.0;
  var cost = 0;
  var name = '';
  var wentNegative = false;
  for (final event in events) {
    if (!event.sale) {
      // More money for something already sold is not held.
      if (event.quantity == 0 && held <= _crumb) continue;
      held += event.quantity;
      cost += event.amount;
      if (name.isEmpty) name = event.name.trim();
      continue;
    }
    if (event.quantity >= held - _crumb) {
      if (event.quantity > held + _crumb) wentNegative = true;
      held = 0;
      cost = 0;
    } else {
      cost -= roundMoney((cost * event.quantity / held).round());
      held -= event.quantity;
    }
  }
  return (held: held, cost: cost, name: name, wentNegative: wentNegative);
}

Map<ItemKey, List<_Event>> _events(
  List<Investment> purchases,
  List<InvestmentSale> sales,
) {
  final events = <ItemKey, List<_Event>>{};
  for (final p in purchases) {
    if (p.quantity == null) continue;
    events
        .putIfAbsent(itemKey(p.kind, p.coinType, p.coinSoot, p.name), () => [])
        .add(_Event.purchase(p));
  }
  for (final s in sales) {
    events
        .putIfAbsent(itemKey(s.kind, s.coinType, s.coinSoot, s.name), () => [])
        .add(_Event.sale(s));
  }
  return events;
}

/// The sales, with what was given away as a sale that brought nothing.
List<InvestmentSale> withGifts(
  List<InvestmentSale> sales,
  List<Gift> gifts,
) => [
  ...sales,
  for (final g in gifts)
    if (g.source == GiftSource.investment)
      InvestmentSale(
        id: g.id,
        amount: 0,
        date: g.date!,
        kind: g.kind!,
        coinType: g.coinType,
        coinSoot: g.coinSoot,
        name: g.name,
        quantity: g.quantity!,
        note: '',
      ),
];

/// The purchases, with each later payment as a purchase of the same thing on
/// its own date: it brings its money and only the quantity it added.
List<Investment> withTopUps(
  List<Investment> purchases,
  List<InvestmentTopUp> topUps,
) {
  if (topUps.isEmpty) return purchases;
  final byId = {for (final p in purchases) p.id: p};
  return [
    ...purchases,
    for (final t in topUps)
      if (byId[t.investmentId] case final p?)
        p.copyWith(
          amount: t.amount,
          date: t.date,
          quantity: Value(p.quantity == null ? null : t.quantity ?? 0),
        ),
  ];
}

/// The purchases, with each received coin or gold that counts among them as
/// one, bought for the value written for it or for nothing. Only for working
/// out holdings: a gift's id has nothing to do with a purchase's.
List<Investment> withReceived(List<Investment> purchases, List<Gift> gifts) => [
  ...purchases,
  for (final g in gifts)
    if (g.source == GiftSource.received && g.toInvestments)
      Investment(
        // Unweighed ones are counted by id, apart from the purchases'.
        id: g.quantity == null ? -g.id : g.id,
        amount: g.amount ?? 0,
        date: g.date!,
        kind: g.kind!,
        coinType: g.coinType,
        coinSoot: g.coinSoot,
        name: '',
        quantity: g.quantity,
        note: '',
      ),
];

/// What is held now, or at the start of the day [before].
Portfolio portfolioAsOf(
  List<Investment> purchases,
  List<InvestmentSale> sales, {
  List<InvestmentTopUp> topUps = const [],
  List<Gift> gifts = const [],
  DateTime? before,
}) {
  purchases = withReceived(withTopUps(purchases, topUps), gifts);
  sales = withGifts(sales, gifts);
  if (before != null) {
    purchases = [
      for (final p in purchases)
        if (p.date.isBefore(before)) p,
    ];
    sales = [
      for (final s in sales)
        if (s.date.isBefore(before)) s,
    ];
  }
  final holdings = <Holding>[];
  var total = 0;
  for (final entry in _events(purchases, sales).entries) {
    final replay = _replay(entry.value);
    total += replay.cost;
    if (replay.held <= _crumb) continue;
    holdings.add(
      Holding(
        item: entry.key,
        name: replay.name,
        quantity: replay.held,
        cost: replay.cost,
      ),
    );
  }
  holdings.sort((a, b) => _compareItems(a.item, b.item));

  final unquantified = [
    for (final p in purchases)
      if (p.quantity == null) p,
  ];
  final unquantifiedCost = unquantified.fold(0, (sum, p) => sum + p.amount);
  return Portfolio(
    holdings: holdings,
    totalCost: total + unquantifiedCost,
    unquantifiedCount: {for (final p in unquantified) p.id}.length,
    unquantifiedCost: unquantifiedCost,
    unquantified: {
      for (final p in unquantified)
        itemKey(p.kind, p.coinType, p.coinSoot, p.name),
    },
  );
}

int _compareItems(ItemKey a, ItemKey b) {
  if (a.kind != b.kind) return a.kind.index - b.kind.index;
  final coin = (a.coinType?.index ?? -1) - (b.coinType?.index ?? -1);
  if (coin != 0) return coin;
  final soot = (a.coinSoot ?? 0) - (b.coinSoot ?? 0);
  return soot != 0 ? soot : a.name.compareTo(b.name);
}

/// False when some sale, on its date, takes more than was held.
bool holdingsStayNonNegative(
  List<Investment> purchases,
  List<InvestmentSale> sales, {
  List<InvestmentTopUp> topUps = const [],
  List<Gift> gifts = const [],
}) => _events(
  withReceived(withTopUps(purchases, topUps), gifts),
  withGifts(sales, gifts),
).values.every((e) => !_replay(e).wentNegative);
