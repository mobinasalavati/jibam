import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/now_provider.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../domain/limit_suggestion.dart';
import 'providers/budget_provider.dart';
import 'suggestion_card.dart';

/// «پیشنهاد سقف», under the expense categories.
class LimitSuggestionSection extends ConsumerWidget {
  const LimitSuggestionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // All of them, as accepting a suggestion from partial data would drop
    // the fixed flags.
    final budgets = ref.watch(budgetsProvider).value;
    final transactions = ref.watch(allTransactionsProvider).value;
    final categories = ref.watch(allCategoriesProvider).value;
    final saving = ref.watch(savingProvider).value;
    if (budgets == null ||
        transactions == null ||
        categories == null ||
        saving == null) {
      return const SizedBox.shrink();
    }
    final fixed = {
      for (final b in budgets)
        if (b.isFixed) b.categoryId,
    };
    final suggestion = suggestLimits(
      transactions: transactions,
      fixedCategoryIds: fixed,
      monthly: saving.amount,
      today: ref.watch(nowProvider),
    );
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('پیشنهاد سقف'),
          SuggestionCard(
            suggestion: suggestion,
            monthly: saving.amount,
            categoryNames: {for (final c in categories) c.id: c.name},
            onAccept: () => _accept(context, ref, suggestion, fixed),
          ),
        ],
      ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    LimitSuggestion suggestion,
    Set<int> fixed,
  ) async {
    final repository = ref.read(budgetRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ثبت سقف‌های پیشنهادی'),
        content: const Text('سقف‌های فعلیِ این دسته‌ها جایگزین می‌شوند.'),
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
    if (confirmed != true) return;
    for (final MapEntry(:key, :value) in suggestion.limits.entries) {
      if (value <= 0) continue;
      await repository.save(
        key,
        monthlyLimit: value,
        isFixed: fixed.contains(key),
      );
    }
  }
}
