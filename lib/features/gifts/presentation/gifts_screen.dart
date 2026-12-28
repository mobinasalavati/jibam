import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/fold_name.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import 'gift_form_screen.dart';
import 'providers/gifts_provider.dart';

/// What was given to whom.
class GiftsScreen extends ConsumerWidget {
  const GiftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gifts = ref.watch(giftsProvider);
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(title: const Text('هدیه‌ها')),
        bottomAction: GradientButton(
          label: 'هدیه‌ی جدید',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const GiftFormScreen()),
          ),
        ),
        body: gifts.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => all.isEmpty
              ? const EmptyState(
                  'هدیه‌هایی که داده‌ای را اینجا ثبت کن.',
                  icon: Icons.card_giftcard,
                )
              : _list(all),
        ),
      ),
    );
  }

  Widget _list(List<Gift> all) {
    // Newest first; those without a date last.
    final sorted = [...all]
      ..sort((a, b) {
        final byDate = (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0));
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    final people = <String, List<Gift>>{};
    for (final gift in sorted) {
      people.putIfAbsent(foldName(gift.person), () => []).add(gift);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (final gifts in people.values) ...[
          SectionTitle(gifts.first.person),
          AppListCard(children: [for (final gift in gifts) _GiftRow(gift)]),
        ],
      ],
    );
  }
}

class _GiftRow extends StatelessWidget {
  const _GiftRow(this.gift);
  final Gift gift;

  @override
  Widget build(BuildContext context) {
    final date = gift.date;
    final amount = gift.amount;
    final details = [
      if (date != null) formatJalaliDate(date),
      if (gift.source == GiftSource.investment) 'از سرمایه',
      if (amount != null) maskable(context, formatToman(amount)),
    ].join(' · ');
    return ListTile(
      title: Text(gift.title),
      subtitle: details.isEmpty ? null : Text(details),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => GiftFormScreen(gift: gift)),
      ),
    );
  }
}
