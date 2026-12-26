import 'package:flutter/material.dart';

import 'account_form_screen.dart';

/// Shown under an account dropdown that has too few accounts to choose from:
/// a new install has none, and an empty dropdown cannot be opened.
class AddAccountPrompt extends StatelessWidget {
  const AddAccountPrompt({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AccountFormScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('افزودن حساب'),
          ),
        ],
      ),
    );
  }
}
