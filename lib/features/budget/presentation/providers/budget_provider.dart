import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../debts/presentation/providers/debts_provider.dart';
import '../../../gifts/presentation/providers/gifts_provider.dart';
import '../../../investments/presentation/providers/investments_provider.dart';
import '../../data/budget_repository.dart';
import '../../data/goal_repository.dart';
import '../../domain/goal_math.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(ref.watch(databaseProvider));
});

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(ref.watch(databaseProvider));
});

final budgetsProvider = StreamProvider<List<Budget>>((ref) {
  return ref.watch(budgetRepositoryProvider).watchAll();
});

final goalsProvider = StreamProvider<List<Goal>>((ref) {
  return ref.watch(goalRepositoryProvider).watchAll();
});

/// The goals as they are shown: see [withInvestments]. A form that saves a
/// goal takes it from [goalsProvider].
final countedGoalsProvider = Provider<AsyncValue<List<Goal>>>((ref) {
  final goals = ref.watch(goalsProvider);
  if (!(goals.value?.any((g) => g.countsInvestments) ?? false)) return goals;

  final investments = ref.watch(investmentsProvider);
  final sales = ref.watch(investmentSalesProvider);
  final debts = ref.watch(debtStatesProvider);
  final topUps = ref.watch(investmentTopUpsProvider);
  final gifts = ref.watch(giftsProvider);
  for (final value in <AsyncValue<Object>>[
    investments,
    sales,
    debts,
    topUps,
    gifts,
  ]) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
    if (!value.hasValue) return const AsyncLoading();
  }
  return AsyncData(
    withInvestments(
      goals.requireValue,
      investedMoney(
        investments.requireValue,
        sales.requireValue,
        debts.requireValue,
        topUps: topUps.requireValue,
        gifts: gifts.requireValue,
      ),
    ),
  );
});
