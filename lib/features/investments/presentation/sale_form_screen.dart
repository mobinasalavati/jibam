import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../domain/holdings.dart';
import 'investment_form_screen.dart';
import 'investment_tile.dart';
import 'labels.dart';
import 'providers/investments_provider.dart';
import 'quantity_field.dart';
import '../../gifts/presentation/providers/gifts_provider.dart';

/// True when [p] has no quantity and may be what [item] is made of. A detail
/// it does not say (coin type, weight, name) may be any.
bool _mayBe(Investment p, ItemKey item) {
  if (p.quantity != null || p.kind != item.kind) return false;
  if (p.kind == InvestmentKind.coin) {
    return p.coinType == null ||
        (p.coinType == item.coinType &&
            (p.coinSoot == null || p.coinSoot == item.coinSoot));
  }
  if (p.name.trim().isEmpty) return true;
  return itemKey(p.kind, p.coinType, p.coinSoot, p.name) == item;
}

/// A sale of some of one item the user holds.
class SaleFormScreen extends ConsumerStatefulWidget {
  const SaleFormScreen({super.key, this.sale});
  final InvestmentSale? sale;

  @override
  ConsumerState<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends ConsumerState<SaleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  final _note = TextEditingController();
  ItemKey? _item;
  var _name = '';
  var _grams = true;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final s = widget.sale;
    _date = s?.date ?? DateTime.now();
    if (s == null) return;
    _item = itemKey(s.kind, s.coinType, s.coinSoot, s.name);
    _name = s.name;
    _amount.text = formatNumber(s.amount);
    _note.text = s.note;
    _grams = !isGold(s.kind) || s.quantity >= 1000;
    _quantity.text = quantityInput(s.kind, s.quantity, grams: _grams);
  }

  @override
  void dispose() {
    for (final c in [_amount, _quantity, _note]) {
      c.dispose();
    }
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
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('در آن تاریخ این مقدار را نداشته‌اید.')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final item = _item!;
    final old = widget.sale;
    await _write(
      () => ref
          .read(investmentRepositoryProvider)
          .saveSale(
            InvestmentSalesCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              amount: parseAmount(_amount.text)!,
              date: _date,
              kind: item.kind,
              coinType: Value(item.coinType),
              coinSoot: Value(item.coinSoot),
              name: Value(_name),
              quantity: storedQuantity(
                item.kind,
                _quantity.text,
                grams: _grams,
              )!,
              note: Value(_note.text.trim()),
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف فروش',
      message: 'آیا از حذف این فروش مطمئن هستید؟',
    );
    if (!confirmed) return;
    await _write(
      () => ref.read(investmentRepositoryProvider).deleteSale(widget.sale!.id),
    );
  }

  /// Opens the purchases of an item that still need a quantity.
  void _completePurchases(List<Investment> purchases) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => purchases.length == 1
            ? InvestmentFormScreen(purchase: purchases.single)
            : _Unquantified(purchases),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purchases = ref.watch(investmentsProvider).value ?? const [];
    final sales = [
      for (final s in ref.watch(investmentSalesProvider).value ?? const [])
        // The sale being edited does not count against itself.
        if (s.id != widget.sale?.id) s as InvestmentSale,
    ];
    final portfolio = portfolioAsOf(
      purchases,
      sales,
      topUps: ref.watch(investmentTopUpsProvider).value ?? const [],
      gifts: ref.watch(giftsProvider).value ?? const [],
    );
    final held = {for (final h in portfolio.holdings) h.item: h};
    final hidden = ref.watch(hideAmountsProvider);

    final editing = widget.sale;
    final items = <ItemKey, String>{
      for (final h in portfolio.holdings) h.item: h.name,
      if (editing != null)
        itemKey(editing.kind, editing.coinType, editing.coinSoot, editing.name):
            editing.name,
    };
    final blocked = <ItemKey, List<Investment>>{};
    for (final p in purchases) {
      if (p.quantity != null) continue;
      final key = itemKey(p.kind, p.coinType, p.coinSoot, p.name);
      if (items.containsKey(key)) continue;
      blocked.putIfAbsent(key, () => []).add(p);
    }

    final item = _item;
    final balance = item == null ? 0.0 : held[item]?.quantity ?? 0;

    return HiddenAmounts(
      hidden: hidden,
      child: FormPage(
        title: editing == null ? 'فروختم' : 'ویرایش فروش',
        formKey: _formKey,
        onSave: _save,
        onDelete: editing == null ? null : _delete,
        children: [
          if (items.isEmpty && blocked.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('هنوز چیزی برای فروش ثبت نشده است.'),
            ),
          FormField<ItemKey>(
            validator: (_) => _item == null ? 'چه فروختی؟' : null,
            builder: (state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry(:key, :value) in items.entries)
                  Builder(
                    builder: (context) => _ItemRow(
                      label: itemLabel(
                        key.kind,
                        key.coinType,
                        key.coinSoot,
                        value,
                      ),
                      detail: maskable(
                        context,
                        'موجودی: ${quantityText(key.kind, held[key]?.quantity ?? 0)}',
                      ),
                      selected: key == _item,
                      onTap: () => setState(() {
                        _item = key;
                        _name = value;
                        _quantity.clear();
                      }),
                    ),
                  ),
                for (final MapEntry(:key, :value) in blocked.entries)
                  _ItemRow(
                    label: itemLabel(
                      key.kind,
                      key.coinType,
                      key.coinSoot,
                      value.first.name,
                    ),
                    detail: 'اول مقدارش را بنویس',
                    onTap: () => _completePurchases(value),
                  ),
                if (state.hasError)
                  Text(
                    state.errorText!,
                    style: const TextStyle(
                      color: AppColors.expense,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (context) => QuantityField(
              kind: item?.kind ?? InvestmentKind.stock,
              controller: _quantity,
              label: 'مقدار فروخته‌شده',
              required: true,
              grams: _grams,
              onUnit: item != null && isGold(item.kind)
                  ? (grams) => setState(() => _grams = grams)
                  : null,
              check: (stored) {
                if (item == null || stored <= balance + 1e-8) return null;
                return purchases.any((p) => _mayBe(p, item))
                    ? 'بیشتر از موجودی است. اول مقدارش را بنویس'
                    : 'بیشتر از موجودی است';
              },
            ),
          ),
          const SizedBox(height: 16),
          AmountField(
            controller: _amount,
            label: 'مبلغ دریافتی',
            validator: validateAmount,
          ),
          const SizedBox(height: 16),
          DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'برای چی فروختی؟ (اختیاری)',
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.label,
    required this.detail,
    required this.onTap,
    this.selected,
  });

  final String label;
  final String detail;
  final VoidCallback onTap;

  /// Null for a row that cannot be chosen.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(switch (selected) {
        null => Icons.edit_outlined,
        true => Icons.radio_button_checked,
        false => Icons.radio_button_off,
      }, color: selected == null ? AppColors.textMuted : AppColors.primary),
      title: Text(label),
      subtitle: Text(detail),
      onTap: onTap,
    );
  }
}

/// The purchases that need a quantity before they can be sold.
class _Unquantified extends ConsumerWidget {
  const _Unquantified(this.purchases);
  final List<Investment> purchases;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = {for (final p in purchases) p.id};
    final current = ref.watch(investmentsProvider).value ?? purchases;
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
        appBar: AppBar(title: const Text('اول مقدارش را بنویس')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final p in current)
                    if (ids.contains(p.id) && p.quantity == null)
                      InvestmentTile.purchase(p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
