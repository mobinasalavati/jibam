import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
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
    if (_isEditing) {
      await repository.updateNameAndType(
        id: widget.account!.id,
        name: _nameController.text.trim(),
        type: _type,
      );
    } else {
      await repository.add(
        name: _nameController.text.trim(),
        type: _type,
        openingBalance: int.parse(_openingBalanceController.text.trim()),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(accountRepositoryProvider).delete(widget.account!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش حساب' : 'حساب جدید'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              enabled: !_isEditing,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'موجودی اولیه (تومان)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'مبلغ را وارد کنید';
                }
                if (int.tryParse(value.trim()) == null) {
                  return 'عدد معتبر وارد کنید';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
