import 'package:flutter/material.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../data/debt_check.dart';
import '../domain/debt_math.dart';

const paidOnlyHint =
    'قسط‌هایی که قبلاً داده‌ای را فقط در «تا الان چقدر داده‌ام» بنویس.';

/// The check of «تا الان»; it may be left empty.
String? validatePaid(String? value) =>
    (parseAmount(value ?? '') ?? 0) < 0 ? 'نمی‌تواند منفی باشد' : null;

/// What an edit form says under «تا الان», so that a recorded payment is not
/// typed there a second time.
String? paidHelper(DebtState? existing) {
  if (existing == null || existing.payments.isEmpty) return null;
  final sum = existing.payments.fold(0, (total, p) => total + p.amount);
  return '${formatToman(sum)} پرداختِ ثبت‌شده جدا حساب شده؛ اینجا ننویس';
}

/// Says why a change to a debt was refused.
void showDebtError(BuildContext context, DebtError error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (error.reason) {
        DebtRefusal.overpaid => 'از مبلغی که داده‌ای کمتر است.',
        DebtRefusal.hasPayments => 'اول پرداخت‌هایش را حذف کن.',
        DebtRefusal.wrongKind => 'این کار از اینجا ممکن نیست.',
        DebtRefusal.negative => 'مبلغ نمی‌تواند منفی باشد.',
      }),
    ),
  );
}
