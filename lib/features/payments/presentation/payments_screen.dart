import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../debts/data/debt_repository.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/presentation/debt_card.dart' show daysLeftText;
import '../../debts/presentation/payment_form_screen.dart';
import '../../debts/presentation/providers/debts_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../recurring/domain/recurring_schedule.dart';
import '../../recurring/presentation/providers/recurring_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/month_payments.dart';
import 'due_dialog.dart';
import 'providers/payments_provider.dart';
import 'undo_bar.dart';

/// What there is to pay, month by month: recurring costs and installments.
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  /// Null stands for this month, so that it follows the calendar.
  JalaliMonth? _picked;
  bool _busy = false;

  static TextStyle _muted(BuildContext context) =>

      TextStyle(fontSize: 12, color: context.palette.textMuted);

  @override
  Widget build(BuildContext context) {
    final months = ref.watch(paymentMonthsProvider);
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('پرداخت‌های این ماه'),
          actions: const [HelpButton(HelpTopic.payments)],
        ),
        body: months.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => Builder(builder: (context) => _list(context, all)),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<PaymentMonth> months) {
    final now = ref.watch(nowProvider);
    final states =
        ref.watch(debtStatesProvider).value ?? const <DebtState>[];
    final names = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c.name,
    };
    var index = months.indexWhere((m) => m.month == _picked);
    if (index < 0) index = 0;
    final shown = months[index];
    final left = states.fold(
      0,
      (sum, s) => s.remaining > 0 ? sum + s.remaining : sum,
    );
    final paid = index == 0
        ? ref.watch(paidThisMonthProvider)
        : const <PaidLine>[];

    final skipped = skippedIn(
      shown.month,
      dues: ref.watch(recurringDuesProvider).value ?? const [],
      rules: ref.watch(recurringTransactionsProvider).value ?? const [],
      paidDueIds: {
        for (final t
            in ref.watch(allTransactionsProvider).value ??
                const <TransactionEntry>[])
          ?t.dueId,
      },
      categoryNames: names,
      late: index == 0,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        AppCard(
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
                                ? months[k].month.name
                                : '${months[k].month.name} '
                                      '${months[k].month.year}',
                          ),
                          selected: k == index,
                          showCheckmark: false,
                          onSelected: (_) => setState(
                            () => _picked = k == 0 ? null : months[k].month,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text('پرداخت‌نشده‌ی ${shown.month.name}', style: _muted(context)),
              AmountText(shown.total, fontSize: 24),
              if (states.isNotEmpty)
                Text(
                  'مانده‌ی همه‌ی قسط‌ها: '
                  '${maskable(context, formatToman(left))}',
                  style: _muted(context),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (shown.lines.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Text(
              'چیزی برای پرداخت در این ماه نیست',
              textAlign: TextAlign.center,
              style: _muted(context),
            ),
          )
        else
          for (final line in shown.lines) ...[
            switch (line) {
              RecurringLine() => _recurring(context, line, names, now),
              InstallmentLine() => _installment(context, line, now),
            },
            const SizedBox(height: 8),
          ],
        if (paid.isNotEmpty) ...[
          const SectionTitle('پرداخت‌شده در این ماه'),
          AppListCard(
            children: [for (final p in paid) _paidRow(context, p, now)],
          ),
        ],
        if (skipped.isNotEmpty) ...[
          const SectionTitle('ردشده‌ها'),
          AppListCard(
            children: [for (final l in skipped) _skippedRow(context, l, now)],
          ),
        ],
      ],
    );
  }

  Widget _card(
    BuildContext context, {
    required String name,
    required String detail,
    required int amount,
    required int days,
    required VoidCallback onPay,
  }) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    days < 0 ? '$detail · عقب‌افتاده' : detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: days < 0
                          ? context.palette.expense
                          : context.palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  maskable(context, formatNumber(amount)),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  daysLeftText(days),
                  style: TextStyle(
                    fontSize: 11,
                    color: days < 0
                        ? context.palette.expense
                        : context.palette.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonal(
            onPressed: onPay,
            child: const Text('پرداخت کردم'),
          ),
        ),
      ],
    ),
  );

  Widget _recurring(
    BuildContext context,
    RecurringLine line,
    Map<int, String> names,
    DateTime now,
  ) {
    final name = ruleName(line.rule, names);
    final frequent = isFrequent(line.rule.frequency);
    final due = line.dueBy(now);
    return _card(
      context,
      name: name,
      detail: frequent
          ? 'تکراری · ${line.dues.length} نوبت'
                '${due.isEmpty ? '' : ' (${due.length} تا امروز)'}'
          : '${formatJalaliDate(line.date)} · تکراری',
      amount: line.amount,
      days: daysUntil(line.date, now),
      onPay: () => frequent && due.isNotEmpty
          ? _all(context, name, due, now)
          : _one(context, line.dues.first, name, now),
    );
  }

  Future<void> _one(
    BuildContext context,
    UnpaidDue due,
    String name,
    DateTime now,
  ) async {
    final repository = ref.read(recurringRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await showDialog<DueOutcome>(
      context: context,
      builder: (_) => DueDialog(due, title: name, now: now),
    );
    if (outcome == null) return;
    final id = due.rule.id;
    final days = [due.day];
    showUndo(
      messenger,
      outcome == DueOutcome.paid ? 'پرداخت ثبت شد' : 'کنار گذاشته شد',
      () => outcome == DueOutcome.paid
          ? repository.unpay(id, days, now: now)
          : repository.unskip(id, days, now: now),
    );
  }

  /// Pays or sets aside every time that has come, each on its own day.
  Future<void> _all(
    BuildContext context,
    String name,
    List<UnpaidDue> due,
    DateTime now,
  ) async {
    if (_busy) return;
    final repository = ref.read(recurringRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final sum = due.fold(0, (sum, d) => sum + d.amount);
    // The dialog opens outside the page, where amounts are not hidden.
    final message =
        '${due.length} نوبت، جمعاً ${maskable(context, formatToman(sum))}. '
        'با «پرداخت» هر کدام با تاریخ خودش ثبت می‌شود.';
    final pay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('رد همه'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('پرداخت'),
          ),
        ],
      ),
    );
    if (pay == null || _busy) return;
    final id = due.first.rule.id;
    final done = <DateTime>[];
    _busy = true;
    try {
      for (final d in due) {
        if (pay) {
          if (await repository.pay(id, d.day, date: d.day)) done.add(d.day);
        } else {
          await repository.skip(id, d.day);
          done.add(d.day);
        }
      }
    } finally {
      _busy = false;
    }
    if (done.isEmpty) return;
    showUndo(
      messenger,
      pay
          ? '${done.length} نوبت ثبت شد'
          : '${done.length} نوبت کنار گذاشته شد',
      () => pay
          ? repository.unpay(id, done, now: now)
          : repository.unskip(id, done, now: now),
    );
  }

  Widget _installment(
    BuildContext context,
    InstallmentLine line,
    DateTime now,
  ) => _card(
    context,
    name: line.state.name,
    detail: '${formatJalaliDate(line.date)} · قسط',
    amount: line.amount,
    days: daysUntil(line.date, now),
    onPay: () => _payInstallment(context, line.state),
  );

  Future<void> _payInstallment(BuildContext context, DebtState state) async {
    final repository = ref.read(debtRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final receipt = await Navigator.of(context).push<PaymentReceipt>(
      MaterialPageRoute(builder: (_) => PaymentFormScreen(state: state)),
    );
    if (receipt == null) return;
    showUndo(messenger, 'پرداخت ثبت شد', () => repository.undoPay(receipt));
  }

  Widget _paidRow(BuildContext context, PaidLine paid, DateTime now) =>
      ListTile(
        dense: true,
        leading: Icon(Icons.check, color: context.palette.primary),
        title: Text(paid.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${formatJalaliDate(paid.date)} · '
          '${maskable(context, formatNumber(paid.amount))}'
          '${paid.count > 1 ? ' · ${paid.count} نوبت' : ''}',
        ),
        trailing: TextButton(
          onPressed: () => _takeBack(context, paid, now),
          child: const Text('برگشت'),
        ),
      );

  Future<void> _takeBack(
    BuildContext context,
    PaidLine paid,
    DateTime now,
  ) async {
    final recurring = ref.read(recurringRepositoryProvider);
    final debts = ref.read(debtRepositoryProvider);
    final transactions = ref.read(transactionRepositoryProvider);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final amount = maskable(context, formatToman(paid.amount));
    final sure = await askToGo(
      context,
      title: paid.name,
      message: paid.count > 1
          ? '${paid.count} نوبت، جمعاً $amount، دوباره پرداخت‌نشده می‌شود.'
          : paid.varies
          ? '$amount دوباره به بدهی برمی‌گردد. '
                'اگر مبلغ قسط درست نیست، خرید را ویرایش کنید.'
          : 'دوباره پرداخت‌نشده می‌شود.',
      action: 'برگشت',
    );
    if (!sure) return;
    if (paid.dues.isNotEmpty) {
      await recurring.unpay(
        paid.dues.first.recurringId,
        [for (final d in paid.dues) dayOfKey(d.day)],
        now: now,
      );
    } else if (paid.investmentPaymentId case final id?) {
      await debts.deleteInvestmentPayment(id);
    } else {
      await transactions.delete(paid.transactionId!);
    }
  }

  Widget _skippedRow(BuildContext context, SkippedLine line, DateTime now) =>
      ListTile(
        dense: true,
        leading: Icon(Icons.close, color: context.palette.textMuted),
        title: Text(line.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${formatJalaliDate(line.day)} · '
          '${maskable(context, formatNumber(line.amount))}'
          '${line.dues.length > 1 ? ' · ${line.dues.length} نوبت' : ''}',
        ),
        trailing: TextButton(
          onPressed: () => ref
              .read(recurringRepositoryProvider)
              .unskip(
                line.dues.first.recurringId,
                [for (final d in line.dues) dayOfKey(d.day)],
                now: now,
              ),
          child: const Text('برگشت'),
        ),
      );
}
