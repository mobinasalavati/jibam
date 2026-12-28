import 'package:flutter/material.dart';

import '../../../core/widgets/latin_digits.dart';

const occasions = [
  'تولد',
  'عید',
  'عروسی',
  'نامزدی',
  'سالگرد',
  'خانه‌ی نو',
  'تولد بچه',
  'قبولی',
];

/// What a gift was for, typed or picked from the usual ones.
class OccasionField extends StatelessWidget {
  const OccasionField({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: controller,
          decoration: const InputDecoration(labelText: 'دلیل (اختیاری)'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final occasion in occasions)
              ActionChip(
                label: Text(occasion),
                onPressed: () => controller.text = occasion,
              ),
          ],
        ),
      ],
    );
  }
}
