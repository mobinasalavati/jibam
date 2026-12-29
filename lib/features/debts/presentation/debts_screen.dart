import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/database/database.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../domain/debt_math.dart';
import '../domain/installment_plan.dart';
import 'credit_service_form_screen.dart';
import 'credit_service_screen.dart';
import 'debt_card.dart';
import 'debt_messages.dart';
import 'loan_form_screen.dart';
import 'providers/debts_provider.dart';
import 'purchase_debt_form_screen.dart';
import '../../../core/widgets/help_button.dart';

/// Loans and installment purchases at a glance.
class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(debtStatesProvider);
    final services = ref.watch(creditServicesProvider).value ?? const [];
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('وام و قسط‌ها'),
          actions: const [HelpButton(HelpTopic.debts)],
        ),
        bottomAction: Row(
          children: [
            Expanded(
              child: GradientButton(
                label: 'وام جدید',
                onPressed: () => open(const LoanFormScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () => open(const PurchaseDebtFormScreen()),
                child: const Text('خرید قسطی'),
              ),
            ),
          ],
        ),
        body: states.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) =>
              _list(context, all, services, ref.watch(nowProvider)),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<DebtState> all,
    List<CreditService> services,
    DateTime now,
  ) {
    // A service's purchases are listed on its own page.
    final own = [
      for (final s in all)
        if (s.debt.serviceId == null) s,
    ];
    final open = [
      for (final s in own)
        if (s.remaining > 0) s,
    ];
    final settled = [
      for (final s in own)
        if (s.remaining <= 0) s,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (all.isEmpty)
          const EmptyState(
            'وام‌ها و خریدهای قسطی‌ات را اینجا ثبت کن.\n$paidOnlyHint',
            icon: Icons.account_balance_outlined,
          )
        else
          _Totals(all, now),
        for (final service in services) ...[
          const SizedBox(height: 10),
          _ServiceCard(service, creditSummary(service, all)),
        ],
        const SizedBox(height: 6),
        TextButton.icon(
          icon: const Icon(Icons.add_card_outlined),
          label: const Text('سرویس جدید'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreditServiceFormScreen()),
          ),
        ),
        for (final state in open) ...[
          const SizedBox(height: 10),
          DebtCard(state),
        ],
        if (settled.isNotEmpty) ...[
          const SectionTitle('تسویه‌شده‌ها'),
          for (final state in settled) ...[
            DebtCard(state),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

/// The installments of the month that is tapped, this one at first, with their
/// sum large; and all that is left, small.
class _Totals extends StatefulWidget {
  const _Totals(this.states, this.now);
  final List<DebtState> states;
  final DateTime now;

  @override
  State<_Totals> createState() => _TotalsState();
}

class _TotalsState extends State<_Totals> {
  /// Null stands for this month, so that it follows the calendar.
  JalaliMonth? _picked;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final states = widget.states;
    final left = states.fold(
      0,
      (sum, s) => s.remaining > 0 ? sum + s.remaining : sum,
    );
    final months = installmentMonths(states, widget.now);
    // Without a schedule there is no month to speak of.
    if (months.isEmpty) {
      return AppCard(
        radius: 22,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('مانده‌ی کل', style: muted),
            AmountText(left, fontSize: 24),
          ],
        ),
      );
    }
    var index = months.indexWhere((e) => e.$1 == _picked);
    if (index < 0) index = 0;
    final (month, list) = months[index];
    final sum = list.fold(0, (sum, e) => sum + e.$2.amount);
    final late = index == 0 ? states.fold(0, (sum, s) => sum + s.overdue) : 0;
    return AppCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var k = 0; k < months.length; k++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      // A year on, the same month name comes round again.
                      label: Text(
                        k < 12
                            ? months[k].$1.name
                            : '${months[k].$1.name} ${months[k].$1.year}',
                      ),
                      selected: k == index,
                      showCheckmark: false,
                      onSelected: (_) => setState(
                        () => _picked = k == 0 ? null : months[k].$1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            index == 0
                ? 'تا آخر این ماه (${month.name})'
                : 'قسط‌های ${month.name}',
            style: muted,
          ),
          AmountText(sum, fontSize: 24),
          if (late > 0)
            Text(
              '${maskable(context, formatNumber(late))} عقب‌افتاده',
              style: TextStyle(fontSize: 12, color: context.palette.expense),
            ),
          const Divider(height: 20),
          Column(
            key: const Key('month-installments'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty)
                Text('قسطی در این ماه نیست', style: muted),
              for (final (name, installment) in list)
                _row(context, name, installment),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'مانده‌ی کل: ${maskable(context, formatToman(left))}',
            style: muted,
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String name, Installment installment) {
    final late = daysUntil(installment.date, widget.now) < 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13)),
                Text(
                  formatJalaliDate(installment.date),
                  style: TextStyle(
                    fontSize: 11,
                    color: late ? context.palette.expense : context.palette.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            maskable(context, formatNumber(installment.amount)),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// A credit service at a glance; its page has the rest.
class _ServiceCard extends StatelessWidget {
  const _ServiceCard(this.service, this.summary);
  final CreditService service;
  final ({int available, int due}) summary;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CreditServiceScreen(service.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                service.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'باقی‌مانده '
                '${maskable(context, formatNumber(summary.available))}',
                style: const TextStyle(fontSize: 13),
              ),
              if (summary.due > 0)
                Text(
                  'این ماه: ${maskable(context, formatNumber(summary.due))}',
                  style: muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
