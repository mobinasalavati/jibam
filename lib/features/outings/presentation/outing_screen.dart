import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../claims/domain/claim_math.dart';
import '../../claims/presentation/providers/claims_provider.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../domain/outing_math.dart';
import 'cost_form_screen.dart';
import 'outing_form_screen.dart';
import 'outing_messages.dart';
import 'outing_view.dart';
import 'providers/outings_provider.dart';
import '../../../core/widgets/help_button.dart';

TextStyle _muted(BuildContext context) =>

    TextStyle(fontSize: 12, color: context.palette.textMuted);

/// One outing: its costs, everyone's share and who pays whom.
class OutingScreen extends ConsumerWidget {
  const OutingScreen(this.outingId, {super.key});
  final int outingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final views = ref.watch(outingViewsProvider);
    final states = ref.watch(claimStatesProvider);
    final view = views.value?.where((v) => v.outing.id == outingId).firstOrNull;
    final claims = view == null || !states.hasValue
        ? null
        : view.claimsOf(states.value!);
    final ready = view != null && claims != null;
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(
          title: Text(view?.outing.title ?? ''),
          actions: !ready
              ? null
              : [
                  const HelpButton(HelpTopic.outing),
                  IconButton(
                    tooltip: 'کپی نتیجه',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: outingText(view, claims)),
                      );
                      if (context.mounted) say(context, 'کپی شد.');
                    },
                  ),
                  IconButton(
                    tooltip: 'ویرایش',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => open(OutingFormScreen(existing: view)),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    color: context.palette.expense,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, ref, claims),
                  ),
                ],
        ),
        bottomAction: !ready
            ? null
            : GradientButton(
                label: 'افزودن خرج',
                onPressed: () => open(CostFormScreen(view)),
              ),
        // A builder, so that what is below sees whether amounts are hidden.
        body: Builder(
          builder: (context) {
            if (ready) return _body(context, view, claims);
            final error = views.error ?? states.error;
            if (error != null) return ErrorView(error);
            return views.hasValue && view == null
                ? const Center(child: Text('این دورهمی دیگر نیست'))
                : const LoadingView();
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, OutingView view, List<ClaimState> claims) {
    String money(int amount) => maskable(context, formatToman(amount));
    final totals = shareTotals(view.ids, view.splits);
    final lines = outingLines(view, claims, amount: money);
    // Not lazy: who pays whom is read off this page, however long it is.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            radius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('جمع کل', style: _muted(context)),
                AmountText(view.total, fontSize: 22),
                Text(formatJalaliDate(view.outing.date), style: _muted(context)),
              ],
            ),
          ),
          if (lines.isNotEmpty) ...[
            const SectionTitle('کی به کی بده'),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        line,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SectionTitle('خرج‌ها'),
          if (view.costs.isEmpty)
            Text('هنوز خرجی ثبت نشده است', style: _muted(context))
          else
            AppListCard(
              children: [
                for (final (i, cost) in view.costs.indexed)
                  ListTile(
                    title: Text(cost.note.isEmpty ? 'خرج' : cost.note),
                    subtitle: Text(
                      '${view.nameOf(cost.payerId)} داد · '
                      '${view.sharesOf(cost).length} نفر',
                      style: _muted(context),
                    ),
                    trailing: Text(money(cost.amount)),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CostFormScreen(view, index: i),
                      ),
                    ),
                  ),
              ],
            ),
          if (view.costs.isNotEmpty) ...[
            const SectionTitle('دنگ هر نفر'),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final person in view.people)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(child: Text(person.name)),
                          Text(money(totals[person.id]!)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    List<ClaimState> claims,
  ) async {
    final navigator = Navigator.of(context);
    final repository = ref.read(outingRepositoryProvider);
    final count = claims.fold(0, (sum, s) => sum + s.payments.length);
    final paid = claims.fold(0, (sum, s) => sum + s.paid);
    final amount = ref.read(hideAmountsProvider)
        ? HiddenAmounts.mask
        : formatToman(paid);
    final confirmed = await confirmDelete(
      context,
      title: 'حذف دورهمی',
      message: [
        'خرج من و طلب‌های این دورهمی پاک می‌شوند.',
        if (count > 0) '$count تسویه، جمعاً $amount، هم پاک می‌شود.',
      ].join('\n'),
    );
    if (!confirmed) return;
    // Left first, so the page is not seen without its outing.
    navigator.pop();
    await repository.delete(outingId);
  }
}
