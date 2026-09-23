import 'package:intl/intl.dart';

final _formatter = NumberFormat('#,###', 'en_US');

String formatToman(int amount) => '${_formatter.format(amount)} تومان';
