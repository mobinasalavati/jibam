import 'package:flutter/material.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../investments/presentation/labels.dart';
import '../domain/debt_math.dart';
import 'credit_service_screen.dart';
import 'debt_card.dart';
import 'debt_detail_screen.dart';

/// A credit service in the debts list: what to pay this month, large, and
/// under it what is left and the purchases made through it.
class ServiceCard extends StatelessWidget {
  const ServiceCard(this.service, this.states, this.now, {super.key});
  final CreditService service;

  /// Every debt; the service's own purchases are picked out here.
  final List<DebtState> states;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    final own = [
      for (final s in states)
        if (s.debt.serviceId == service.id && s.remaining > 0) s,
    ];
    final left = own.fold(0, (sum, s) => sum + s.remaining);
    final available = creditSummary(service, states).available;
    final rows = [for (final s in own) ...s.upcoming]
      ..sort((a, b) => a.date.compareTo(b.date));
    final next = rows.isEmpty ? null : rows.first.date;
    final days = next == null ? null : daysUntil(next, now);
    final end = JalaliMonth.of(now).endExclusive;
    final thisMonth = next != null && next.isBefore(end);
    // With nothing due this month, what falls on the next due day.
    final amount = rows
        .where((r) => thisMonth ? r.date.isBefore(end) : r.date == next)
        .fold(0, (sum, r) => sum + r.amount);

    return AppCard(
      key: const Key('service-card'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => open(CreditServiceScreen(service.id)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (days != null)
                        Text(
                          daysLeftText(days),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: days < 0
                                ? context.palette.expense
                                : context.palette.primary,
                          ),
                        ),
                    ],
                  ),
                  if (next == null)
                    Text(
                      left > 0
                          ? 'مانده: ${maskable(context, formatToman(left))}'
                          : 'قسطی باقی نمانده',
                      style: muted,
                    )
                  else ...[
                    Text(
                      thisMonth
                          ? 'قسط این ماه'
                          : 'قسط بعدی · ${formatJalaliDate(next)}',
                      style: muted,
                    ),
                    AmountText(amount, fontSize: 24),
                    Text(
                      'مانده: ${maskable(context, formatToman(left))}',
                      style: muted,
                    ),
                  ],
                  Text(
                    'اعتبار مانده: ${maskable(context, formatNumber(available))}',
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
          for (final state in own) ...[
            const Divider(height: 1),
            InkWell(
              onTap: () => open(DebtDetailScreen(state.debt.id)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.name,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(_remaining(context, state), style: muted),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _remaining(BuildContext context, DebtState state) {
    final money = maskable(context, formatNumber(state.remaining));
    final counts = state.installmentCounts;
    return counts == null ? 'مانده: $money' : '${counts.$1} قسط مانده · $money';
  }
}
