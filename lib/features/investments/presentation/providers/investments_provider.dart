import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../../gifts/presentation/providers/gifts_provider.dart';
import '../../data/investment_repository.dart';
import '../../domain/holdings.dart';

final investmentRepositoryProvider = Provider<InvestmentRepository>(
  (ref) => InvestmentRepository(ref.watch(databaseProvider)),
);

final investmentsProvider = StreamProvider<List<Investment>>(
  (ref) => ref.watch(investmentRepositoryProvider).watchPurchases(),
);

final investmentSalesProvider = StreamProvider<List<InvestmentSale>>(
  (ref) => ref.watch(investmentRepositoryProvider).watchSales(),
);

final investmentTopUpsProvider = StreamProvider<List<InvestmentTopUp>>(
  (ref) => ref.watch(investmentRepositoryProvider).watchTopUps(),
);

/// What is held now; loading until all three lists have arrived.
final portfolioProvider = Provider<AsyncValue<Portfolio>>((ref) {
  final purchases = ref.watch(investmentsProvider);
  final sales = ref.watch(investmentSalesProvider);
  final topUps = ref.watch(investmentTopUpsProvider);
  if (topUps.hasError) return AsyncError(topUps.error!, topUps.stackTrace!);
  if (!topUps.hasValue) return const AsyncLoading();
  final gifts = ref.watch(giftsProvider);
  if (gifts.hasError) return AsyncError(gifts.error!, gifts.stackTrace!);
  if (!gifts.hasValue) return const AsyncLoading();
  return purchases.when(
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
    data: (p) => sales.whenData(
      (s) => portfolioAsOf(
        p,
        s,
        topUps: topUps.requireValue,
        gifts: gifts.requireValue,
      ),
    ),
  );
});
