import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../data/debt_check.dart';
import '../domain/debt_math.dart';
import '../../investments/presentation/quantity_field.dart';
import 'debt_messages.dart';
import 'providers/debts_provider.dart';
import 'schedule_fields.dart';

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
    _paid.addListener(() => setState(() {}));
  }

  void _fill(DebtState old) {
    _name.text = old.name;
    _total.text = formatNumber(old.total);
    if (old.debt.paidBefore > 0) {
      _paid.text = formatNumber(old.debt.paidBefore);
    }
    final monthly = old.debt.monthly;
    if (monthly != null) {
      _monthly.text = formatNumber(monthly);
      _due = old.formDue;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _total, _paid, _received, _monthly]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Only a loan taken today, with nothing paid back, is likely new money.
  bool get _recordIncome {
    final now = DateTime.now();
    final today =
        _date.year == now.year &&
        _date.month == now.month &&
        _date.day == now.day;
    return _asIncome ?? (today && _paid.text.trim().isEmpty);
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
            total: parseAmount(_total.text)!,
            date: _date,
            paidBefore: parseAmount(_paid.text) ?? 0,
            schedule: scheduleOf(_monthly, _due),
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
      title: widget.existing == null ? 'وام جدید' : 'ویرایش وام',
      formKey: _formKey,
      onSave: _save,
      children: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'اسم وام'),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'اسم را بنویسید' : null,
        ),
        gap,
        AmountField(
          controller: _total,
          label: 'کل مبلغی که باید پس بدهم',
          validator: validateAmount,
        ),
        gap,
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        gap,
        AmountField(
          controller: _paid,
          label: 'تا الان چقدر پس داده‌ام (اختیاری)',
          validator: validatePaid,
          helperText: paidHelper(widget.existing),
        ),
        if (widget.existing == null) ...[
          gap,
          AmountField(
            controller: _received,
            label: 'مبلغی که گرفتم (اختیاری)',
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('در درآمد ثبت شود'),
            value: _recordIncome,
            onChanged: (value) => setState(() => _asIncome = value),
          ),
        ] else
          gap,
        ScheduleFields(
          amount: _monthly,
          date: _due,
          onDate: (date) => setState(() => _due = date),
        ),
        const SizedBox(height: 8),
        const Text(paidOnlyHint, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
