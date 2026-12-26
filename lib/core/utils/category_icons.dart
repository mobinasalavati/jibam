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
  'cosmetics': Icons.brush,
  'laser': Icons.flare,
  'salon': Icons.content_cut,
  'sport': Icons.fitness_center,
  'education': Icons.school,
  'internet': Icons.wifi,
  'installments': Icons.credit_card,
  'gold': Icons.diamond,
  'charity': Icons.volunteer_activism,
  'other': Icons.category,
};

IconData iconForCategory(String key) => categoryIconMap[key] ?? Icons.category;
