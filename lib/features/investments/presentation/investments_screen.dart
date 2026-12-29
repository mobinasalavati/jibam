import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../debts/presentation/providers/debts_provider.dart';
import '../../gifts/presentation/gift_date.dart';
import '../../gifts/presentation/gift_form_screen.dart';
import '../../gifts/presentation/providers/gifts_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../domain/holdings.dart';
import '../domain/valuation.dart';
import 'investment_form_screen.dart';
import 'investment_tile.dart';
import 'labels.dart';
import 'price_dialog.dart';
import 'providers/investments_provider.dart';
import 'sale_form_screen.dart';
import '../../../core/widgets/help_button.dart';

/// What the user holds and what they have bought and sold.
class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen> {
  /// The one kind being looked at; null for all of them.
  InvestmentKind? _only;

  @override
  Widget build(BuildContext context) {
    final portfolio = ref.watch(portfolioProvider);
    final prices = ref.watch(pricesProvider).value ?? const <String, ItemPrice>{};
    final now = ref.watch(nowProvider);
    final hidden = ref.watch(hideAmountsProvider);
    final allPurchases = ref.watch(investmentsProvider).value ?? const [];
    final allSales = ref.watch(investmentSalesProvider).value ?? const [];
    final topUps = ref.watch(investmentTopUpsProvider).value ?? const [];
    final allGifts = [
      for (final g in ref.watch(giftsProvider).value ?? const <Gift>[])
        if (g.source == GiftSource.investment ||
            (g.source == GiftSource.received && g.toInvestments))
          g,
    ];

    final present = {
      for (final p in allPurchases) p.kind,
      for (final s in allSales) s.kind,
      for (final g in allGifts) g.kind!,
    };
    final kinds = [
      for (final k in InvestmentKind.values)
        if (present.contains(k)) k,
    ];
    // Its last row may just have been deleted.
    final only = present.contains(_only) ? _only : null;
    bool shown(InvestmentKind kind) => only == null || kind == only;
    final purchases = [
      for (final p in allPurchases)
        if (shown(p.kind)) p,
    ];
    final sales = [
      for (final s in allSales)
        if (shown(s.kind)) s,
    ];
    final gifts = [
      for (final g in allGifts)
        if (shown(g.kind!)) g,
    ];
    final leftToPay = (ref.watch(debtStatesProvider).value ?? const [])
        .where((s) => s.investment != null && shown(s.investment!.kind))
        .fold(0, (sum, s) => sum + s.remaining);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    Widget giftRow(Gift g) => ListTile(
      leading: const Icon(Icons.card_giftcard),
      title: Text(
        '${g.source == GiftSource.received ? 'هدیه از' : 'هدیه به'} '
        '${g.person}',
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([g.title, if (g.occasion.isNotEmpty) g.occasion].join(' · ')),
          if (g.quantity case final quantity?)
            Text(
              '${g.source == GiftSource.received ? 'به سرمایه اضافه شد' : 'از سرمایه کم شد'}: '
              '${maskable(context, quantityText(g.kind!, quantity))}',
            )
          else
            const Text('وزن نوشته نشده'),
          GiftDate(g.date!),
        ],
      ),
      onTap: () => open(GiftFormScreen(gift: g)),
    );
    final givenAway = [
      for (final g in gifts)
        if (g.source == GiftSource.investment) g,
    ]..sort((a, b) => b.date!.compareTo(a.date!));

