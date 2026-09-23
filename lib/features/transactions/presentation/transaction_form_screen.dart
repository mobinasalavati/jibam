import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/transactions_provider.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.entry});
  final TransactionEntry? entry;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  int? _accountId;
  int? _categoryId;
  int? _toAccountId;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _amountController = TextEditingController(
      text: entry?.amount.toString() ?? '',
    );
    _noteController = TextEditingController(text: entry?.note ?? '');
    _type = entry?.type ?? TransactionType.expense;
    _date = entry?.date ?? DateTime.now();
    _accountId = entry?.accountId;
    _categoryId = entry?.categoryId;
    _toAccountId = entry?.toAccountId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) return;
    if (_type == TransactionType.transfer && _toAccountId == null) return;

    final repository = ref.read(transactionRepositoryProvider);
    final amount = int.parse(normalizeDigits(_amountController.text.trim()));

    if (_isEditing) {
      await repository.update(
        widget.entry!.copyWith(
          amount: amount,
          date: _date,
          accountId: _accountId!,
          categoryId: Value(
            _type == TransactionType.transfer ? null : _categoryId,
          ),
          note: _noteController.text.trim(),
          type: _type,
          toAccountId: Value(
            _type == TransactionType.transfer ? _toAccountId : null,
          ),
        ),
      );
    } else {
      await repository.add(
        amount: amount,
        date: _date,
        accountId: _accountId!,
        categoryId: _type == TransactionType.transfer ? null : _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تراکنش'),
        content: const Text('آیا از حذف این تراکنش مطمئن هستید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(transactionRepositoryProvider).delete(widget.entry!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);
    final categoriesAsync = ref.watch(
      _type == TransactionType.income
          ? incomeCategoriesProvider
          : expenseCategoriesProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش تراکنش' : 'تراکنش جدید'),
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
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('هزینه'),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('درآمد'),
                ),
                ButtonSegment(
                  value: TransactionType.transfer,
                  label: Text('انتقال'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() {
                _type = selection.first;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'مبلغ (تومان)'),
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
            const SizedBox(height: 16),
            accountsAsync.when(
              data: (accounts) => DropdownButtonFormField<int>(
                initialValue: _accountId,
                decoration: InputDecoration(
                  labelText: _type == TransactionType.transfer
                      ? 'از حساب'
                      : 'حساب',
                ),
                items: accounts
                    .map(
                      (a) => DropdownMenuItem(value: a.id, child: Text(a.name)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _accountId = value),
                validator: (value) =>
                    value == null ? 'حساب را انتخاب کنید' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('خطا در بارگذاری حساب‌ها'),
            ),
            if (_type == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              accountsAsync.when(
                data: (accounts) => DropdownButtonFormField<int>(
                  initialValue: _toAccountId,
                  decoration: const InputDecoration(labelText: 'به حساب'),
                  items: accounts
                      .where((a) => a.id != _accountId)
                      .map(
                        (a) =>
                            DropdownMenuItem(value: a.id, child: Text(a.name)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _toAccountId = value),
                  validator: (value) =>
                      value == null ? 'حساب مقصد را انتخاب کنید' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('خطا در بارگذاری حساب‌ها'),
              ),
            ] else ...[
              const SizedBox(height: 16),
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<int>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'دسته'),
                  items: categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _categoryId = value),
                  validator: (value) =>
                      value == null ? 'دسته را انتخاب کنید' : null,
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('خطا در بارگذاری دسته‌ها'),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ'),
              subtitle: Text('${_date.year}/${_date.month}/${_date.day}'),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('ذخیره')),
          ],
        ),
      ),
    );
  }
}
