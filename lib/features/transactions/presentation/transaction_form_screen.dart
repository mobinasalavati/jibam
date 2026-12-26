import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../accounts/presentation/add_account_prompt.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../budget/domain/budget_messages.dart';
import '../../budget/domain/budget_status.dart';
import '../../budget/domain/goal_math.dart';
import '../../budget/presentation/providers/budget_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../import/data/import_repository.dart';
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
    final picked = await pickJalaliDate(context, _date);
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
    if (!mounted) return;
    final warning = await _budgetWarning();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    // An earlier warning may no longer be true after this save.
    messenger.clearSnackBars();
    if (warning != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(warning), duration: const Duration(seconds: 6)),
      );
    }
  }

  /// What the saved expense did to its category's limit. The entry is already
  /// saved, so a failure here must not keep the form open.
  Future<String?> _budgetWarning() async {
    if (_type != TransactionType.expense) return null;
    try {
      final budgets = await ref.read(budgetRepositoryProvider).getAll();
      final transactions = await ref
          .read(transactionRepositoryProvider)
          .getAll();
      final goals = await ref.read(goalRepositoryProvider).getAll();
      final categories = await ref.read(categoryRepositoryProvider).getAll();
      final month = JalaliMonth.of(_date);
      final statuses = budgetStatuses(
        budgets: budgets,
        transactions: transactions,
        month: month,
      );
      final status = statuses
          .where((s) => s.categoryId == _categoryId)
          .firstOrNull;
      if (status == null) return null;
      final message = categoryMessage(
        status,
        categoryName: categories.firstWhere((c) => c.id == _categoryId).name,
        month: month,
      );
      final now = ref.read(nowProvider);
      if (message == null ||
          status.level != BudgetLevel.over ||
          month != JalaliMonth.of(now)) {
        return message;
      }
      final impact = impactMessage(
        overspend: totalOverspend(statuses),
        requiredMonthly: totalRequiredMonthly(goals, now),
      );
      return [message, ?impact].join('\n');
    } catch (error) {
      debugPrint('budget warning failed: $error');
      return null;
    }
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

    // The account of imported history is kept only on the entries it holds.
    bool isHistory(Account a) =>
        a.name == historyAccountName &&
        a.id != widget.entry?.accountId &&
        a.id != widget.entry?.toAccountId;
    final usableAccounts = accountsAsync.value?.where((a) => !isHistory(a));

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
          exclude: isHistory,
        ),
        if (usableAccounts?.isEmpty ?? false)
          const AddAccountPrompt(message: 'هنوز حسابی نساخته‌اید.'),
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
            exclude: (a) => a.id == _accountId || isHistory(a),
          ),
          if (usableAccounts?.length == 1)
            const AddAccountPrompt(
              message: 'برای انتقال، حساب دومی لازم است.',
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
