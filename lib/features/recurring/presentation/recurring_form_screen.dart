import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/utils/recurrence_frequency_labels.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../accounts/presentation/add_account_prompt.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../import/data/import_repository.dart';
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
    final picked = await pickJalaliDate(context, _startDate);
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
    final confirmed = await confirmDelete(
      context,
      title: 'حذف تراکنش تکراری',
      message: 'آیا از حذف این تراکنش تکراری مطمئن هستید؟',
    );
    if (!confirmed) return;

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

    // Imported history is not an account to spend from.
    bool isHistory(Account a) =>
        a.name == historyAccountName && a.id != widget.recurring?.accountId;

    return FormPage(
      title: _isEditing ? 'ویرایش تراکنش تکراری' : 'تراکنش تکراری جدید',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        SegmentedButton<TransactionType>(
          segments: const [
            ButtonSegment(value: TransactionType.expense, label: Text('هزینه')),
            ButtonSegment(value: TransactionType.income, label: Text('درآمد')),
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
          label: 'حساب',
          value: _accountId,
          onChanged: (value) => setState(() => _accountId = value),
          validator: (value) => value == null ? 'حساب را انتخاب کنید' : null,
          loadErrorText: 'خطا در بارگذاری حساب‌ها',
          exclude: isHistory,
        ),
        if (accountsAsync.value?.every(isHistory) ?? false)
          const AddAccountPrompt(message: 'هنوز حسابی نساخته‌اید.'),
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
        const SizedBox(height: 16),
        DropdownButtonFormField<RecurrenceFrequency>(
          initialValue: _frequency,
          decoration: const InputDecoration(labelText: 'دوره تکرار'),
          items: recurrenceFrequencyLabels.entries
              .map(
                (entry) => DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _frequency = value!),
        ),
        const SizedBox(height: 16),
        DateField(label: 'تاریخ شروع', date: _startDate, onTap: _pickDate),
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
        ),
      ],
    );
  }
}
