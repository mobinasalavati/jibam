import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import 'investment_form_screen.dart';
import 'investment_tile.dart';
import 'providers/investments_provider.dart';

/// Opens the purchases of an item that still need a quantity, so that it can
/// be sold or given.
void completePurchases(BuildContext context, List<Investment> purchases) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => purchases.length == 1
          ? InvestmentFormScreen(purchase: purchases.single)
          : _Unquantified(purchases),
    ),
  );
}

class _Unquantified extends ConsumerWidget {
  const _Unquantified(this.purchases);
  final List<Investment> purchases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = {for (final p in purchases) p.id};
    final current = ref.watch(investmentsProvider).value ?? purchases;
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(title: const Text('اول مقدارش را بنویس')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final p in current)
                    if (ids.contains(p.id) && p.quantity == null)
                      InvestmentTile.purchase(p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
