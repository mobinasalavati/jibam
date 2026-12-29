import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/summary_cards.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../debts/presentation/debt_detail_screen.dart';
import '../../gifts/domain/gift_filter.dart';
import '../../gifts/presentation/gift_date.dart';
import '../../gifts/presentation/gift_form_screen.dart';
import '../../gifts/presentation/providers/gifts_provider.dart';
import '../../investments/presentation/investment_tile.dart';
import '../../investments/presentation/labels.dart';
import '../../telegram/data/telegram_client.dart';
import '../../telegram/presentation/providers/telegram_provider.dart';
import '../../telegram/presentation/telegram_screen.dart';
import '../../transactions/presentation/entry_tile.dart';
import '../domain/period_report.dart';
import '../domain/report_period.dart';
import 'period_picker.dart';
import 'providers/reports_provider.dart';
import 'report_charts.dart';
import '../../../core/widgets/help_button.dart';

enum ChartKind { donut, bar, line }

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ChartKind _chart = ChartKind.donut;

  /// The touched slice or bar.
  int? _selected;
  bool _sending = false;

  /// The list of the period, largest first rather than newest first.
  bool _byAmount = false;

  Future<void> _send() async {
    if (_sending) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));

    _sending = true;
    try {
      if (await ref.read(telegramStoreProvider).read() == null) {
        await navigator.push(
          MaterialPageRoute(builder: (_) => const TelegramScreen()),
        );
        return;
      }
      final report = ref.read(periodReportProvider).value;
      if (report == null) return;
      say('در حال ارسال گزارش…');
      await ref
          .read(monthlySendServiceProvider)
          .sendPeriod(report.period, ref.read(nowProvider));
      ref.invalidate(telegramSettingsProvider);
      say('گزارش به تلگرام فرستاده شد');
    } on TelegramException catch (error) {
      say(telegramErrorText(error.kind));
    } catch (_) {
      say('انجام نشد؛ دوباره امتحان کنید');
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // A change of what is shown leaves the old touch meaning nothing.
    void forget() => setState(() => _selected = null);
    ref.listen(reportKindProvider, (_, _) => forget());
    ref.listen(reportDayProvider, (_, _) => forget());
    ref.listen(reportTypeProvider, (_, _) => forget());
    ref.listen(reportWithInvestmentsProvider, (_, _) => forget());

    final reportAsync = ref.watch(periodReportProvider);
    final kind = ref.watch(reportKindProvider);

    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          PageHeader(
            title: 'گزارش',
            actions: const [
              HelpHeaderButton(HelpTopic.reports),
              SizedBox(width: 8),
            ],
            subtitle: 'خلاصه و نمودار',
            icon: kIsWeb ? Icons.send_outlined : null,
            tooltip: 'ارسال این گزارش به تلگرام',
            onPressed: _send,
          ),
          SegmentedButton<PeriodKind>(
            showSelectedIcon: false,
            segments: [
              for (final kind in PeriodKind.values)
                ButtonSegment(value: kind, label: Text(periodNames[kind]!)),
            ],
            selected: {kind},
            onSelectionChanged: (value) =>
                ref.read(reportKindProvider.notifier).state = value.single,
          ),
          const SizedBox(height: 8),
          ...reportAsync.when(
            skipLoadingOnReload: true,
            data: _report,
            loading: () => const [LoadingView()],
            error: (error, _) => [ErrorView(error)],
          ),
        ],
      ),
    );
  }

  List<Widget> _report(PeriodReport report) {
    final expense = report.type == TransactionType.expense;
    final word = expense ? 'هزینه' : 'درآمد';
    final withInvestments = ref.watch(reportWithInvestmentsProvider);
    final categories = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    // A day has no run of time to draw.
    final hasTrend = report.buckets.isNotEmpty;
    final chart = !hasTrend && _chart == ChartKind.line
        ? ChartKind.bar
        : _chart;
    final change = changePercent(report.total, report.previousTotal);

    Widget entries(List<ReportEntry> list) => AppListCard(
      children: [
        for (final row in list)
          switch (row) {
            TransactionReportEntry(:final entry) => EntryTile(
              entry: entry,
              categories: categories,
              dayLabel: formatJalaliDate(entry.date),
            ),
            PurchaseReportEntry(:final purchase, :final counted) =>
              InvestmentTile.purchase(purchase, counted: counted),
            InstallmentReportEntry(:final payment, :final purchase) =>
              InvestmentTile.installment(
                payment,
                purchase,
                onPayment: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DebtDetailScreen(payment.debtId),
                  ),
                ),
              ),
            SaleReportEntry(:final sale) => InvestmentTile.sale(sale),
            TopUpReportEntry(:final topUp, :final purchase) =>
              InvestmentTile.topUp(topUp, purchase),
          },
      ],
    );

    return [
      _PeriodSelector(
        period: report.period,
        onChanged: (day) => ref.read(reportDayProvider.notifier).state = day,
      ),
      const SizedBox(height: 12),
      SummaryCards(
        incomeLabel: 'درآمد',
        expenseLabel: 'هزینه',
        income: report.income,
        expense: report.expense,
      ),
      const SizedBox(height: 10),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              change == null
                  ? 'دوره‌ی قبل $word ثبت‌شده‌ای ندارد'
                  : change == 0
                  ? '$word مثل دوره‌ی قبل است'
                  : '$word ${change.abs()}٪ ${change > 0 ? 'بیشتر' : 'کمتر'} '
                        'از دوره‌ی قبل (${formatToman(report.previousTotal)})',
              style: const TextStyle(fontSize: 13),
            ),
            if (report.period.kind != PeriodKind.day)
              Text(
                'میانگین روزانه: ${formatToman(report.dailyAverage)}',
                style: TextStyle(
                  fontSize: 12,
                  color: context.palette.textMuted,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      SegmentedButton<TransactionType>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: TransactionType.expense, label: Text('هزینه')),
          ButtonSegment(value: TransactionType.income, label: Text('درآمد')),
        ],
        selected: {report.type},
        onSelectionChanged: (value) =>
            ref.read(reportTypeProvider.notifier).state = value.single,
      ),
      if (report.hasInvestments || withInvestments)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilterChip(
            label: const Text('با سرمایه'),
            selected: withInvestments,
            onSelected: (value) =>
                ref.read(reportWithInvestmentsProvider.notifier).state = value,
          ),
        ),
      const SizedBox(height: 10),
      if (report.total == 0)
        AppCard(
          padding: const EdgeInsets.all(28),
          child: Text(
            '$word در این دوره ثبت نشده است',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.palette.textMuted),
          ),
        )
      else ...[
        SegmentedButton<ChartKind>(
          showSelectedIcon: false,
          segments: [
            const ButtonSegment(value: ChartKind.donut, label: Text('دوناتی')),
            const ButtonSegment(value: ChartKind.bar, label: Text('میله‌ای')),
            if (hasTrend)
              const ButtonSegment(value: ChartKind.line, label: Text('خطی')),
          ],
          selected: {chart},
          onSelectionChanged: (value) => setState(() {
            _chart = value.single;
            _selected = null;
          }),
        ),
        const SizedBox(height: 10),
        ..._chartSection(report, chart, entries),
        const SectionTitle('دسته‌بندی'),
        _CategoryList(report: report),
        SectionTitle('همه‌ی $word‌ها'),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('تاریخ')),
            ButtonSegment(value: true, label: Text('مبلغ')),
          ],
          selected: {_byAmount},
          onSelectionChanged: (value) =>
              setState(() => _byAmount = value.single),
        ),
        const SizedBox(height: 8),
        entries(
          _byAmount
              ? ([...report.entries]
                  ..sort((a, b) => b.amount.compareTo(a.amount)))
              : report.entries,
        ),
      ],
      ..._giftSection(report.period),
    ];
  }

  /// Who was given what, and who gave what; told only, never added up.
  List<Widget> _giftSection(ReportPeriod period) {
    final gifts = giftsIn(
      ref.watch(giftsProvider).value ?? const <Gift>[],
      period,
    );
    if (gifts.given.isEmpty && gifts.received.isEmpty) return const [];
    return [
      const SectionTitle('هدیه‌ها'),
      for (final (label, list) in [
        ('دادم', gifts.given),
        ('گرفتم', gifts.received),
      ])
        if (list.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: context.palette.textMuted),
            ),
          ),
          AppListCard(
            children: [
              for (final gift in list)
                ListTile(
                  title: Text(
                    [
                      gift.person,
                      gift.title,
                      if (gift.occasion.isNotEmpty) gift.occasion,
                    ].join(' · '),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (gift.amount case final amount?)
                        Text(maskable(context, formatToman(amount))),
                      GiftDate(gift.date!),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GiftFormScreen(gift: gift),
                    ),
                  ),
                ),
            ],
          ),
        ],
    ];
  }

  List<Widget> _chartSection(
    PeriodReport report,
    ChartKind chart,
    Widget Function(List<ReportEntry>) entries,
  ) {
    final byCategory = chart == ChartKind.donut || report.buckets.isEmpty;
    final count = byCategory ? report.categories.length : report.buckets.length;
    final selected = _selected != null && _selected! < count ? _selected : null;
    void select(int index) => setState(() => _selected = index);

    String? title;
    var amount = 0;
    var inside = const <ReportEntry>[];
    if (selected != null) {
      if (byCategory) {
        final category = report.categories[selected];
        title = '${category.name} · ${category.percent}٪';
        amount = category.amount;
        inside = [
          for (final e in report.entries)
            if (e.shareKey == category.key) e,
        ];
      } else {
        final total = report.buckets[selected];
        title = total.bucket.title;
        amount = total.amount;
        inside = total.entries;
      }
    }

    return [
      AppCard(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 12),
        child: Column(
          children: [
            if (chart == ChartKind.donut)
              DonutChart(
                amounts: [for (final c in report.categories) c.amount],
                total: report.total,
                totalLabel: report.type == TransactionType.expense
                    ? 'کل هزینه'
                    : 'کل درآمد',
                selected: selected,
                onSelected: select,
              )
            else
              TrendChart(
                labels: byCategory
                    ? [for (final c in report.categories) c.name]
                    : [for (final b in report.buckets) b.bucket.label],
                values: byCategory
                    ? [for (final c in report.categories) c.amount]
                    : [for (final b in report.buckets) b.amount],
                line: chart == ChartKind.line,
                selected: selected,
                onSelected: select,
              ),
            const SizedBox(height: 8),
            if (title == null)
              Text(
                'برای دیدن عدد، روی نمودار بزنید',
                style: TextStyle(fontSize: 11, color: context.palette.textMuted),
              )
            else ...[
              Text(title, style: const TextStyle(fontSize: 13)),
              AmountText(amount, fontSize: 18, alignment: Alignment.center),
            ],
          ],
        ),
      ),
      if (inside.isNotEmpty) ...[const SizedBox(height: 8), entries(inside)],
    ];
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.report});
  final PeriodReport report;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (final (i, category) in report.categories.indexed) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: chartColor(i, context.palette),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          _detail(category, report.previousTotal),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AmountText(
                      category.amount,
                      fontSize: 13,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _detail(CategoryShare category, int previousTotal) {
    final change = changePercent(category.amount, category.previous);
    final share = '${category.percent}٪ از کل';
    if (previousTotal == 0) return share;
    if (change == null) return '$share · تازه';
    if (change == 0) return '$share · مثل قبل';
    return '$share · ${change.abs()}٪ ${change > 0 ? 'بیشتر' : 'کمتر'}';
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.period, required this.onChanged});
  final ReportPeriod period;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          // In right-to-left layout the first child is on the right, and
          // "back" points that way.
          IconButton(
            tooltip: 'دوره‌ی قبل',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => onChanged(period.previous.start),
          ),
          Expanded(
            child: Tooltip(
              message: 'انتخاب تاریخ',
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final day = await pickPeriodDay(context, period);
                  if (day != null) onChanged(day);
                },
                child: Column(
                  children: [
                    Text(
                      period.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      period.gregorian,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'دوره‌ی بعد',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => onChanged(period.next.start),
          ),
        ],
      ),
    );
  }
}
