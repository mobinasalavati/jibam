import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/form_widgets.dart';
import 'providers/accounts_provider.dart';

class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.account});
  final Account? account;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _openingBalanceController;
  AccountType _type = AccountType.cash;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _openingBalanceController = TextEditingController(
      text: widget.account?.openingBalance.toString() ?? '0',
    );
    _type = widget.account?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(accountRepositoryProvider);
    final name = _nameController.text.trim();
    final openingBalance = int.parse(
      normalizeDigits(_openingBalanceController.text.trim()),
    );
    if (_isEditing) {
      await repository.update(
        id: widget.account!.id,
        name: name,
        type: _type,
        openingBalance: openingBalance,
      );
    } else {
      await repository.add(
        name: name,
        type: _type,
        openingBalance: openingBalance,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف حساب',
      message: 'آیا از حذف این حساب مطمئن هستید؟',
    );
    if (!confirmed) return;

    try {
      await ref.read(accountRepositoryProvider).delete(widget.account!.id);
      if (mounted) Navigator.of(context).pop();
    } on StateError {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'حسابی که تراکنش یا تراکنش تکرارشونده دارد قابل حذف نیست.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: _isEditing ? 'ویرایش حساب' : 'حساب جدید',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        const Text(
          'حساب یعنی جایی که پولتان را نگه می‌دارید، مثل کارت بانکی یا '
          'پول نقد. برنامه به بانک وصل نیست و موجودی را از روی چیزهایی که '
          'ثبت می‌کنید حساب می‌کند.',
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'نام حساب'),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'نام را وارد کنید'
              : null,
        ),
        const SizedBox(height: 16),
        SegmentedButton<AccountType>(
          segments: const [
            ButtonSegment(value: AccountType.cash, label: Text('نقدی')),
            ButtonSegment(value: AccountType.bank, label: Text('بانکی')),
          ],
          selected: {_type},
          onSelectionChanged: (selection) =>
              setState(() => _type = selection.first),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _openingBalanceController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'موجودی اولیه (تومان)',
            helperText:
                'پولی که پیش از اولین تراکنش داشتید. بعداً هم قابل اصلاح است.',
            helperMaxLines: 3,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'مبلغ را وارد کنید';
            }
            if (int.tryParse(normalizeDigits(value.trim())) == null) {
              return 'عدد معتبر وارد کنید';
            }
            return null;
          },
        ),
      ],
    );
  }
}
