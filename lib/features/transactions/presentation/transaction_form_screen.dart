import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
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
    final confirmed = await confirmDelete(
      context,
      title: 'حذف تراکنش',
      message: 'آیا از حذف این تراکنش مطمئن هستید؟',
    );
    if (!confirmed) return;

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

    return FormPage(
      title: _isEditing ? 'ویرایش تراکنش' : 'تراکنش جدید',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        SegmentedButton<TransactionType>(
          segments: const [
            ButtonSegment(value: TransactionType.expense, label: Text('هزینه')),
            ButtonSegment(value: TransactionType.income, label: Text('درآمد')),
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
            final amount = int.tryParse(normalizeDigits(value.trim()));
            if (amount == null) {
              return 'عدد معتبر وارد کنید';
            }
            if (amount <= 0) {
              return 'مبلغ باید بزرگتر از صفر باشد';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        labeledDropdownField<Account>(
          asyncItems: accountsAsync,
          idOf: (a) => a.id,
          labelOf: (a) => a.name,
          label: _type == TransactionType.transfer ? 'از حساب' : 'حساب',
          value: _accountId,
          onChanged: (value) => setState(() {
            _accountId = value;
            if (_toAccountId == value) _toAccountId = null;
          }),
          validator: (value) => value == null ? 'حساب را انتخاب کنید' : null,
          loadErrorText: 'خطا در بارگذاری حساب‌ها',
        ),
        if (_type == TransactionType.transfer) ...[
          const SizedBox(height: 16),
          labeledDropdownField<Account>(
            asyncItems: accountsAsync,
            idOf: (a) => a.id,
            labelOf: (a) => a.name,
            label: 'به حساب',
            value: _toAccountId,
            onChanged: (value) => setState(() => _toAccountId = value),
            validator: (value) {
              if (value == null) return 'حساب مقصد را انتخاب کنید';
              if (value == _accountId) return 'دو حساب باید متفاوت باشند';
              return null;
            },
            loadErrorText: 'خطا در بارگذاری حساب‌ها',
            exclude: (a) => a.id == _accountId,
          ),
        ] else ...[
          const SizedBox(height: 16),
          labeledDropdownField<Category>(
            asyncItems: categoriesAsync,
            idOf: (c) => c.id,
            labelOf: (c) => c.name,
            label: 'دسته',
            value: _categoryId,
            onChanged: (value) => setState(() => _categoryId = value),
            validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
            loadErrorText: 'خطا در بارگذاری دسته‌ها',
          ),
        ],
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
        ),
      ],
    );
  }
}
