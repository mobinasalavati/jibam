import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../debts/data/debt_check.dart';
import '../../debts/domain/debt_math.dart';
import '../../debts/presentation/debt_messages.dart';
import '../../debts/presentation/providers/debts_provider.dart';
import '../../debts/presentation/schedule_fields.dart';
import '../data/investment_repository.dart';
import '../domain/quantity.dart';
import 'description_field.dart';
import 'investment_tile.dart';
import 'labels.dart';
import 'providers/investments_provider.dart';
import 'quantity_field.dart';
import 'top_up_form_screen.dart';

class InvestmentFormScreen extends ConsumerStatefulWidget {
  const InvestmentFormScreen({super.key, this.purchase});
  final Investment? purchase;

  @override
  ConsumerState<InvestmentFormScreen> createState() =>
      _InvestmentFormScreenState();
}

class _InvestmentFormScreenState extends ConsumerState<InvestmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  final _coinSoot = TextEditingController();
  final _name = TextEditingController();
  final _note = TextEditingController();
  final _description = TextEditingController();
  InvestmentKind? _kind;
  CoinType? _coinType;
  var _grams = true;
  late DateTime _date;
  final _paid = TextEditingController();
  final _monthly = TextEditingController();
  DateTime? _due;
  var _installments = false;
  var _hasDebt = false;

  /// The debt of the purchase being edited, as it was read.
  DebtState? _debt;

  /// Whether the debt of the purchase being edited has been read. Saving
  /// before that could remove it.
  late var _ready = widget.purchase == null;

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    _date = p?.date ?? DateTime.now();
    if (p == null) return;
    _amount.text = formatNumber(p.amount);
    _kind = p.kind;
    _coinType = p.coinType;
    _coinSoot.text = p.coinSoot?.toString() ?? '';
    _name.text = p.name;
    _note.text = p.note;
    _description.text = p.description ?? '';
    final quantity = p.quantity;
    if (quantity == null) return;
    _grams = !isGold(p.kind) || quantity >= 1000;
    _quantity.text = quantityInput(p.kind, quantity, grams: _grams);
  }

  @override
  void dispose() {
    for (final c in [
      _amount,
      _quantity,
      _coinSoot,
      _name,
      _note,
      _description,
      _paid,
      _monthly,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fillDebt(DebtState state) {
    _installments = _hasDebt = true;
    _debt = state;
    if (state.debt.paidBefore > 0) {
      _paid.text = formatNumber(state.debt.paidBefore);
    }
    final monthly = state.debt.monthly;
    if (monthly != null) {
      _monthly.text = formatNumber(monthly);
      _due = state.formDue;
    }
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
    } on DebtError catch (error) {
      if (mounted) showDebtError(context, error);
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
    if (!_ready || !_formKey.currentState!.validate()) return;
    final kind = _kind!;
    final coin = kind == InvestmentKind.coin;
    final parsian = coin && _coinType == CoinType.parsian;
    final soot = parsian ? parseQuantity(_coinSoot.text) : null;
    final old = widget.purchase;
    await _write(
      () => ref
          .read(investmentRepositoryProvider)
          .savePurchase(
            InvestmentsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              amount: parseAmount(_amount.text)!,
              date: _date,
              kind: kind,
              coinType: Value(coin ? _coinType : null),
              coinSoot: Value(
                soot == null ? null : wholeQuantity(soot)!.toInt(),
              ),
              name: Value(isNamed(kind) ? _name.text.trim() : ''),
              quantity: Value(
                storedQuantity(kind, _quantity.text, grams: _grams),
              ),
              note: Value(_note.text.trim()),
              description: Value(_description.text.trim()),
            ),
            installments: _installments
                ? (
                    paidBefore: parseAmount(_paid.text) ?? 0,
                    schedule: scheduleOf(_monthly, _due),
                  )
                : null,
          ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف سرمایه',
      message: _hasDebt
          ? 'این خرید و قسط‌های ثبت‌شده‌اش حذف می‌شود.'
          : 'آیا از حذف این خرید مطمئن هستید؟',
    );
    if (!confirmed) return;
    await _write(
      () => ref
          .read(investmentRepositoryProvider)
          .deletePurchase(widget.purchase!.id),
    );
  }

  List<Widget> _quantityFields(InvestmentKind kind) {
    const gap = SizedBox(height: 16);
    if (kind == InvestmentKind.coin) {
      return [
        gap,
        DropdownButtonFormField<CoinType>(
          initialValue: _coinType,
          isExpanded: true,
          borderRadius: BorderRadius.circular(16),
          decoration: const InputDecoration(labelText: 'نوع سکه'),
          items: [
            for (final type in CoinType.values)
              DropdownMenuItem(value: type, child: Text(coinName(type))),
          ],
          onChanged: (value) => setState(() => _coinType = value),
          validator: (value) =>
              value == null ? 'نوع سکه را انتخاب کنید' : null,
        ),
        if (_coinType == CoinType.parsian) ...[
          gap,
          TextFormField(
            controller: _coinSoot,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'وزن سکه (سوت)'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'وزن سکه را بنویسید';
              }
              final soot = parseQuantity(value);
              return soot == null || wholeQuantity(soot) == null
                  ? 'عدد کامل بنویسید'
                  : null;
            },
          ),
        ],
        gap,
        QuantityField(
          kind: kind,
          controller: _quantity,
          label: 'تعداد',
          required: true,
        ),
      ];
    }
    if (isGold(kind)) {
      return [
        gap,
        QuantityField(
          kind: kind,
          controller: _quantity,
          label: 'وزن',
          required: true,
          grams: _grams,
          onUnit: (grams) => setState(() => _grams = grams),
        ),
      ];
    }
    final used = <String>{
      for (final p in ref.watch(investmentsProvider).value ?? const [])
        if (p.kind == kind && p.name.isNotEmpty) p.name,
    };
    return [
      gap,
      TextFormField(
        controller: _name,
        decoration: InputDecoration(labelText: 'اسم (${kindName(kind)})'),
        validator: (value) =>
            (value ?? '').trim().isEmpty ? 'اسم را بنویسید' : null,
      ),
      if (used.isNotEmpty)
        Wrap(
          spacing: 8,
          children: [
            for (final name in used)
              ActionChip(label: Text(name), onPressed: () => _name.text = name),
          ],
        ),
      gap,
      QuantityField(
        kind: kind,
        controller: _quantity,
        label: 'مقدار',
        required: true,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
    if (!_ready) {
      final states = ref.watch(debtStatesProvider).value;
      if (states != null) {
        _ready = true;
        final state = states
            .where((s) => s.debt.investmentId == widget.purchase!.id)
            .firstOrNull;
        if (state != null) _fillDebt(state);
      }
    }
    return FormPage(
      title: widget.purchase == null ? 'سرمایه‌ی جدید' : 'ویرایش سرمایه',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.purchase == null ? null : _delete,
      children: [
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          validator: validateAmount,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'چه خریدی؟ (اختیاری)'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<InvestmentKind>(
          initialValue: _kind,
          isExpanded: true,
          borderRadius: BorderRadius.circular(16),
          decoration: const InputDecoration(labelText: 'نوع'),
          items: [
            for (final k in InvestmentKind.values)
              DropdownMenuItem(value: k, child: Text(kindName(k))),
          ],
          onChanged: (value) => setState(() {
            _kind = value;
            _quantity.clear();
          }),
          validator: (value) => value == null ? 'نوع را انتخاب کنید' : null,
        ),
        if (kind != null) ..._quantityFields(kind),
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        const SizedBox(height: 16),
        DescriptionField(_description),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('قسطی'),
          value: _installments,
          onChanged: (value) => setState(() => _installments = value),
        ),
        if (_installments) ...[
          const SizedBox(height: 8),
          AmountField(
            controller: _paid,
            label: 'تا الان چقدر داده‌ام (اختیاری)',
            validator: validatePaid,
            helperText: paidHelper(_debt),
          ),
          const SizedBox(height: 16),
          ScheduleFields(
            amount: _monthly,
            date: _due,
            onDate: (date) => setState(() => _due = date),
          ),
          const SizedBox(height: 8),
          const Text(paidOnlyHint, style: TextStyle(fontSize: 12)),
        ],
        if (widget.purchase case final saved?) ...[
          const SizedBox(height: 16),
          for (final t
              in ref.watch(investmentTopUpsProvider).value ??
                  const <InvestmentTopUp>[])
            if (t.investmentId == saved.id) InvestmentTile.topUp(t, saved),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TopUpFormScreen(purchase: saved),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('پول بیشتری دادم'),
          ),
        ],
      ],
    );
  }
}
