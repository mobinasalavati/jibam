import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/recurring_provider.dart';

class RecurringFormScreen extends ConsumerStatefulWidget {
  const RecurringFormScreen({super.key, this.recurring});
  final RecurringTransaction? recurring;

  @override
  ConsumerState<RecurringFormScreen> createState() =>
      _RecurringFormScreenState();
}

class _RecurringFormScreenState extends ConsumerState<RecurringFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late RecurrenceFrequency _frequency;
  late DateTime _startDate;
  int? _accountId;
  int? _categoryId;

  bool get _isEditing => widget.recurring != null;

  @override
  void initState() {
    super.initState();
    final recurring = widget.recurring;
    _amountController = TextEditingController(
      text: recurring?.amount.toString() ?? '',
    );
    _noteController = TextEditingController(text: recurring?.note ?? '');
    _type = recurring?.type ?? TransactionType.expense;
    _frequency = recurring?.frequency ?? RecurrenceFrequency.monthly;
    _startDate = recurring?.startDate ?? DateTime.now();
    _accountId = recurring?.accountId;
    _categoryId = recurring?.categoryId;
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
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _accountId == null) return;
    final repository = ref.read(recurringRepositoryProvider);
    final amount = int.parse(normalizeDigits(_amountController.text.trim()));

    if (_isEditing) {
      await repository.update(
        widget.recurring!.copyWith(
          amount: amount,
          accountId: _accountId!,
          categoryId: Value(_categoryId),
          note: _noteController.text.trim(),
          type: _type,
          frequency: _frequency,
          startDate: _startDate,
        ),
      );
    } else {
      await repository.add(
        amount: amount,
        accountId: _accountId!,
        categoryId: _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        frequency: _frequency,
        startDate: _startDate,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تراکنش تکراری'),
        content: const Text('آیا از حذف این تراکنش تکراری مطمئن هستید؟'),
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

    await ref.read(recurringRepositoryProvider).delete(widget.recurring!.id);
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
        title: Text(_isEditing ? 'ویرایش تراکنش تکراری' : 'تراکنش تکراری جدید'),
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
            accountsAsync.when(
              data: (accounts) => DropdownButtonFormField<int>(
                initialValue: _accountId,
                decoration: const InputDecoration(labelText: 'حساب'),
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
            const SizedBox(height: 16),
            categoriesAsync.when(
              data: (categories) => DropdownButtonFormField<int>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'دسته'),
                items: categories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (value) =>
                    value == null ? 'دسته را انتخاب کنید' : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('خطا در بارگذاری دسته‌ها'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<RecurrenceFrequency>(
              initialValue: _frequency,
              decoration: const InputDecoration(labelText: 'دوره تکرار'),
              items: const [
                DropdownMenuItem(
                  value: RecurrenceFrequency.daily,
                  child: Text('روزانه'),
                ),
                DropdownMenuItem(
                  value: RecurrenceFrequency.weekly,
                  child: Text('هفتگی'),
                ),
                DropdownMenuItem(
                  value: RecurrenceFrequency.monthly,
                  child: Text('ماهانه'),
                ),
                DropdownMenuItem(
                  value: RecurrenceFrequency.yearly,
                  child: Text('سالانه'),
                ),
              ],
              onChanged: (value) => setState(() => _frequency = value!),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاریخ شروع'),
              subtitle: Text(formatDate(_startDate)),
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
