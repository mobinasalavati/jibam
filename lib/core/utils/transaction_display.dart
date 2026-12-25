import 'package:flutter/material.dart';

import '../database/database.dart';
import '../theme/app_colors.dart';

Color transactionAmountColor(TransactionType type) {
  switch (type) {
    case TransactionType.income:
      return AppColors.income;
    case TransactionType.expense:
      return AppColors.expense;
    case TransactionType.transfer:
      return AppColors.textMuted;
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
