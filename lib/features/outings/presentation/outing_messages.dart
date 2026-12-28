import 'package:flutter/material.dart';

import '../data/outing_repository.dart';

void say(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

/// Says why an outing was refused.
void showOutingError(BuildContext context, OutingError error) => say(
  context,
  switch (error.reason) {
    OutingRefusal.noName => 'اسم همه را بنویسید.',
    OutingRefusal.duplicateName => 'دو نفر هم‌نام‌اند.',
    OutingRefusal.peopleCount => 'تعداد باید بین 2 و 30 باشد.',
    OutingRefusal.badAmount => 'مبلغ باید بزرگتر از صفر باشد',
    OutingRefusal.badShares => 'سهم‌ها با مبلغ جور نیست.',
    OutingRefusal.personInUse => 'کسی که در خرج یا تسویه هست برداشته نمی‌شود.',
  },
);