    // Newest first.
    final rows = <(DateTime, Widget)>[
      // What was added to a purchase stays under it.
      for (final p in purchases)
        (
          p.date,
          Column(
            children: [
              InvestmentTile.purchase(p),
              for (final t in topUps)
                if (t.investmentId == p.id) InvestmentTile.topUp(t, p),
            ],
          ),
        ),
      for (final s in sales) (s.date, InvestmentTile.sale(s)),
      // What a received gift added is still held.
      for (final g in gifts)
        if (g.source == GiftSource.received) (g.date!, giftRow(g)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    return HiddenAmounts(
      hidden: hidden,
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('سرمایه‌ی من'),
          actions: const [HelpButton(HelpTopic.investments)],
        ),
        bottomAction: Row(
          children: [
            Expanded(
              child: GradientButton(
                label: 'سرمایه‌ی جدید',
                onPressed: () => open(const InvestmentFormScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () => open(const SaleFormScreen()),
                child: const Text('فروختم'),
              ),
            ),
          ],
        ),
        body: portfolio.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (held) => rows.isEmpty && givenAway.isEmpty
              ? const EmptyState(
                  'طلا، سکه، ارز یا سهامی که برای سرمایه می‌خرید اینجا ثبت کنید.',
                  icon: Icons.diamond_outlined,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    if (kinds.length > 1) ...[
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final kind in [null, ...kinds])
                            ChoiceChip(
                              label: Text(
                                kind == null ? 'همه' : kindName(kind),
                              ),
                              selected: kind == only,
                              onSelected: (_) => setState(() => _only = kind),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    _Summary(
                      only == null
                          ? held
                          : portfolioAsOf(
                              purchases,
                              sales,
                              topUps: topUps,
                              gifts: gifts,
                            ),
                      leftToPay,
                      prices: prices,
                      now: now,
                      onPrice: (holding, title) => showPriceDialog(
                        context,
                        ref.read(priceRepositoryProvider),
                        holding,
                        title: title,
                        today: ref.read(nowProvider),
                        hidden: hidden,
                        current: prices[priceKey(holding.item)]?.price,
                      ),
                      title: only == null
                          ? 'جمع سرمایه'
                          : 'جمع ${kindName(only)}',
                    ),
                    const SizedBox(height: 12),
                    if (rows.isNotEmpty)
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [for (final (_, tile) in rows) tile],
                        ),
                      ),
                    if (givenAway.isNotEmpty) ...[
                      const SectionTitle('از سرمایه‌ام هدیه دادم'),
                      AppCard(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [for (final g in givenAway) giftRow(g)],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// What is still held, at today's prices where there is one.
class _Summary extends StatelessWidget {
  const _Summary(
    this.portfolio,
    this.leftToPay, {
    required this.title,
    required this.prices,
    required this.now,
    required this.onPrice,
  });
  final Portfolio portfolio;
  final String title;

  /// Not yet paid of what was bought in installments.
  final int leftToPay;
  final Map<String, ItemPrice> prices;
  final DateTime now;

  /// Called with the held thing that was tapped and its name.
  final void Function(Holding holding, String title) onPrice;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(fontSize: 12, color: AppColors.textMuted);
    final value = valueOf(portfolio, prices, now: now);
    final priced = value.worth.isNotEmpty;
    return AppCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: muted),
          AmountText(value.total, fontSize: 24),
          if (priced)
            Text(
              'پول خرید: '
              '${maskable(context, formatNumber(portfolio.totalCost))}',
              style: muted,
            ),
          if (priced && value.unpriced > 0)
            Text('${value.unpriced} مورد هنوز به قیمت خرید', style: muted),
          if (value.stale)
            const Text(
              'بعضی قیمت‌ها قدیمی‌اند؛ اگر عوض شده‌اند تازه‌شان کن.',
              style: muted,
            ),
          if (leftToPay > 0)
            Text(
              'مانده‌ی قسط: ${maskable(context, formatNumber(leftToPay))}',
              style: muted,
            ),
          if (portfolio.holdings.isNotEmpty)
            const Text('برای نوشتن قیمت امروز، روی هر مورد بزن.', style: muted),
          for (final kind in InvestmentKind.values)
            ..._kind(context, kind, value),
          if (portfolio.unquantifiedCount > 0) ...[
            const Divider(height: 20),
            Text(
              'مقدارشان نوشته نشده: ${portfolio.unquantifiedCount} مورد، '
              '${maskable(context, formatToman(portfolio.unquantifiedCost))}',
              style: muted,
            ),
            const Text(
              'اگر وزن یا مقدارشان را بنویسی، قیمت روز برایشان حساب می‌شود.',
              style: muted,
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _kind(
    BuildContext context,
    InvestmentKind kind,
    Valuation value,
  ) {
    final holdings = [
      for (final h in portfolio.holdings)
        if (h.item.kind == kind) h,
    ];
    if (holdings.isEmpty) return const [];
    int worth(Holding h) => value.worth[priceKey(h.item)] ?? h.cost;
    String? dated(Holding h) {
      final price = prices[priceKey(h.item)];
      // A renamed item leaves its price behind; say so once prices are used.
      if (price == null) return prices.isEmpty ? null : 'بدون قیمت';
      final date = Jalali.fromDateTime(price.date);
      return 'قیمت ${date.day} ${date.formatter.mN}';
    }

    // Gold is one thing per kind; the others are listed one by one.
    final single = isGold(kind);
    return [
      const Divider(height: 20),
      _Line(
        kindName(kind),
        holdings.fold(0, (sum, h) => sum + worth(h)),
        quantity: single
            ? maskable(context, quantityText(kind, holdings.first.quantity))
            : null,
        note: single ? dated(holdings.first) : null,
        bold: true,
        onTap: single
            ? () => onPrice(holdings.first, kindName(kind))
            : null,
      ),
      if (!single)
        for (final h in holdings)
          _Line(
            itemLabel(kind, h.item.coinType, h.item.coinSoot, h.name),
            worth(h),
            quantity: maskable(context, quantityText(kind, h.quantity)),
            note: dated(h),
            onTap: () => onPrice(
              h,
              itemLabel(kind, h.item.coinType, h.item.coinSoot, h.name),
            ),
          ),
    ];
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.label,
    this.amount, {
    this.quantity,
    this.note,
    this.bold = false,
    this.onTap,
  });
  final String label;
  final int amount;
  final String? quantity;

  /// Under the name: how old the price is.
  final String? note;
  final bool bold;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        // Tall enough to tap.
        padding: EdgeInsets.symmetric(vertical: onTap == null ? 2 : 8),
        child: Row(
          children: [
            // Wraps, so that a weight in the name is never cut off.
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: style),
                  if (note != null)
                    Text(
                      note!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (quantity != null)
              Expanded(
                flex: 2,
                child: Text(
                  quantity!,
                  style: style,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Expanded(
              flex: 3,
              child: AmountText(
                amount,
                fontSize: 12,
                alignment: AlignmentDirectional.centerEnd,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
