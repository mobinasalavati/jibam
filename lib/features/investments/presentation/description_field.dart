import 'package:flutter/material.dart';

import '../../../core/widgets/latin_digits.dart';

/// A few lines of anything to remember about a purchase or a sale.
class DescriptionField extends StatelessWidget {
  const DescriptionField(this.controller, {super.key});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextFormField(
    inputFormatters: latinDigits,
    controller: controller,
    minLines: 2,
    maxLines: 6,
    decoration: const InputDecoration(
      labelText: 'توضیحات (اختیاری)',
      hintText: 'مثلاً قیمت طلا در آن روز',
    ),
  );
}
