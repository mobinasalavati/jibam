import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/investment_form_screen.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/providers/investments_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import '../domain/debt_math.dart';
import 'loan_form_screen.dart';
import 'payment_form_screen.dart';
import 'debt_category_screen.dart';
import 'providers/debts_provider.dart';
import 'purchase_debt_form_screen.dart';
import '../../../core/widgets/help_button.dart';

/// One debt: where it stands and every payment of it.
class DebtDetailScreen extends ConsumerWidget {
  const DebtDetailScreen(this.debtId, {super.key});
  final int debtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(debtStatesProvider);
    final state = states.value?.where((s) => s.debt.id == debtId).firstOrNull;
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: Text(state?.name ?? ''),
          actions: state == null
              ? const [HelpButton(HelpTopic.debtPurchases)]
              : [
                  HelpButton(debtHelp(state.debt)),
                  IconButton(
                    tooltip: 'ویرایش',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => open(switch (state.debt.kind) {
                      DebtKind.loan => LoanFormScreen(existing: state),
                      DebtKind.purchase => PurchaseDebtFormScreen(
                        existing: state,
                      ),
                      DebtKind.investment => InvestmentFormScreen(
                        purchase: state.investment,
                      ),
                    }),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    color: context.palette.expense,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, ref, state),
                  ),
                ],
        ),
        // A builder, so that what is below sees whether amounts are hidden.
        body: Builder(
          builder: (context) => state != null
              ? _body(context, ref, state)
              : states.hasError
              ? ErrorView(states.error!)
              : states.hasValue
              // Deleted, or made a paid purchase, from the form above.
              ? const Center(child: Text('این مورد دیگر در وام و قسط‌ها نیست'))
              : const LoadingView(),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, DebtState state) {
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final due = state.nextDue;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        AppCard(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('مانده', style: muted),
              AmountText(state.remaining, fontSize: 24),
              Text(
                'پرداخت‌شده ${maskable(context, formatNumber(state.paid))} '
                'از ${maskable(context, formatNumber(state.total))}',
                style: muted,
              ),
              if (due != null)
                Text(
                  'سررسید بعدی: ${formatJalaliDate(due)} · '
                  '${maskable(context, formatNumber(state.nextDueAmount))}',
                  style: const TextStyle(fontSize: 13),
                ),
            ],
          ),
        ),
        if (state.remaining > 0) ...[
          const SizedBox(height: 12),
          GradientButton(
            label: 'پرداخت',
            onPressed: () => open(PaymentFormScreen(state: state)),
          ),
        ],
        if (state.debt.serviceId != null)
          TextButton.icon(
            icon: const Icon(Icons.link_off),
            label: const Text('جدا کردن از سرویس'),
            onPressed: () =>
                ref.read(creditRepositoryProvider).detach(state.debt.id),
          ),
        const SectionTitle('پرداخت‌ها'),
        if (state.payments.isEmpty && state.debt.paidBefore == 0)
          Text('هنوز پرداختی ثبت نشده است', style: muted),
        if (state.payments.isNotEmpty)
          AppListCard(
            children: [
              for (final p in state.payments)
                TransactionTile(
                  type: TransactionType.expense,
                  amount: p.amount,
                  iconKey: 'installments',
                  title: p.note.isEmpty ? state.name : p.note,
                  titleLines: 2,
                  details: [formatJalaliDate(p.date)],
                  onTap: () => _openPayment(context, ref, state, p),
                ),
            ],
          ),
        if (state.debt.paidBefore > 0) ...[
          const SizedBox(height: 8),
          Text(
            'پیش از ثبت داده شده: '
            '${maskable(context, formatToman(state.debt.paidBefore))}',
            style: muted,
          ),
        ],
      ],
    );
  }

  Future<void> _openPayment(
    BuildContext context,
    WidgetRef ref,
    DebtState state,
    Payment payment,
  ) async {
    final navigator = Navigator.of(context);
    Widget? screen;
    if (payment.isTransaction) {
      final entry = (ref.read(allTransactionsProvider).value ?? const [])
          .where((t) => t.id == payment.id)
          .firstOrNull;
      if (entry != null) screen = TransactionFormScreen(entry: entry);
    } else {
      final row = (ref.read(investmentPaymentsProvider).value ?? const [])
          .where((p) => p.id == payment.id)
          .firstOrNull;
      if (row != null) {
        screen = PaymentFormScreen(state: state, payment: row);
      }
    }
    if (screen != null) {
      await navigator.push(MaterialPageRoute(builder: (_) => screen!));
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DebtState state,
  ) async {
    final investment = state.investment;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // A credit purchase recorded its own transactions, so they go with it.
    final credit = state.debt.serviceId != null || state.debt.cashPart > 0;
    final confirmed = await confirmDelete(
      context,
      title: 'حذف',
      message: investment != null
          ? 'این خرید و قسط‌های ثبت‌شده‌اش حذف می‌شود.'
          : credit
          ? 'این خرید حذف می‌شود و تراکنش‌هایش هم حذف می‌شود.'
          : 'این مورد حذف می‌شود. تراکنش‌هایش می‌مانند.',
    );
    if (!confirmed) return;
    final debts = ref.read(debtRepositoryProvider);
    final creditPurchases = ref.read(creditRepositoryProvider);
    final investments = ref.read(investmentRepositoryProvider);
    try {
      if (investment != null) {
        await investments.deletePurchase(investment.id);
      } else if (credit) {
        await creditPurchases.removePurchase(state.debt.id);
      } else {
        await debts.delete(state.debt.id);
      }
      navigator.pop();
    } on StateError {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'این تغییر، مقدارِ فروخته‌شده را از موجودی بیشتر می‌کند. '
            'اول آن فروش را اصلاح کنید.',
          ),
        ),
      );
    }
  }
}
