import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../domain/quantity.dart';
import 'labels.dart';
import 'providers/investments_provider.dart';
import 'quantity_field.dart';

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
  InvestmentKind? _kind;
  CoinType? _coinType;
  var _grams = true;
  late DateTime _date;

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
    final quantity = p.quantity;
    if (quantity == null) return;
    _grams = !isGold(p.kind) || quantity >= 1000;
    _quantity.text = quantityInput(p.kind, quantity, grams: _grams);
  }

  @override
  void dispose() {
    for (final c in [_amount, _quantity, _coinSoot, _name, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasQuantity => _quantity.text.trim().isNotEmpty;

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  /// Runs a write and leaves the form, or says why it was refused.
  Future<void> _write(Future<void> Function() write) async {
    try {
      await write();
      if (mounted) Navigator.of(context).pop();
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
                _hasQuantity
                    ? storedQuantity(kind, _quantity.text, grams: _grams)
                    : null,
              ),
              note: Value(_note.text.trim()),
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف سرمایه',
      message: 'آیا از حذف این خرید مطمئن هستید؟',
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
              _hasQuantity && value == null ? 'نوع سکه را انتخاب کنید' : null,
        ),
        if (_coinType == CoinType.parsian) ...[
          gap,
          TextFormField(
            controller: _coinSoot,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'وزن هر سکه (سوت)'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return _hasQuantity ? 'وزن سکه را بنویسید' : null;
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
          label: 'تعداد (اختیاری)',
        ),
      ];
    }
    if (isGold(kind)) {
      return [
        gap,
        QuantityField(
          kind: kind,
          controller: _quantity,
          label: 'وزن (اختیاری)',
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
        validator: (value) => _hasQuantity && (value ?? '').trim().isEmpty
            ? 'اسم را بنویسید'
            : null,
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
        label: 'مقدار (اختیاری)',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind;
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
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'چه خریدی؟ (اختیاری)'),
        ),
      ],
    );
  }
}
