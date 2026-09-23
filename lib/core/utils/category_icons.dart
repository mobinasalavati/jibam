import 'package:flutter/material.dart';

const categoryIconMap = <String, IconData>{
  'food': Icons.restaurant,
  'transport': Icons.directions_car,
  'bills': Icons.receipt_long,
  'housing': Icons.home,
  'entertainment': Icons.movie,
  'health': Icons.local_hospital,
  'shopping': Icons.shopping_bag,
  'salary': Icons.attach_money,
  'gift': Icons.card_giftcard,
  'other': Icons.category,
};

IconData iconForCategory(String key) => categoryIconMap[key] ?? Icons.category;
