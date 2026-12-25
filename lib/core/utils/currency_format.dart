import 'package:intl/intl.dart';

final _formatter = NumberFormat('#,###', 'en_US');

String formatNumber(int amount) => _formatter.format(amount);

String formatToman(int amount) => '${formatNumber(amount)} تومان';
