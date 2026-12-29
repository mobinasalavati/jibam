import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_format.dart';

/// A gift's day, small under the rest of its row.
class GiftDate extends StatelessWidget {
  const GiftDate(this.date, {super.key});
  final DateTime date;

  @override
  Widget build(BuildContext context) => Text(
    formatJalaliDate(date),
    style: TextStyle(fontSize: 11, color: context.palette.textMuted),
  );
}
