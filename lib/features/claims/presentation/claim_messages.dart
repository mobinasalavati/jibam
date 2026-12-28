import 'package:flutter/material.dart';

import '../data/claim_repository.dart';

/// Says why a claim was refused. [overpaid] differs from form to form.
void showClaimError(
  BuildContext context,
  ClaimError error, {
  required String overpaid,
}) => ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(switch (error.reason) {
      ClaimRefusal.overpaid => overpaid,
      ClaimRefusal.badAmount => 'مبلغ باید بزرگتر از صفر باشد',
      ClaimRefusal.noName => 'اسم را بنویسید',
      ClaimRefusal.overShared => 'سهم دیگران از مبلغ کل بیشتر است.',
      ClaimRefusal.outing =>
        'این مورد از دورهمی ساخته شده؛ از همان‌جا تغییرش بده.',
    }),
  ),
);
