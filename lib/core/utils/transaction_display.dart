import 'package:flutter/material.dart';

import '../database/database.dart';
import '../theme/app_palette.dart';

Color transactionAmountColor(TransactionType type, AppPalette palette) {
  switch (type) {
    case TransactionType.income:
      return palette.income;
    case TransactionType.expense:
      return palette.expense;
    case TransactionType.transfer:
      return palette.textMuted;
  }
}

String transactionAmountSign(TransactionType type) {
  switch (type) {
    case TransactionType.income:
      return '+';
    case TransactionType.expense:
      return '-';
    case TransactionType.transfer:
      return '';
  }
}
