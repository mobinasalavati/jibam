import 'package:flutter/material.dart';

import '../database/database.dart';

Color transactionAmountColor(TransactionType type) {
  switch (type) {
    case TransactionType.income:
      return Colors.green;
    case TransactionType.expense:
      return Colors.red;
    case TransactionType.transfer:
      return Colors.blueGrey;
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
