import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/outing_repository.dart';
import '../outing_view.dart';

final outingRepositoryProvider = Provider<OutingRepository>(
  (ref) => OutingRepository(ref.watch(databaseProvider)),
);

final outingsProvider = StreamProvider<List<Outing>>(
  (ref) => ref.watch(outingRepositoryProvider).watchOutings(),
);

final outingPeopleProvider = StreamProvider<List<OutingPerson>>(
  (ref) => ref.watch(outingRepositoryProvider).watchPeople(),
);

final outingCostsProvider = StreamProvider<List<OutingCost>>(
  (ref) => ref.watch(outingRepositoryProvider).watchCosts(),
);

final outingSharesProvider = StreamProvider<List<OutingShare>>(
  (ref) => ref.watch(outingRepositoryProvider).watchShares(),
);

/// The outings, newest first; loading until all their rows have arrived.
final outingViewsProvider = Provider<AsyncValue<List<OutingView>>>((ref) {
  final outings = ref.watch(outingsProvider);
  final people = ref.watch(outingPeopleProvider);
  final costs = ref.watch(outingCostsProvider);
  final shares = ref.watch(outingSharesProvider);
  final all = <AsyncValue<Object>>[outings, people, costs, shares];
  for (final value in all) {
    if (value.hasError) {
      return AsyncValue.error(value.error!, value.stackTrace!);
    }
  }
  if (all.any((value) => !value.hasValue)) return const AsyncValue.loading();
  final newestFirst = [...outings.value!]
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  // Each table arrives on its own stream: an outing just saved can be here
  // before its people, and is left out until they are.
  final ready = {
    for (final p in people.value!)
      if (p.isMe) p.outingId,
  };
  return AsyncValue.data([
    for (final outing in newestFirst.where((o) => ready.contains(o.id)))
      OutingView(
        outing: outing,
        people: [
          for (final p in people.value!)
            if (p.outingId == outing.id) p,
        ],
        costs: [
          for (final c in costs.value!)
            if (c.outingId == outing.id) c,
        ],
        shares: [
          for (final s in shares.value!)
            if (costs.value!.any(
              (c) => c.id == s.costId && c.outingId == outing.id,
            ))
              s,
        ],
      ),
  ]);
});
