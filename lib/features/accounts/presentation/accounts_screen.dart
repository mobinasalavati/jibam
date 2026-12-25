import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/state_views.dart';
import 'account_form_screen.dart';
import 'providers/accounts_provider.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return AppScaffold(
      appBar: AppBar(title: const Text('حساب‌ها')),
      bottomAction: GradientButton(
        icon: Icons.add,
        label: 'حساب جدید',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AccountFormScreen())),
      ),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const EmptyState(
              'هنوز حسابی اضافه نکرده‌اید',
              icon: Icons.account_balance_wallet_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            itemCount: accounts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final account = accounts[index];
              final balanceAsync = ref.watch(accountBalanceProvider(account));
              return AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AccountFormScreen(account: account),
                  ),
                ),
                child: Row(
                  children: [
                    IconBox(
                      account.type == AccountType.cash
                          ? Icons.payments_outlined
                          : Icons.credit_card,
                      size: 44,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        account.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: balanceAsync.when(
                        data: (balance) => AmountText(
                          balance,
                          color: balance < 0 ? AppColors.expense : null,
                          alignment: AlignmentDirectional.centerEnd,
                        ),
                        loading: () => const Text('...'),
                        error: (_, _) => const Text('خطا'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error),
      ),
    );
  }
}
