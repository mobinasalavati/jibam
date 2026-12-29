import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../investments/presentation/quantity_field.dart';
import 'providers/debts_provider.dart';

/// The name and limit of a credit service. Closes with true when the service
/// was deleted, so that its page can close as well.
class CreditServiceFormScreen extends ConsumerStatefulWidget {
  const CreditServiceFormScreen({super.key, this.existing});
  final CreditService? existing;

  @override
  ConsumerState<CreditServiceFormScreen> createState() => _State();
}

class _State extends ConsumerState<CreditServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _limit = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing case final old?) {
      _name.text = old.name;
      _limit.text = formatNumber(old.creditLimit);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap would save twice and close the page under the form as well.
    if (_saving || !_formKey.currentState!.validate()) return;
    _saving = true;
    await ref
        .read(creditRepositoryProvider)
        .save(
          old: widget.existing,
          name: _name.text.trim(),
          limit: parseAmount(_limit.text)!,
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف سرویس',
      message: 'خریدها و تراکنش‌هایش می‌مانند و به «خرید قسطی» می‌روند.',
    );
    if (!confirmed || _saving || !mounted) return;
    _saving = true;
    await ref.read(creditRepositoryProvider).delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      help: HelpTopic.creditService,
      title: widget.existing == null ? 'سرویس جدید' : 'ویرایش سرویس',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.existing == null ? null : _delete,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: _name,
          decoration: const InputDecoration(labelText: 'اسم'),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'اسم را بنویس' : null,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final name in const ['اسنپ‌پی', 'ترب‌پی', 'دیجی‌پی'])
              ActionChip(
                label: Text(name),
                onPressed: () => _name.text = name,
              ),
          ],
        ),
        const SizedBox(height: 16),
        AmountField(
          controller: _limit,
          label: 'اعتبار کل',
          validator: validateAmount,
        ),
      ],
    );
  }
}
