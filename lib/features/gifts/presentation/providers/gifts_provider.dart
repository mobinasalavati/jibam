import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database.dart';
import '../../../../core/database/database_provider.dart';
import '../../data/gift_repository.dart';

final giftRepositoryProvider = Provider<GiftRepository>(
  (ref) => GiftRepository(ref.watch(databaseProvider)),
);

final giftsProvider = StreamProvider<List<Gift>>(
  (ref) => ref.watch(giftRepositoryProvider).watchAll(),
);
