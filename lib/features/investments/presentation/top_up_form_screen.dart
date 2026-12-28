import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../data/investment_repository.dart';
import 'labels.dart';
import 'providers/investments_provider.dart';
import 'quantity_field.dart';
import '../../../core/widgets/help_button.dart';

/// Says why a change to added money, or to its purchase, was refused.
void showTopUpError(BuildContext context, TopUpError error) =>
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (error.reason) {
          TopUpRefusal.beforePurchase =>
            'تاریخ پول اضافه نمی‌تواند پیش از تاریخ خرید باشد.',
          TopUpRefusal.noQuantity => 'اول وزن خود خرید را بنویسید.',
          TopUpRefusal.changesItem =>
            'این خرید وزن اضافه دارد؛ نوع و وزنش را نمی‌شود برداشت. '
                'اول پول اضافه را حذف کنید.',
        }),
      ),
    );

/// More money paid later for [purchase].
class TopUpFormScreen extends ConsumerStatefulWidget {
  const TopUpFormScreen({super.key, required this.purchase, this.topUp});
  final Investment purchase;
  final InvestmentTopUp? topUp;

  @override
  ConsumerState<TopUpFormScreen> createState() => _TopUpFormScreenState();
}

class _TopUpFormScreenState extends ConsumerState<TopUpFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  var _grams = true;
  late DateTime _date;

  /// Only gold that already has a weight can get heavier.
  bool get _canWeigh =>
      isGold(widget.purchase.kind) && widget.purchase.quantity != null;

  @override
  void initState() {
    super.initState();
    final old = widget.topUp;
    _date = old?.date ?? DateTime.now();
    if (old == null) return;
    _amount.text = formatNumber(old.amount);
    final quantity = old.quantity;
    if (quantity == null) return;
    _grams = quantity >= 1000;
    _quantity.text = quantityInput(
      widget.purchase.kind,
      quantity,
      grams: _grams,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  /// Runs a write and leaves the form, or says why it was refused.
  Future<void> _write(Future<void> Function() write) async {
    try {
      await write();
      if (mounted) Navigator.of(context).pop();
    } on TopUpError catch (error) {
      if (mounted) showTopUpError(context, error);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'این تغییر، مقدارِ فروخته‌شده را از موجودی بیشتر می‌کند. '
            'اول آن فروش را اصلاح کنید.',
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.topUp;
    await _write(
      () => ref
          .read(investmentRepositoryProvider)
          .saveTopUp(
            InvestmentTopUpsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              investmentId: widget.purchase.id,
              amount: parseAmount(_amount.text)!,
              date: _date,
              quantity: Value(
                _quantity.text.trim().isEmpty
                    ? null
                    : storedQuantity(
                        widget.purchase.kind,
                        _quantity.text,
                        grams: _grams,
                      ),
              ),
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف پول اضافه',
      message: 'آیا از حذف این مبلغ مطمئن هستید؟',
    );
    if (!confirmed) return;
    await _write(
      () =>
          ref.read(investmentRepositoryProvider).deleteTopUp(widget.topUp!.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.purchase.note;
    return FormPage(
      help: HelpTopic.investmentForm,
      title: 'پول اضافه',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.topUp == null ? null : _delete,
      children: [
        Text('برای ${note.isNotEmpty ? note : kindName(widget.purchase.kind)}'),
        const SizedBox(height: 16),
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          validator: validateAmount,
        ),
        if (_canWeigh) ...[
          const SizedBox(height: 16),
          QuantityField(
            kind: widget.purchase.kind,
            controller: _quantity,
            label: 'وزن اضافه (اختیاری)',
            grams: _grams,
            onUnit: (grams) => setState(() => _grams = grams),
          ),
        ],
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
      ],
    );
  }
}
