import 'package:flutter/material.dart';

import '../data/debt_check.dart';

const paidOnlyHint =
    'قسط‌هایی که قبلاً داده‌ای را فقط در «تا الان چقدر داده‌ام» بنویس.';

/// Says why a change to a debt was refused.
void showDebtError(BuildContext context, DebtError error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (error.reason) {
        DebtRefusal.overpaid => 'از مبلغی که داده‌ای کمتر است.',
        DebtRefusal.hasPayments => 'اول پرداخت‌هایش را حذف کن.',
        DebtRefusal.wrongKind => 'این کار از اینجا ممکن نیست.',
      }),
    ),
  );
}
