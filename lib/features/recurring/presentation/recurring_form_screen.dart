import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/utils/recurrence_frequency_labels.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/recurring_provider.dart';
import '../../../core/widgets/help_button.dart';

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
  int? _categoryId;

  bool get _isEditing => widget.recurring != null;

  /// Whether the date is the first time due, as for every new cost.
  bool get _startIsDue =>
      widget.recurring?.startIsDue ?? _type == TransactionType.expense;

  @override
  void initState() {
    super.initState();
    final recurring = widget.recurring;
    _amountController = TextEditingController(
      text: recurring == null ? '' : formatNumber(recurring.amount),
    );
    _noteController = TextEditingController(text: recurring?.note ?? '');
    _type = recurring?.type ?? TransactionType.expense;
    _frequency = recurring?.frequency ?? RecurrenceFrequency.monthly;
    _startDate = recurring?.startDate ?? DateTime.now();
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
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(recurringRepositoryProvider);
    final amount = parseAmount(_amountController.text)!;

    if (_isEditing) {
      await repository.update(
        widget.recurring!.copyWith(
          amount: amount,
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
        accountId: await ref.read(accountRepositoryProvider).mainAccountId(),
        categoryId: _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        frequency: _frequency,
        startDate: _startDate,
        startIsDue: _startIsDue,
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
    final categoriesAsync = ref.watch(
      _type == TransactionType.income
          ? incomeCategoriesProvider
          : expenseCategoriesProvider,
    );

    return FormPage(
      help: HelpTopic.recurring,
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
          // What was recorded or left unpaid belongs to the kind it has.
          onSelectionChanged: _isEditing
              ? null
              : (selection) => setState(() {
                  _type = selection.first;
                  _categoryId = null;
                }),
        ),
        const SizedBox(height: 16),
        AmountField(
          controller: _amountController,
          label: 'مبلغ',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'مبلغ را وارد کنید';
            }
            final amount = parseAmount(value);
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
        DateField(
          label: _startIsDue ? 'تاریخ اولین سررسید' : 'تاریخ شروع',
          date: _startDate,
          onTap: _pickDate,
        ),
        const SizedBox(height: 16),
        TextFormField(
          inputFormatters: latinDigits,
          controller: _noteController,
          decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
        ),
      ],
    );
  }
}
