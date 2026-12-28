import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import 'debt_detail_screen.dart';
import 'debt_messages.dart';
import 'loan_form_screen.dart';
import 'payment_form_screen.dart';
import 'providers/debts_provider.dart';
import 'purchase_debt_form_screen.dart';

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
        appBar: AppBar(title: const Text('وام و قسط‌ها')),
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
              : _list(context, all),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<DebtState> all) {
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
        AppCard(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'مانده‌ی کل',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              AmountText(
                open.fold(0, (sum, s) => sum + s.remaining),
                fontSize: 24,
              ),
              if (dueLine(all) != null)
                Builder(
                  builder: (context) => Text(
                    maskedDueLine(context, all),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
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

  /// «مانده», with how many installments that is of how many.
  String _remaining(BuildContext context) {
    final line = 'مانده: ${maskable(context, formatToman(state.remaining))}';
    final counts = state.installmentCounts;
    return counts == null ? line : '$line · ${counts.$1} قسط از ${counts.$2}';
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
                    '${maskable(context, formatToman(state.nextDueAmount))} · '
                    '${formatJalaliDate(due)}',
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
