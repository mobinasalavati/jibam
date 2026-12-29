import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../payments/presentation/undo_bar.dart';
import '../domain/credit_math.dart';
import '../domain/debt_math.dart';
import 'credit_purchase_form_screen.dart';
import 'credit_service_form_screen.dart';
import 'debt_card.dart';
import 'providers/debts_provider.dart';

/// What a service's card and page say about it.
({int available, int due}) creditSummary(
  CreditService service,
  List<DebtState> all,
) {
  final own = [
    for (final s in all)
      if (s.debt.serviceId == service.id) s,
  ];
  return (
    available: creditAvailable(service.creditLimit, own),
    due: own.fold(0, (sum, s) => sum + s.dueByMonthEnd),
  );
}

/// One credit service: its limit, what is due and its purchases.
class CreditServiceScreen extends ConsumerStatefulWidget {
  const CreditServiceScreen(this.serviceId, {super.key});
  final int serviceId;

  @override
  ConsumerState<CreditServiceScreen> createState() => _State();
}

class _State extends ConsumerState<CreditServiceScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(creditServicesProvider);
    final states = ref.watch(debtStatesProvider);
    final service = services.value
        ?.where((s) => s.id == widget.serviceId)
        .firstOrNull;

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: Text(service?.name ?? ''),
          actions: [
            const HelpButton(HelpTopic.creditService),
            if (service != null)
              IconButton(
                tooltip: 'ویرایش',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _edit(service),
              ),
          ],
        ),
        bottomAction: service == null
            ? null
            : GradientButton(
                label: 'خرید جدید',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CreditPurchaseFormScreen(service.id),
                  ),
                ),
              ),
        // A builder, so that what is below sees whether amounts are hidden.
        body: Builder(
          builder: (context) {
            if (services.hasError) return ErrorView(services.error!);
            if (states.hasError) return ErrorView(states.error!);
            if (!services.hasValue || !states.hasValue) {
              return const LoadingView();
            }
            if (service == null) {
              return const Center(child: Text('این سرویس دیگر نیست'));
            }
            return _body(context, service, states.requireValue);
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    CreditService service,
    List<DebtState> all,
  ) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final summary = creditSummary(service, all);
    final own = [
      for (final s in all)
        if (s.debt.serviceId == service.id) s,
    ];
    final alone = [
      for (final s in all)
        if (s.debt.kind == DebtKind.purchase &&
            s.debt.serviceId == null &&
            s.remaining > 0)
          s,
    ];
    final settled = [
      for (final s in own)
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
              Text('باقی‌مانده‌ی اعتبار', style: muted),
              AmountText(summary.available, fontSize: 24),
              Text(
                'سقف ${maskable(context, formatNumber(service.creditLimit))}',
                style: muted,
              ),
              if (summary.due > 0)
                Text(
                  'این ماه: ${maskable(context, formatNumber(summary.due))}',
                  style: const TextStyle(fontSize: 13),
                ),
            ],
          ),
        ),
        if (summary.due > 0) ...[
          const SizedBox(height: 12),
          GradientButton(
            label: 'پرداخت قسط این ماه',
            onPressed: () => _payMonth(own),
          ),
        ],
        for (final state in own)
          if (state.remaining > 0) ...[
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
        if (alone.isNotEmpty) ...[
          const SizedBox(height: 10),
          TextButton.icon(
            icon: const Icon(Icons.link),
            label: const Text('وصل کردن قسطی‌های قبلی'),
            onPressed: () => _attach(alone),
          ),
        ],
      ],
    );
  }

  Future<void> _edit(CreditService service) async {
    final navigator = Navigator.of(context);
    final deleted = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => CreditServiceFormScreen(existing: service),
      ),
    );
    if (deleted == true && mounted) navigator.pop();
  }

  /// For a dialog, which is outside what hides the page's amounts.
  String Function(int) _money() => ref.read(hideAmountsProvider)
      ? (_) => HiddenAmounts.mask
      : formatToman;

  Future<void> _payMonth(List<DebtState> own) async {
    if (_busy) return;
    _busy = true;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(creditRepositoryProvider);
    final now = ref.read(nowProvider);
    final end = JalaliMonth.of(now).endExclusive;
    final rows = [
      for (final s in own)
        for (final row in s.upcoming)
          if (row.date.isBefore(end)) row,
    ];
    final sum = rows.fold(0, (total, row) => total + row.amount);
    final money = _money();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('پرداخت قسط این ماه'),
        content: Text(
          '${rows.length} قسط، جمعاً ${money(sum)}، به تاریخ امروز در '
          'هزینه‌ها ثبت می‌شود.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ثبت'),
          ),
        ],
      ),
    );
    try {
      if (yes != true) return;
      final receipts = await repository.payMonth(widget.serviceId, now: now);
      showUndo(
        messenger,
        '${receipts.length} قسط ثبت شد',
        () => repository.undoPayments(receipts),
      );
    } on StateError {
      messenger.showSnackBar(const SnackBar(content: Text('ثبت نشد')));
    } finally {
      _busy = false;
    }
  }

  Future<void> _attach(List<DebtState> alone) async {
    if (_busy) return;
    _busy = true;
    final repository = ref.read(creditRepositoryProvider);
    final picked = <int>{};
    final money = _money();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('کدام‌ها از این سرویس‌اند؟'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final s in alone)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: picked.contains(s.debt.id),
                    title: Text(s.name),
                    subtitle: Text('مانده: ${money(s.remaining)}'),
                    onChanged: (on) => setState(
                      () => on!
                          ? picked.add(s.debt.id)
                          : picked.remove(s.debt.id),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('انصراف'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('وصل کن'),
            ),
          ],
        ),
      ),
    );
    try {
      if (yes == true && picked.isNotEmpty) {
        await repository.attach(widget.serviceId, picked.toList());
      }
    } finally {
      _busy = false;
    }
  }
}
