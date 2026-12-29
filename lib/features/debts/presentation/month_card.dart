import 'package:flutter/material.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../investments/presentation/labels.dart';
import '../domain/debt_math.dart';
import '../domain/installment_plan.dart';

/// The installments of the month that is tapped, this one at first, with their
/// sum large; and all that is left, small.
class MonthCard extends StatefulWidget {
  const MonthCard(
    this.states,
    this.now, {
    this.serviceNames = const {},
    super.key,
  });
  final List<DebtState> states;
  final DateTime now;

  /// A purchase through one of these is named with its service.
  final Map<int, String> serviceNames;

  @override
  State<MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends State<MonthCard> {
  /// Null stands for this month, so that it follows the calendar.
  JalaliMonth? _picked;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.textMuted);
    final states = widget.states;
    final left = states.fold(
      0,
      (sum, s) => s.remaining > 0 ? sum + s.remaining : sum,
    );
    final months = installmentMonths(
      states,
      widget.now,
      label: (s) {
        final service = widget.serviceNames[s.debt.serviceId];
        return service == null ? s.name : '${s.name} ($service)';
      },
    );
    // Without a schedule there is no month to speak of.
    if (months.isEmpty) {
      return AppCard(
        radius: 22,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('مانده‌ی کل', style: muted),
            AmountText(left, fontSize: 24),
          ],
        ),
      );
    }
    var index = months.indexWhere((e) => e.$1 == _picked);
    if (index < 0) index = 0;
    final (month, list) = months[index];
    final sum = list.fold(0, (sum, e) => sum + e.$2.amount);
    final late = index == 0 ? states.fold(0, (sum, s) => sum + s.overdue) : 0;
    return AppCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var k = 0; k < months.length; k++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      // A year on, the same month name comes round again.
                      label: Text(
                        k < 12
                            ? months[k].$1.name
                            : '${months[k].$1.name} ${months[k].$1.year}',
                      ),
                      selected: k == index,
                      showCheckmark: false,
                      onSelected: (_) => setState(
                        () => _picked = k == 0 ? null : months[k].$1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            index == 0
                ? 'تا آخر این ماه (${month.name})'
                : 'قسط‌های ${month.name}',
            style: muted,
          ),
          AmountText(sum, fontSize: 24),
          if (late > 0)
            Text(
              '${maskable(context, formatNumber(late))} عقب‌افتاده',
              style: TextStyle(fontSize: 12, color: context.palette.expense),
            ),
          const Divider(height: 20),
          Column(
            key: const Key('month-installments'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty)
                Text('قسطی در این ماه نیست', style: muted),
              for (final (name, installment) in list)
                _row(context, name, installment),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'مانده‌ی کل: ${maskable(context, formatToman(left))}',
            style: muted,
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String name, Installment installment) {
    final late = daysUntil(installment.date, widget.now) < 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13)),
                Text(
                  formatJalaliDate(installment.date),
                  style: TextStyle(
                    fontSize: 11,
                    color: late ? context.palette.expense : context.palette.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            maskable(context, formatNumber(installment.amount)),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
