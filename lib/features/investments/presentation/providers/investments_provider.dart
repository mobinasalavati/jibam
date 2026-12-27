import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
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

/// What is held now; loading until both lists have arrived.
final portfolioProvider = Provider<AsyncValue<Portfolio>>((ref) {
  final purchases = ref.watch(investmentsProvider);
  final sales = ref.watch(investmentSalesProvider);
  return purchases.when(
    loading: () => const AsyncLoading(),
    error: AsyncError.new,
    data: (p) => sales.whenData((s) => portfolioAsOf(p, s)),
  );
});
