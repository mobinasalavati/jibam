import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/theme/app_colors.dart';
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
import 'debt_detail_screen.dart';
import 'debt_messages.dart';
import 'loan_form_screen.dart';
import 'payment_form_screen.dart';
import 'providers/debts_provider.dart';
import 'purchase_debt_form_screen.dart';
import '../../../core/widgets/help_button.dart';

/// What should be paid by the end of this month, or null when nothing is.
String? dueLine(List<DebtState> states) {
  final due = states.fold(0, (sum, s) => sum + s.dueByMonthEnd);
  if (due == 0) return null;
  final late = states.fold(0, (sum, s) => sum + s.overdue);
  return 'تا آخر این ماه: ${formatNumber(due)}'
      '${late == 0 ? '' : ' (${formatNumber(late)} عقب‌افتاده)'}';
}

/// The line with its numbers hidden, if they are.
String maskedDueLine(BuildContext context, List<DebtState> states) =>
    HiddenAmounts.of(context)
    ? 'تا آخر این ماه: ${HiddenAmounts.mask}'
    : dueLine(states) ?? '';

/// Loans and installment purchases at a glance.
class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(debtStatesProvider);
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
          data: (all) => all.isEmpty
              ? const EmptyState(
                  'وام‌ها و خریدهای قسطی‌ات را اینجا ثبت کن.\n$paidOnlyHint',
                  icon: Icons.account_balance_outlined,
                )
              : _list(context, all, ref.watch(nowProvider)),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<DebtState> all, DateTime now) {
    final open = [
      for (final s in all)
        if (s.remaining > 0) s,
    ];
    final settled = [
      for (final s in all)
        if (s.remaining <= 0) s,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _Totals(all, now),
        for (final state in open) ...[
          const SizedBox(height: 10),
          _DebtCard(state),
        ],
        if (settled.isNotEmpty) ...[
          const SectionTitle('تسویه‌شده‌ها'),
          for (final state in settled) ...[
            _DebtCard(state),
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
    const muted = TextStyle(fontSize: 12, color: AppColors.textMuted);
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
            const Text('مانده‌ی کل', style: muted),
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
              style: const TextStyle(fontSize: 12, color: AppColors.expense),
            ),
          const Divider(height: 20),
          Column(
            key: const Key('month-installments'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty)
                const Text('قسطی در این ماه نیست', style: muted),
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
                    color: late ? AppColors.expense : AppColors.textMuted,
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

/// How near the next installment is, in a few words.
String _daysLeft(int left) => switch (left) {
  < 0 => '${-left} روز گذشته',
  0 => 'امروز',
  1 => 'فردا',
  _ => '$left روز مانده',
};

class _DebtCard extends ConsumerWidget {
  const _DebtCard(this.state);
  final DebtState state;

  /// What is left, led by how many installments that is.
  String _remaining(BuildContext context) {
    final money = maskable(context, formatToman(state.remaining));
    final counts = state.installmentCounts;
    return counts == null ? 'مانده: $money' : '${counts.$1} قسط مانده · $money';
  }

  /// The next installment, by its number among all of them.
  String _next(BuildContext context, DateTime due) {
    final counts = state.installmentCounts;
    final line =
        '${maskable(context, formatToman(state.nextDueAmount))} · '
        '${formatJalaliDate(due)}';
    return counts == null
        ? line
        : 'قسط ${counts.$2 - counts.$1 + 1} از ${counts.$2}: $line';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const muted = TextStyle(fontSize: 12, color: AppColors.textMuted);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    final due = state.nextDue;
    final left = due == null ? null : daysUntil(due, ref.watch(nowProvider));
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => open(DebtDetailScreen(state.debt.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      state.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (left != null && state.remaining > 0)
                    Text(
                      _daysLeft(left),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: left < 0 ? AppColors.expense : AppColors.primary,
                      ),
                    ),
                ],
              ),
              if (state.remaining <= 0)
                Text(
                  'تسویه شد · ${maskable(context, formatToman(state.total))}',
                  style: muted,
                )
              else ...[
                if (due != null)
                  Text(
                    _next(context, due),
                    style: const TextStyle(fontSize: 13),
                  ),
                Text(_remaining(context), style: muted),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    onPressed: () => open(PaymentFormScreen(state: state)),
                    child: const Text('پرداخت'),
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
