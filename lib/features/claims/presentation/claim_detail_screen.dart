import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../outings/presentation/outing_screen.dart';
import '../../outings/presentation/providers/outings_provider.dart';
import '../domain/claim_math.dart';
import 'claim_form_screen.dart';
import 'providers/claims_provider.dart';
import 'settle_form_screen.dart';
import '../../../core/widgets/help_button.dart';

/// One claim: what is left of it and every time part of it was settled.
class ClaimDetailScreen extends ConsumerWidget {
  const ClaimDetailScreen(this.claimId, {super.key});
  final int claimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(claimStatesProvider);
    final state = states.value?.where((s) => s.claim.id == claimId).firstOrNull;
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: Text(state?.claim.person ?? ''),
          // An outing's claim is changed only through the outing.
          actions: state == null || state.claim.outingPersonId != null
              ? null
              : [
                  const HelpButton(HelpTopic.claims),
                  IconButton(
                    tooltip: 'ویرایش',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ClaimFormScreen(existing: state.claim),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    color: context.palette.expense,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, ref),
                  ),
                ],
        ),
        // A builder, so that what is below sees whether amounts are hidden.
        body: Builder(
          builder: (context) => state != null
              ? _body(context, ref, state)
              : states.hasError
              ? ErrorView(states.error!)
              : states.hasValue
              ? const Center(child: Text('این مورد دیگر نیست'))
              : const LoadingView(),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, ClaimState state) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final claim = state.claim;
    final mine = claim.direction == ClaimDirection.theyOwe;
    final outingId = ref
        .watch(outingPeopleProvider)
        .value
        ?.where((p) => p.id == claim.outingPersonId)
        .firstOrNull
        ?.outingId;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        AppCard(
          radius: 22,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(mine ? 'مانده‌ی طلب' : 'مانده‌ی بدهی', style: muted),
              AmountText(state.remaining, fontSize: 24),
              Text(
                'از ${maskable(context, formatToman(claim.amount))} · '
                '${formatJalaliDate(claim.date)}',
                style: muted,
              ),
              if (claim.note.isNotEmpty)
                Text(claim.note, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        if (state.remaining > 0) ...[
          const SizedBox(height: 12),
          GradientButton(
            label: mine ? 'گرفتم' : 'دادم',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => SettleFormScreen(state))),
          ),
        ],
        if (outingId != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => OutingScreen(outingId))),
            child: const Text('رفتن به دورهمی'),
          ),
        ],
        const SectionTitle('تسویه‌ها'),
        if (state.payments.isEmpty)
          Text('هنوز چیزی ثبت نشده است', style: muted)
        else
          AppListCard(
            children: [
              for (final (payment: p, :left) in state.history)
                ListTile(
                  title: Text(maskable(context, formatToman(p.amount))),
                  subtitle: Text(
                    '${formatJalaliDate(p.date)} · '
                    'مانده ${maskable(context, formatNumber(left))}',
                    style: muted,
                  ),
                  trailing: IconButton(
                    tooltip: 'حذف تسویه',
                    color: context.palette.expense,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deletePayment(context, ref, p.id),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final repository = ref.read(claimRepositoryProvider);
    final confirmed = await confirmDelete(
      context,
      title: 'حذف',
      message: 'این ردیف حذف می‌شود. اگر هزینه‌ای برایش ثبت شده، در تراکنش‌ها می‌ماند.',
    );
    if (!confirmed) return;
    await repository.deleteClaim(claimId);
    navigator.pop();
  }

  Future<void> _deletePayment(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final repository = ref.read(claimRepositoryProvider);
    final confirmed = await confirmDelete(
      context,
      title: 'حذف تسویه',
      message: 'آیا از حذف این تسویه مطمئن هستید؟',
    );
    if (confirmed) await repository.deletePayment(id);
  }
}
