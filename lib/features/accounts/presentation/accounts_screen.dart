import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import 'account_form_screen.dart';
import 'providers/accounts_provider.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('حساب‌ها')),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('هنوز حسابی اضافه نکرده‌اید'));
          }
          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              final balanceAsync = ref.watch(accountBalanceProvider(account));
              return ListTile(
                leading: Icon(
                  account.type == AccountType.cash
                      ? Icons.payments_outlined
                      : Icons.credit_card,
                ),
                title: Text(account.name),
                subtitle: balanceAsync.when(
                  data: (balance) => Text(formatToman(balance)),
                  loading: () => const Text('...'),
                  error: (_, _) => const Text('خطا'),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AccountFormScreen(account: account),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('خطا: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AccountFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
