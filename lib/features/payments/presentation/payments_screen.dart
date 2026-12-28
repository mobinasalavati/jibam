import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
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
import '../../debts/domain/debt_math.dart';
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

/// The name a recurring rule goes by: its note, else its category.
String ruleName(RecurringTransaction rule, Map<int, String> categoryNames) =>
    rule.note.isNotEmpty
    ? rule.note
    : categoryNames[rule.categoryId] ?? 'بدون دسته';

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

  static const _muted = TextStyle(fontSize: 12, color: AppColors.textMuted);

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
        ? paidThisMonth(
            transactions:
                ref.watch(allTransactionsProvider).value ?? const [],
            investmentPayments:
                ref.watch(investmentPaymentsProvider).value ?? const [],
            states: states,
            categoryNames: names,
            now: now,
          )
        : const <PaidLine>[];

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
              Text('پرداخت‌نشده‌ی ${shown.month.name}', style: _muted),
              AmountText(shown.total, fontSize: 24),
              if (states.isNotEmpty)
                Text(
                  'مانده‌ی همه‌ی قسط‌ها: '
                  '${maskable(context, formatToman(left))}',
                  style: _muted,
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (shown.lines.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: const Text(
              'چیزی برای پرداخت در این ماه نیست',
              textAlign: TextAlign.center,
              style: _muted,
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
            children: [
              for (final p in paid)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.check, color: AppColors.primary),
                  title: Text(p.name),
                  subtitle: Text(formatJalaliDate(p.date)),
                  trailing: Text(maskable(context, formatNumber(p.amount))),
                ),
            ],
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
    required bool late,
    List<Widget> actions = const [],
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
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    late ? '$detail · عقب‌افتاده' : detail,
                    style: TextStyle(
                      fontSize: 11,
                      color: late ? AppColors.expense : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              maskable(context, formatNumber(amount)),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: actions),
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
    final late = daysUntil(line.date, now) < 0;
    if (!isFrequent(line.rule.frequency)) {
      return _card(
        context,
        name: name,
        detail: '${formatJalaliDate(line.date)} · تکراری',
        amount: line.amount,
        late: late,
        actions: [
          FilledButton.tonal(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  DueDialog(line.dues.first, title: name, now: now),
            ),
            child: const Text('پرداخت کردم'),
          ),
        ],
      );
    }
    final due = line.dueBy(now);
    return _card(
      context,
      name: name,
      detail:
          'تکراری · ${line.dues.length} نوبت'
          '${due.isEmpty ? '' : ' (${due.length} تا امروز)'}',
      amount: line.amount,
      late: late,
      actions: [
        if (due.isNotEmpty) ...[
          TextButton(
            onPressed: () => _all(context, name, due, pay: false),
            child: const Text('رد همه'),
          ),
          FilledButton.tonal(
            onPressed: () => _all(context, name, due, pay: true),
            child: const Text('پرداخت همه'),
          ),
        ],
      ],
    );
  }

  /// Pays or sets aside every time that has come, each on its own day.
  Future<void> _all(
    BuildContext context,
    String name,
    List<UnpaidDue> due, {
    required bool pay,
  }) async {
    if (_busy) return;
    final repository = ref.read(recurringRepositoryProvider);
    final sum = due.fold(0, (sum, d) => sum + d.amount);
    final sure = await askToGo(
      context,
      title: name,
      message: pay
          ? '${due.length} نوبت، جمعاً ${formatToman(sum)}، '
                'هر کدام با تاریخ خودش ثبت می‌شود.'
          : '${due.length} نوبت بدون ثبت هزینه کنار گذاشته می‌شود.',
      action: pay ? 'ثبت کن' : 'کنار بگذار',
    );
    if (!sure) return;
    _busy = true;
    try {
      for (final d in due) {
        if (pay) {
          await repository.pay(d.rule.id, d.day, date: d.day);
        } else {
          await repository.skip(d.rule.id, d.day);
        }
      }
    } finally {
      _busy = false;
    }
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
    late: daysUntil(line.date, now) < 0,
    actions: [
      if (line.isNext)
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PaymentFormScreen(state: line.state),
            ),
          ),
          child: const Text('پرداخت کردم'),
        ),
    ],
  );
}
