import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/date_format.dart';
import 'app_card.dart';
import 'app_scaffold.dart';
import 'gradient_button.dart';
import 'icon_box.dart';
import 'help_button.dart';

/// The shared frame of the edit forms: title, optional delete action, the
/// fields in one card and the save button under it.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
    this.onDelete,
    this.help,
  });

  /// Explained behind a «؟» in the app bar.
  final HelpTopic? help;

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final VoidCallback onSave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (help != null) HelpButton(help!),
          if (onDelete != null)
            IconButton(
              tooltip: 'حذف',
              color: context.palette.expense,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: formKey,
        // Not lazy, so every field stays mounted and validated when a small
        // screen or the keyboard scrolls it out of view.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                radius: 22,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
              const SizedBox(height: 16),
              GradientButton(label: 'ذخیره', onPressed: onSave),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tappable field showing the chosen date in both calendars.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(
            Icons.calendar_today_outlined,
            color: context.palette.primary,
          ),
        ),
        child: Text(formatDate(date)),
      ),
    );
  }
}

/// Asks before deleting; true only when the user confirms.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const IconBox.expense(Icons.delete_outline, size: 48),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('انصراف'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: context.palette.expense),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('حذف'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
