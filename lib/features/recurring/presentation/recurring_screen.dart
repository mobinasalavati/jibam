import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/recurrence_frequency_labels.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/recurring_provider.dart';
import 'recurring_form_screen.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurringAsync = ref.watch(recurringTransactionsProvider);
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);

    final accountNames = {
      for (final account in accountsAsync.value ?? const <Account>[])
        account.id: account.name,
    };
    final categories = {
      for (final c in categoriesAsync.value ?? const <Category>[]) c.id: c,
    };

    return AppScaffold(
      appBar: AppBar(title: const Text('تراکنش‌های تکراری')),
      bottomAction: GradientButton(
        icon: Icons.add,
        label: 'تراکنش تکراری جدید',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const RecurringFormScreen())),
      ),
      body: recurringAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              'تراکنش تکراری‌ای ثبت نشده است',
              icon: Icons.repeat,
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            children: [
              AppListCard(
                children: [
                  for (final item in items)
                    TransactionTile(
                      type: item.type,
                      amount: item.amount,
                      iconKey: categories[item.categoryId]?.icon,
                      title: categories[item.categoryId]?.name ?? 'بدون دسته',
                      details: [
                        '${recurrenceFrequencyLabels[item.frequency]} · '
                            '${accountNames[item.accountId] ?? ''}',
                        item.note,
                      ],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RecurringFormScreen(recurring: item),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(error),
      ),
    );
  }
}
