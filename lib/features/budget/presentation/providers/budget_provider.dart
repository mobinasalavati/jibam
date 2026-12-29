import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../core/time/now_provider.dart';
import '../../../debts/presentation/providers/debts_provider.dart';
import '../../../investments/domain/valuation.dart';
import '../../../investments/presentation/providers/investments_provider.dart';
import '../../../reports/domain/period_report.dart';
import '../../data/budget_repository.dart';
import '../../data/goal_repository.dart';
import '../../data/saving_repository.dart';
import '../../domain/goal_math.dart';
import '../../domain/monthly_saving.dart';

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

  final value = ref.watch(valuationProvider);
  final debts = ref.watch(debtStatesProvider);
  for (final async in <AsyncValue<Object>>[value, debts]) {
    if (async.hasError) return AsyncError(async.error!, async.stackTrace!);
    if (!async.hasValue) return const AsyncLoading();
  }
  return AsyncData(
    withInvestments(
      goals.requireValue,
      goalMoney(value.requireValue, debts.requireValue),
    ),
  );
});

final savingRepositoryProvider = Provider<SavingRepository>((ref) {
  return SavingRepository(ref.watch(databaseProvider));
});

final manualSavingProvider = StreamProvider<int?>((ref) {
  return ref.watch(savingRepositoryProvider).watchManual();
});

/// «ماهی چقدر»: what the user wrote, or else what was worked out.
final savingProvider =
    Provider<AsyncValue<({int amount, bool manual, bool hadSale})>>((ref) {
      final manual = ref.watch(manualSavingProvider);
      final investments = ref.watch(investmentsProvider);
      final sales = ref.watch(investmentSalesProvider);
      final topUps = ref.watch(investmentTopUpsProvider);
      final debts = ref.watch(debtsProvider);
      final payments = ref.watch(investmentPaymentsProvider);
      for (final value in <AsyncValue<Object?>>[
        manual,
        investments,
        sales,
        topUps,
        debts,
        payments,
      ]) {
        if (value.hasError) return AsyncError(value.error!, value.stackTrace!);
        if (!value.hasValue) return const AsyncLoading();
      }
      final written = manual.value;
      if (written != null) {
        return AsyncData((amount: written, manual: true, hadSale: false));
      }
      final automatic = automaticSaving(
        investmentEntriesOf(
          investments.requireValue,
          sales.requireValue,
          debts.requireValue,
          payments.requireValue,
          topUps: topUps.requireValue,
        ),
        ref.watch(nowProvider),
      );
      return AsyncData((
        amount: automatic.amount,
        manual: false,
        hadSale: automatic.hadSale,
      ));
    });
