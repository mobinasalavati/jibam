import 'package:flutter/widgets.dart';

import '../../../core/widgets/hidden_amounts.dart';

export '../domain/investment_labels.dart';

/// [text], unless amounts are hidden.
String maskable(BuildContext context, String text) =>
    HiddenAmounts.of(context) ? HiddenAmounts.mask : text;
