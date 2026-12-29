import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../investments/presentation/labels.dart';
import '../domain/debt_math.dart';
import 'debt_detail_screen.dart';

/// How near the next installment is, in a few words.
String daysLeftText(int left) => switch (left) {
  < 0 => '${-left} روز گذشته',
  0 => 'امروز',
  1 => 'فردا',
  _ => '$left روز مانده',
};

/// One debt in a list: what is next on it and what is left.
class DebtCard extends ConsumerWidget {
  const DebtCard(this.state, {super.key});
  final DebtState state;

  /// What is left, led by how many installments that is.
  String _remaining(BuildContext context) {
    final money = maskable(context, formatToman(state.remaining));
    final counts = state.installmentCounts;
    return counts == null ? 'مانده: $money' : '${counts.$1} قسط مانده · $money';
  }

  /// The next installment, by its number among all of them.
  String _next(BuildContext context, DateTime due) {
    final counts = state.installmentCounts;
    final line =
        '${maskable(context, formatToman(state.nextDueAmount))} · '
        '${formatJalaliDate(due)}';
    return counts == null
        ? line
        : 'قسط ${counts.$2 - counts.$1 + 1} از ${counts.$2}: $line';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    final due = state.nextDue;
    final left = due == null ? null : daysUntil(due, ref.watch(nowProvider));
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => open(DebtDetailScreen(state.debt.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      state.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (left != null && state.remaining > 0)
                    Text(
                      daysLeftText(left),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: left < 0 ? context.palette.expense : context.palette.primary,
                      ),
                    ),
                ],
              ),
              if (state.remaining <= 0)
                Text(
                  'تسویه شد · ${maskable(context, formatToman(state.total))}',
                  style: muted,
                )
              else ...[
                if (due != null)
                  Text(
                    _next(context, due),
                    style: const TextStyle(fontSize: 13),
                  ),
                Text(_remaining(context), style: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
