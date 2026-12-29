import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../outings/presentation/outing_form_screen.dart';
import '../../outings/presentation/outing_screen.dart';
import '../../outings/presentation/outing_view.dart';
import '../../outings/presentation/providers/outings_provider.dart';
import '../domain/claim_math.dart';
import 'claim_detail_screen.dart';
import 'claim_form_screen.dart';
import 'providers/claims_provider.dart';
import 'settle_form_screen.dart';
import '../../../core/widgets/help_button.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

/// What people owe me and what I owe them.
class ClaimsScreen extends ConsumerStatefulWidget {
  const ClaimsScreen({super.key});

  @override
  ConsumerState<ClaimsScreen> createState() => _ClaimsScreenState();
}

class _ClaimsScreenState extends ConsumerState<ClaimsScreen> {
  /// Null shows both sides.
  ClaimDirection? _side;

  @override
  Widget build(BuildContext context) {
    final states = ref.watch(claimStatesProvider);
    final outings = ref.watch(outingViewsProvider);
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('طلب و بدهی'),
          actions: const [HelpButton(HelpTopic.claims)],
        ),
        bottomAction: Row(
          children: [
            Expanded(
              child: GradientButton(
                label: 'قرض',
                onPressed: () => _open(context, const ClaimFormScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: () => _open(context, const OutingFormScreen()),
                child: const Text('دنگی'),
              ),
            ),
          ],
        ),
        body: states.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error),
          data: (all) => outings.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorView(error),
            data: (views) => all.isEmpty && views.isEmpty
                ? const EmptyState(
                    'پولی که قرض داده‌ای یا گرفته‌ای، یا دنگِ دوستانت را اینجا ثبت کن.',
                    icon: Icons.handshake_outlined,
                  )
                : _list(all, views),
          ),
        ),
      ),
    );
  }

  Widget _list(List<ClaimState> all, List<OutingView> outings) {
    final totals = claimTotals([
      for (final s in all)
        if (s.remaining > 0) s,
    ]);
    final shown = [
      for (final s in all)
        if (_side == null || s.claim.direction == _side) s,
    ];
    final open = [
      for (final s in shown)
        if (s.remaining > 0) s,
    ];
    final settled = [
      for (final s in shown)
        if (s.remaining <= 0) s,
    ]..sort((a, b) => b.claim.date.compareTo(a.claim.date));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        AppCard(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _total('طلبم', totals.owedToMe),
              const SizedBox(height: 8),
              _total('بدهی‌ام', totals.iOwe),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final (side, label) in const [
              (null, 'همه'),
              (ClaimDirection.theyOwe, 'طلبم'),
              (ClaimDirection.iOwe, 'بدهی‌ام'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _side == side,
                showCheckmark: false,
                onSelected: (_) => setState(() => _side = side),
              ),
          ],
        ),
        if (_side != null && shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _side == ClaimDirection.theyOwe ? 'طلبی نیست' : 'بدهی‌ای نیست',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.palette.textMuted),
            ),
          ),
        // An outing has both sides in it.
        if (_side == null && outings.isNotEmpty) ...[
          const SectionTitle('دورهمی‌ها'),
          for (final view in outings) ...[
            _OutingCard(view),
            const SizedBox(height: 10),
          ],
        ],
        for (final group in byPerson(open)) ...[
          SectionTitle(group.person),
          for (final state in group.states) ...[
            _ClaimCard(state),
            const SizedBox(height: 10),
          ],
        ],
        if (settled.isNotEmpty) ...[
          const SectionTitle('تسویه‌شده‌ها'),
          for (final state in settled) ...[
            _ClaimCard(state),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _total(String label, int amount) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 12, color: context.palette.textMuted),
      ),
      AmountText(amount, fontSize: 22),
    ],
  );
}

class _OutingCard extends StatelessWidget {
  const _OutingCard(this.view);
  final OutingView view;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        title: Text(
          view.outing.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${formatJalaliDate(view.outing.date)} · '
          '${maskable(context, formatToman(view.total))}',
          style: TextStyle(fontSize: 12, color: context.palette.textMuted),
        ),
        onTap: () => _open(context, OutingScreen(view.outing.id)),
      ),
    );
  }
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard(this.state);
  final ClaimState state;

  @override
  Widget build(BuildContext context) {
    final claim = state.claim;
    final mine = claim.direction == ClaimDirection.theyOwe;
    final open = state.remaining > 0;
    final side = mine ? 'طلب' : 'بدهی';
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _open(context, ClaimDetailScreen(claim.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                // A settled card has no heading above it to say whose it is.
                '${open ? '' : '${claim.person} · '}$side: '
                // The whole amount: what is left is written under it.
                '${maskable(context, formatToman(claim.amount))}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                [
                  if (claim.note.isNotEmpty) claim.note,
                  formatJalaliDate(claim.date),
                ].join(' · '),
                style: TextStyle(
                  fontSize: 12,
                  color: context.palette.textMuted,
                ),
              ),
              for (final (:payment, :left) in state.history)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${formatJalaliDate(payment.date)} · '
                    '${mine ? 'گرفتم' : 'دادم'} '
                    '${maskable(context, formatNumber(payment.amount))} · '
                    'مانده ${maskable(context, formatNumber(left))}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (open)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonal(
                    onPressed: () => _open(context, SettleFormScreen(state)),
                    child: Text(mine ? 'گرفتم' : 'دادم'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
