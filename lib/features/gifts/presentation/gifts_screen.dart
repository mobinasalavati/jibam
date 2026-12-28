import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/fold_name.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../reports/domain/report_period.dart';
import '../domain/gift_filter.dart';
import 'gift_date.dart';
import 'gift_form_screen.dart';
import 'providers/gifts_provider.dart';
import '../../../core/widgets/help_button.dart';

/// What was given and received, under each person.
class GiftsScreen extends ConsumerStatefulWidget {
  const GiftsScreen({super.key});

  @override
  ConsumerState<GiftsScreen> createState() => _GiftsScreenState();
}

class _GiftsScreenState extends ConsumerState<GiftsScreen> {
  final _search = TextEditingController();
  bool? _received;
  int? _year;
  int? _season;
  int? _month;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gifts = ref.watch(giftsProvider);
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('هدیه‌ها'),
          actions: const [HelpButton(HelpTopic.gifts)],
        ),
        bottomAction: GradientButton(
          label: 'هدیه‌ی جدید',
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const GiftFormScreen())),
        ),
        body: gifts.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => all.isEmpty
              ? const EmptyState(
                  'هدیه‌هایی که داده یا گرفته‌ای را اینجا ثبت کن.',
                  icon: Icons.card_giftcard,
                )
              : _list(all),
        ),
      ),
    );
  }

  Widget _list(List<Gift> all) {
    final years = {
      for (final gift in all)
        if (gift.date case final date?) Jalali.fromDateTime(date).year,
    }.toList()..sort((a, b) => b.compareTo(a));
    // A year whose last gift is gone is no longer chosen.
    final year = years.contains(_year) ? _year : null;
    final season = year == null ? null : _season;
    final month = year == null ? null : _month;

    // Newest first; those without a date last.
    final sorted =
        filterGifts(
          all,
          received: _received,
          year: year,
          season: season,
          month: month,
          person: _search.text,
        )..sort((a, b) {
          final byDate = (b.date ?? DateTime(0)).compareTo(
            a.date ?? DateTime(0),
          );
          return byDate != 0 ? byDate : b.id.compareTo(a.id);
        });
    final people = <String, List<Gift>>{};
    for (final gift in sorted) {
      people.putIfAbsent(foldName(gift.person), () => []).add(gift);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (label, value) in const [
              ('همه', null),
              ('دادم', false),
              ('گرفتم', true),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _received == value,
                onSelected: (_) => setState(() => _received = value),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // The year on its own line, so that nothing is cut on a phone.
        _choice('سال', year, {for (final y in years) y: '$y'}, (value) {
          _year = value;
          _season = _month = null;
        }),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _choice(
                'فصل',
                season,
                {for (var i = 0; i < 4; i++) i: seasonNames[i]},
                year == null
                    ? null
                    : (value) {
                        _season = value;
                        _month = null;
                      },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _choice(
                'ماه',
                month,
                {for (var i = 1; i <= 12; i++) i: Jalali(1400, i).formatter.mN},
                year == null
                    ? null
                    : (value) {
                        _month = value;
                        _season = null;
                      },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          inputFormatters: latinDigits,
          controller: _search,
          decoration: const InputDecoration(
            labelText: 'جستجوی اسم',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (people.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('هدیه‌ای پیدا نشد.', textAlign: TextAlign.center),
          ),
        for (final gifts in people.values) ...[
          SectionTitle(gifts.first.person),
          AppListCard(children: [for (final gift in gifts) _GiftRow(gift)]),
        ],
      ],
    );
  }

  /// One of the three time choices; greyed out without [onChosen].
  Widget _choice(
    String label,
    int? value,
    Map<int, String> options,
    ValueChanged<int?>? onChosen,
  ) {
    final names = {null: 'همه', ...options};
    return DropdownButtonFormField<int?>(
      // Another choice can clear this one.
      key: ValueKey((label, value)),
      initialValue: value,
      isExpanded: true,
      borderRadius: BorderRadius.circular(16),
      decoration: InputDecoration(labelText: label),
      items: [
        for (final MapEntry(:key, :value) in names.entries)
          DropdownMenuItem(value: key, child: Text(value)),
      ],
      // What is chosen shrinks rather than being cut, with large text.
      selectedItemBuilder: (context) => [
        for (final name in names.values)
          FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
      ],
      onChanged: onChosen == null
          ? null
          : (value) => setState(() => onChosen(value)),
    );
  }
}

class _GiftRow extends StatelessWidget {
  const _GiftRow(this.gift);
  final Gift gift;

  @override
  Widget build(BuildContext context) {
    final amount = gift.amount;
    final details = [
      if (gift.source == GiftSource.investment) 'از سرمایه',
      if (amount != null) maskable(context, formatToman(amount)),
    ].join(' · ');
    return ListTile(
      title: Text(giftLine(gift)),
      subtitle: details.isEmpty && gift.date == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (details.isNotEmpty) Text(details),
                if (gift.date case final date?) GiftDate(date),
              ],
            ),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => GiftFormScreen(gift: gift))),
    );
  }
}
