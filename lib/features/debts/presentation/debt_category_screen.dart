import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../domain/debt_category.dart';
import '../domain/debt_math.dart';
import 'credit_purchase_form_screen.dart';
import 'credit_service_form_screen.dart';
import 'debt_card.dart';
import 'loan_form_screen.dart';
import 'month_card.dart';
import 'providers/debts_provider.dart';
import 'purchase_debt_form_screen.dart';
import 'service_card.dart';

String categoryTitle(DebtCategory category) => switch (category) {
  DebtCategory.loans => 'وام‌ها',
  DebtCategory.purchases => 'خرید قسطی',
  DebtCategory.services => 'سرویس‌ها',
};

/// The help of the category a debt belongs to.
HelpTopic debtHelp(Debt debt) => debt.kind == DebtKind.loan
    ? HelpTopic.debtLoans
    : debt.serviceId != null
    ? HelpTopic.debtServices
    : HelpTopic.debtPurchases;

/// One kind of debt: its months, its debts and the way to add one.
class DebtCategoryScreen extends ConsumerWidget {
  const DebtCategoryScreen(this.category, {super.key});
  final DebtCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(debtStatesProvider);
    final services = ref.watch(creditServicesProvider).value ?? const [];
    final now = ref.watch(nowProvider);

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: Text(categoryTitle(category)),
          actions: [
            HelpButton(switch (category) {
              DebtCategory.loans => HelpTopic.debtLoans,
              DebtCategory.purchases => HelpTopic.debtPurchases,
              DebtCategory.services => HelpTopic.debtServices,
            }),
          ],
        ),
        bottomAction: _actions(context, services),
        body: states.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => _list(context, all, services, now),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, List<CreditService> services) {
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    Widget primary(String label, VoidCallback onPressed) => GradientButton(
      key: const Key('add-debt'),
      label: label,
      onPressed: onPressed,
    );
    return switch (category) {
      DebtCategory.loans => primary(
        'وام جدید',
        () => open(const LoanFormScreen()),
      ),
      DebtCategory.purchases => primary(
        'خرید قسطی',
        () => open(const PurchaseDebtFormScreen()),
      ),
      DebtCategory.services => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (services.isNotEmpty) ...[
            primary('خرید جدید', () => _buy(context, services)),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            key: const Key('add-service'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () => open(const CreditServiceFormScreen()),
            child: const Text('تعریف سرویس تازه'),
          ),
        ],
      ),
    };
  }

  Future<void> _buy(BuildContext context, List<CreditService> services) async {
    final navigator = Navigator.of(context);
    final id = services.length == 1
        ? services.single.id
        : await showDialog<int>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('از کدام سرویس؟'),
              children: [
                for (final service in services)
                  SimpleDialogOption(
                    onPressed: () => Navigator.of(context).pop(service.id),
                    child: Text(service.name),
                  ),
              ],
            ),
          );
    if (id == null) return;
    await navigator.push(
      MaterialPageRoute(builder: (_) => CreditPurchaseFormScreen(id)),
    );
  }

  Widget _list(
    BuildContext context,
    List<DebtState> all,
    List<CreditService> services,
    DateTime now,
  ) {
    final own = inCategory(category, all);
    final byService = category == DebtCategory.services;
    final open = [
      for (final s in own)
        if (s.remaining > 0) s,
    ];
    final settled = [
      for (final s in own)
        if (s.remaining <= 0) s,
    ];
    List<DebtState> of(CreditService service) => [
      for (final s in open)
        if (s.debt.serviceId == service.id) s,
    ];
    final cards = byService
        ? [
            for (final service in [
              ...nearestFirst([
                for (final s in services)
                  if (of(s).isNotEmpty) s,
              ], (s) => nearestDue(of(s))),
              for (final s in services)
                if (of(s).isEmpty) s,
            ])
              ServiceCard(service, all, now),
          ]
        : [
            for (final state in nearestFirst(open, (s) => s.nextDue))
              DebtCard(state),
          ];
    final nothing = switch (category) {
      DebtCategory.loans => 'وامی برای پرداخت نداری',
      DebtCategory.purchases => 'خرید قسطی‌ای برای پرداخت نداری',
      DebtCategory.services => 'از سرویس‌ها قسطی نداری',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (open.isEmpty)
          EmptyState(nothing, icon: Icons.account_balance_outlined)
        else
          MonthCard(
            own,
            now,
            serviceNames: {
              if (byService)
                for (final s in services) s.id: s.name,
            },
          ),
        for (final card in cards) ...[const SizedBox(height: 10), card],
        // A service's settled purchases are on its own page.
        if (!byService && settled.isNotEmpty) ...[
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
