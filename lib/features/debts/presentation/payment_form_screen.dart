import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../data/debt_check.dart';
import '../domain/debt_math.dart';
import '../../investments/presentation/quantity_field.dart';
import 'debt_messages.dart';
import 'providers/debts_provider.dart';
import '../../../core/widgets/help_button.dart';

/// A new payment of a debt, or the change of an investment's installment.
class PaymentFormScreen extends ConsumerStatefulWidget {
  const PaymentFormScreen({super.key, required this.state, this.payment});
  final DebtState state;
  final InvestmentPayment? payment;

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final p = widget.payment;
    final state = widget.state;
    _date = p?.date ?? DateTime.now();
    _note.text = p?.note ?? state.name;
    final next = min(state.nextDueAmount, state.remaining);
    final amount = p?.amount ?? (next > 0 ? next : null);
    if (amount != null) _amount.text = formatNumber(amount);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _write(Future<void> Function() write) async {
    try {
      await write();
      if (mounted) Navigator.of(context).pop();
    } on DebtError catch (error) {
      if (mounted) showDebtError(context, error);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(debtRepositoryProvider);
    final amount = parseAmount(_amount.text)!;
    final old = widget.payment;
    await _write(
      () => old == null
          ? repository.pay(
              widget.state.debt.id,
              amount: amount,
              date: _date,
              note: _note.text,
            )
          : repository.updateInvestmentPayment(
              old.copyWith(
                amount: amount,
                date: _date,
                note: _note.text.trim(),
              ),
            ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف پرداخت',
      message: 'آیا از حذف این پرداخت مطمئن هستید؟',
    );
    if (!confirmed) return;
    await _write(
      () => ref
          .read(debtRepositoryProvider)
          .deleteInvestmentPayment(widget.payment!.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A new payment of an installment that varies says what it was.
    final varies =
        widget.payment == null && widget.state.debt.installments != null;
    final most = widget.state.remaining + (widget.payment?.amount ?? 0);
    return FormPage(
      help: HelpTopic.debts,
      title: widget.payment == null ? 'پرداخت' : 'ویرایش پرداخت',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.payment == null ? null : _delete,
      children: [
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          helperText: varies && widget.state.remaining > 0
              ? 'این قسط با همین مبلغ تسویه می‌شود'
              : null,
          validator: (value) =>
              validateAmount(value) ??
              (!(varies && widget.state.remaining > 0) &&
                      parseAmount(value!)! > most
                  ? 'اگر دیرکرد یا کارمزد داده‌ای، اول کل مبلغ را اصلاح کن.'
                  : null),
        ),
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        const SizedBox(height: 16),
        TextFormField(
          inputFormatters: latinDigits,
          controller: _note,
          decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)'),
        ),
      ],
    );
  }
}
