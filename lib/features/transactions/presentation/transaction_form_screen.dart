import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/calendar/jalali_month.dart';
import '../../../core/database/database.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../accounts/presentation/providers/accounts_provider.dart';
import '../../../core/utils/fold_name.dart';
import '../../debts/data/debt_check.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/presentation/providers/debts_provider.dart';
import '../data/transaction_repository.dart';
import '../../budget/domain/budget_messages.dart';
import '../../budget/domain/budget_status.dart';
import '../../budget/presentation/providers/budget_provider.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import 'providers/transactions_provider.dart';
import '../../../core/widgets/help_button.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.entry, this.goal});
  final TransactionEntry? entry;

  /// A new expense starts as what bought this goal and is linked to it.
  final Goal? goal;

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
  int? _categoryId;

  /// The debt a new installment pays off, or the one [widget.entry] does.
  late int? _debtId = widget.entry?.debtId;

  /// A payment of a debt stays an expense in its category.
  bool get _linked => widget.entry?.debtId != null;

  /// A payment of a recurring cost stays an expense.
  bool get _ofDue => widget.entry?.dueId != null;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _amountController = TextEditingController(
      text: switch (entry?.amount ?? widget.goal?.targetAmount) {
        null => '',
        final amount => formatNumber(amount),
      },
    );
    _noteController = TextEditingController(
      text: entry?.note ?? widget.goal?.name ?? '',
    );
    _type = entry?.type ?? TransactionType.expense;
    _date = entry?.date ?? DateTime.now();
    _categoryId = entry?.categoryId;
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

    final repository = ref.read(transactionRepositoryProvider);
    final amount = parseAmount(_amountController.text)!;

    final debt = _isEditing || _debtId == null
        ? null
        : (ref.read(debtStatesProvider).value ?? const <DebtState>[])
              .where((s) => s.debt.id == _debtId)
              .firstOrNull;
    try {
      // An installment of an investment is not an expense.
      if (debt != null && debt.debt.kind == DebtKind.investment) {
        await ref
            .read(debtRepositoryProvider)
            .pay(
              debt.debt.id,
              amount: amount,
              date: _date,
              note: _noteController.text,
            );
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(content: Text('در قسط ${debt.name} ثبت شد؛ جزو هزینه نیست')),
        );
        return;
      }
      await _write(repository, amount, debt?.debt.id);
    } on DebtError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'از مانده‌ی آن بیشتر است. اگر دیرکرد یا کارمزد داده‌ای، '
            'اول کل مبلغ را اصلاح کن.',
          ),
        ),
      );
      return;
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

  Future<void> _write(
    TransactionRepository repository,
    int amount,
    int? debtId,
  ) async {
    if (_isEditing) {
      await repository.update(
        widget.entry!.copyWith(
          amount: amount,
          date: _date,
          categoryId: Value(
            _type == TransactionType.transfer ? null : _categoryId,
          ),
          note: _noteController.text.trim(),
          type: _type,
        ),
      );
    } else {
      await repository.add(
        amount: amount,
        date: _date,
        accountId: await ref.read(accountRepositoryProvider).mainAccountId(),
        categoryId: _type == TransactionType.transfer ? null : _categoryId,
        note: _noteController.text.trim(),
        type: _type,
        debtId: debtId,
        goalId: widget.goal?.id,
      );
    }
  }

  /// What the saved expense did to its category's limit. The entry is already
  /// saved, so a failure here must not keep the form open.
  Future<String?> _budgetWarning() async {
    // What bought a goal is in no limit.
    if (_type != TransactionType.expense ||
        widget.goal != null ||
        widget.entry?.goalId != null) {
      return null;
    }
    try {
      final budgets = await ref.read(budgetRepositoryProvider).getAll();
      final transactions = await ref
          .read(transactionRepositoryProvider)
          .getAll();
      final monthly = await ref
          .read(savingRepositoryProvider)
          .getEffective(ref.read(nowProvider));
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
        monthly: monthly,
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
    final categoriesAsync = ref.watch(
      _type == TransactionType.income
          ? incomeCategoriesProvider
          : expenseCategoriesProvider,
    );

    final states = ref.watch(debtStatesProvider).value ?? const <DebtState>[];
    final categoryName = categoriesAsync.value
        ?.where((c) => c.id == _categoryId)
        .firstOrNull
        ?.name;
    // Only a new installment is asked about: an old one may already be in
    // what was paid before the debt was recorded.
    final open =
        !_isEditing &&
            _type == TransactionType.expense &&
            categoryName != null &&
            foldName(categoryName) == foldName('اقساط')
        ? [
            for (final s in states)
              if (s.remaining > 0) s,
          ]
        : const <DebtState>[];
    final linkedName = _linked
        ? states.where((s) => s.debt.id == _debtId).firstOrNull?.name
        : null;

    return FormPage(
      title: _isEditing ? 'ویرایش تراکنش' : 'تراکنش جدید',
      help: HelpTopic.transactionForm,
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        if (_type != TransactionType.transfer) ...[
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
            onSelectionChanged: _linked || _ofDue
                ? null
                : (selection) => setState(() {
                    _type = selection.first;
                    _categoryId = null;
                    _debtId = null;
                  }),
          ),
          const SizedBox(height: 16),
        ],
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
        TextFormField(
          inputFormatters: latinDigits,
          controller: _noteController,
          decoration: InputDecoration(
            labelText: switch (_type) {
              TransactionType.expense => 'چه خریدی؟ (اختیاری)',
              TransactionType.income => 'بابت چه؟ (اختیاری)',
              TransactionType.transfer => 'یادداشت (اختیاری)',
            },
          ),
        ),
        if (_type != TransactionType.transfer) ...[
          const SizedBox(height: 16),
          labeledDropdownField<Category>(
            asyncItems: categoriesAsync,
            idOf: (c) => c.id,
            labelOf: (c) => c.name,
            label: 'دسته',
            value: _categoryId,
            onChanged: _linked
                ? null
                : (value) => setState(() {
                    _categoryId = value;
                    _debtId = null;
                  }),
            validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
            loadErrorText: 'خطا در بارگذاری دسته‌ها',
          ),
        ],
        if (open.isNotEmpty) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _debtId,
            isExpanded: true,
            borderRadius: BorderRadius.circular(16),
            decoration: const InputDecoration(
              labelText: 'کدام وام یا قسط؟ (اختیاری)',
            ),
            items: [
              for (final s in open)
                DropdownMenuItem(
                  value: s.debt.id,
                  child: Text(s.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) => setState(() => _debtId = value),
          ),
        ],
        if (linkedName != null) ...[
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'وام یا قسط'),
            child: Text(linkedName),
          ),
        ],
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
      ],
    );
  }
}
