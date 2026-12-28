import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../data/debt_check.dart';
import '../domain/debt_math.dart';
import '../../investments/presentation/quantity_field.dart';
import 'debt_messages.dart';
import 'providers/debts_provider.dart';
import 'schedule_fields.dart';
import '../../../core/widgets/help_button.dart';

/// A loan, new or being changed.
class LoanFormScreen extends ConsumerStatefulWidget {
  const LoanFormScreen({super.key, this.existing});
  final DebtState? existing;

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _total = TextEditingController();
  final _paid = TextEditingController();
  final _received = TextEditingController();
  final _monthly = TextEditingController();
  final _count = TextEditingController();
  DateTime? _due;
  late DateTime _date;

  /// Null until the user touches the switch.
  bool? _asIncome;

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    _date = old?.date ?? DateTime.now();
    if (old != null) _fill(old);
    // Added last: the switch's default depends on this field.
    for (final c in [_paid, _monthly, _count, _total, _received]) {
      c.addListener(() => setState(() {}));
    }
  }

  void _fill(DebtState old) {
    _name.text = old.name;
    if (old.debt.paidBefore > 0) {
      _paid.text = formatNumber(old.debt.paidBefore);
    }
    final monthly = old.debt.monthly;
    if (monthly != null) {
      _monthly.text = formatNumber(monthly);
      _due = old.formDue;
      if (monthly > 0) {
        final count = (old.total + monthly - 1) ~/ monthly;
        _count.text = '$count';
        // Left empty, so that it follows the two fields it comes from.
        if (count * monthly == old.total) return;
      }
    }
    _total.text = formatNumber(old.total);
  }

  @override
  void dispose() {
    for (final c in [_name, _total, _paid, _received, _monthly, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Installments of a new loan that had their day before today. They are
  /// taken as paid while «تا الان» is left empty.
  int get _passed {
    final monthly = parseAmount(_monthly.text);
    final total = _totalToPay;
    final due = _due;
    if (widget.existing != null ||
        monthly == null ||
        monthly <= 0 ||
        total == null ||
        total <= 0 ||
        due == null) {
      return 0;
    }
    final count = (total + monthly - 1) ~/ monthly;
    return installmentsPassed(due, ref.read(nowProvider), count);
  }

  int get _paidBefore {
    if (_paid.text.trim().isNotEmpty) return parseAmount(_paid.text) ?? 0;
    final passed = _passed;
    return passed == 0
        ? 0
        : min(passed * parseAmount(_monthly.text)!, _totalToPay!);
  }

  String? get _paidHelper {
    if (widget.existing != null) return paidHelper(widget.existing);
    final passed = _passed;
    return passed == 0 || _paid.text.trim().isNotEmpty
        ? null
        : 'خالی بگذارید؛ حساب می‌شود: $passed قسط = ${formatToman(_paidBefore)}';
  }

  /// Only a loan taken today, with nothing paid back, is likely new money.
  bool get _recordIncome {
    final now = DateTime.now();
    final today =
        _date.year == now.year &&
        _date.month == now.month &&
        _date.day == now.day;
    return _asIncome ?? (today && _paid.text.trim().isEmpty && _passed == 0);
  }

  /// The installments' amount times their number, when both are written.
  int? get _computed {
    final monthly = parseAmount(_monthly.text);
    final count = int.tryParse(normalizeDigits(_count.text.trim()));
    return monthly == null || monthly <= 0 || count == null || count <= 0
        ? null
        : monthly * count;
  }

  int? get _totalToPay =>
      _total.text.trim().isEmpty ? _computed : parseAmount(_total.text);

  String? get _totalHelper {
    final total = _totalToPay;
    if (total == null) return 'اگر قسط دارد، لازم نیست بنویسید';
    final received = parseAmount(_received.text);
    return [
      if (_total.text.trim().isEmpty)
        'خالی بگذارید؛ حساب می‌شود: ${formatToman(total)}',
      if (received != null && received > 0 && total > received)
        '${formatToman(total - received)} بیشتر از مبلغی که گرفته‌اید',
    ].join('\n');
  }

  /// The next installment to pay. A new loan is given its first one, so
  /// those already paid are stepped over.
  Schedule? _schedule(int paidBefore) {
    final schedule = scheduleOf(_monthly, _due);
    if (schedule == null || widget.existing != null) return schedule;
    return (
      monthly: schedule.monthly,
      firstDue: dueDate(schedule.firstDue, paidBefore ~/ schedule.monthly),
    );
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.existing;
    final received = old == null && _recordIncome
        ? parseAmount(_received.text)
        : null;
    try {
      await ref
          .read(debtRepositoryProvider)
          .saveLoan(
            old: old?.debt,
            name: _name.text.trim(),
            total: _totalToPay!,
            date: _date,
            paidBefore: _paidBefore,
            schedule: _schedule(_paidBefore),
            received: received != null && received > 0 ? received : null,
          );
      if (mounted) Navigator.of(context).pop();
    } on DebtError catch (error) {
      if (mounted) showDebtError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return FormPage(
      help: HelpTopic.loanForm,
      title: widget.existing == null ? 'وام جدید' : 'ویرایش وام',
      formKey: _formKey,
      onSave: _save,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: _name,
          decoration: const InputDecoration(labelText: 'اسم وام'),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'اسم را بنویسید' : null,
        ),
        if (widget.existing == null) ...[
          gap,
          AmountField(controller: _received, label: 'مبلغی که گرفتم (اختیاری)'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('در درآمد ثبت شود'),
            value: _recordIncome,
            onChanged: (value) => setState(() => _asIncome = value),
          ),
        ] else
          gap,
        DateField(label: 'تاریخ گرفتن وام', date: _date, onTap: _pickDate),
        gap,
        ScheduleFields(
          amount: _monthly,
          date: _due,
          onDate: (date) => setState(() => _due = date),
          dateLabel: widget.existing == null
              ? 'تاریخ اولین قسط (اختیاری)'
              : 'تاریخ قسط بعدی (اختیاری)',
        ),
        gap,
        TextFormField(
          inputFormatters: latinDigits,
          controller: _count,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(
            labelText: 'چند قسط است؟ (چند ماه)',
          ),
          validator: (value) {
            final text = normalizeDigits((value ?? '').trim());
            return text.isEmpty || (int.tryParse(text) ?? 0) > 0
                ? null
                : 'یک عدد درست بنویسید';
          },
        ),
        gap,
        AmountField(
          controller: _total,
          label: 'کل مبلغی که باید پس بدهم',
          helperText: _totalHelper,
          validator: (value) => (value ?? '').trim().isNotEmpty
              ? validateAmount(value)
              : _computed == null
              ? 'قسط و تعدادش، یا کل مبلغ را بنویسید'
              : null,
        ),
        gap,
        AmountField(
          controller: _paid,
          label: 'تا الان چقدر پس داده‌ام (اختیاری)',
          validator: validatePaid,
          helperText: _paidHelper,
        ),
        const SizedBox(height: 8),
        const Text(paidOnlyHint, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
