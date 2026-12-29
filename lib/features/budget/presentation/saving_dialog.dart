import 'package:flutter/material.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../data/saving_repository.dart';

/// Lets the user write the monthly saving, or go back to the worked out one.
/// Only a written [current] is put in the field.
Future<void> showSavingDialog(
  BuildContext context,
  SavingRepository repository, {
  int? current,
}) => showDialog<void>(
  context: context,
  builder: (_) => _SavingDialog(repository, current),
);

class _SavingDialog extends StatefulWidget {
  const _SavingDialog(this.repository, this.current);
  final SavingRepository repository;
  final int? current;

  @override
  State<_SavingDialog> createState() => _SavingDialogState();
}

class _SavingDialogState extends State<_SavingDialog> {
  late final _amount = TextEditingController(
    text: widget.current == null ? '' : formatNumber(widget.current!),
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _write(int? amount) async {
    final navigator = Navigator.of(context);
    await widget.repository.setManual(amount);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('ماهی چقدر پس‌انداز می‌کنی؟'),
    content: Form(
      key: _formKey,
      child: AmountField(
        controller: _amount,
        label: 'ماهی',
        validator: (_) => (parseAmount(_amount.text) ?? 0) > 0
            ? null
            : 'مبلغ باید بزرگتر از صفر باشد',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => _write(null),
        child: const Text('محاسبه‌ی خودکار'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('انصراف'),
      ),
      TextButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _write(parseAmount(_amount.text));
          }
        },
        child: const Text('ذخیره'),
      ),
    ],
  );
}
