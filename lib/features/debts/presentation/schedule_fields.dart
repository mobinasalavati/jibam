import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../data/debt_check.dart';

/// The schedule typed into [ScheduleFields], once the form is valid.
Schedule? scheduleOf(TextEditingController amount, DateTime? date) {
  final monthly = parseAmount(amount.text);
  return monthly == null || date == null
      ? null
      : (monthly: monthly, firstDue: date);
}

/// The two optional fields of a monthly installment; one is not enough.
class ScheduleFields extends StatelessWidget {
  const ScheduleFields({
    super.key,
    required this.amount,
    required this.date,
    required this.onDate,
    this.dateLabel = 'تاریخ قسط بعدی (اختیاری)',
  });
  final String dateLabel;
  final TextEditingController amount;
  final DateTime? date;
  final ValueChanged<DateTime?> onDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountField(
          controller: amount,
          label: 'مبلغ هر قسط (اختیاری)',
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return date == null ? null : 'مبلغ هر قسط را هم بنویسید';
            }
            final monthly = parseAmount(value!);
            return monthly == null || monthly <= 0
                ? 'مبلغ باید بزرگتر از صفر باشد'
                : null;
          },
        ),
        const SizedBox(height: 16),
        FormField<DateTime>(
          validator: (_) => date == null && amount.text.trim().isNotEmpty
              ? 'تاریخ را هم انتخاب کنید'
              : null,
          builder: (field) => InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final picked = await pickJalaliDate(
                context,
                date ?? DateTime.now(),
              );
              if (picked != null) onDate(picked);
            },
            child: InputDecorator(
              isEmpty: date == null,
              decoration: InputDecoration(
                labelText: dateLabel,
                errorText: field.errorText,
                suffixIcon: date == null
                    ? Icon(
                        Icons.calendar_today_outlined,
                        color: context.palette.primary,
                      )
                    : IconButton(
                        tooltip: 'پاک کردن تاریخ',
                        icon: const Icon(Icons.close),
                        onPressed: () => onDate(null),
                      ),
              ),
              child: date == null ? null : Text(formatDate(date!)),
            ),
          ),
        ),
      ],
    );
  }
}
