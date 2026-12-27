import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/claim_repository.dart';
import '../../domain/claim_math.dart';

final claimRepositoryProvider = Provider<ClaimRepository>(
  (ref) => ClaimRepository(ref.watch(databaseProvider)),
);

final claimsProvider = StreamProvider<List<Claim>>(
  (ref) => ref.watch(claimRepositoryProvider).watchClaims(),
);

final claimPaymentsProvider = StreamProvider<List<ClaimPayment>>(
  (ref) => ref.watch(claimRepositoryProvider).watchPayments(),
);

/// Where every claim stands; loading until both lists have arrived.
final claimStatesProvider = Provider<AsyncValue<List<ClaimState>>>((ref) {
  final claims = ref.watch(claimsProvider);
  final payments = ref.watch(claimPaymentsProvider);
  for (final value in <AsyncValue<Object>>[claims, payments]) {
    if (value.hasError) {
      return AsyncValue.error(value.error!, value.stackTrace!);
    }
  }
  if (!claims.hasValue || !payments.hasValue) return const AsyncValue.loading();
  return AsyncValue.data(
    claimStates(claims: claims.value!, payments: payments.value!),
  );
});
