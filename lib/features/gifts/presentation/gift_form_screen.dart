import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../claims/presentation/person_field.dart';
import '../../investments/domain/holdings.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/providers/investments_provider.dart';
import '../../investments/presentation/quantity_field.dart';
import 'providers/gifts_provider.dart';

const _sourceNames = {
  GiftSource.bought: 'تازه خریدم',
  GiftSource.investment: 'از سرمایه',
  GiftSource.earlier: 'از قبل بوده',
};

/// The form of the gift with [id], for a tap on its expense.
class GiftLink extends ConsumerWidget {
  const GiftLink(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gift = ref
        .watch(giftsProvider)
        .value
        ?.where((g) => g.id == id)
        .firstOrNull;
    return gift == null
        ? Scaffold(appBar: AppBar())
        : GiftFormScreen(gift: gift);
  }
}

class GiftFormScreen extends ConsumerStatefulWidget {
  const GiftFormScreen({super.key, this.gift});
  final Gift? gift;

  @override
  ConsumerState<GiftFormScreen> createState() => _GiftFormScreenState();
}

class _GiftFormScreenState extends ConsumerState<GiftFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _person = TextEditingController();
  final _what = TextEditingController();
  final _amount = TextEditingController();
  final _quantity = TextEditingController();
  var _source = GiftSource.bought;
  ItemKey? _item;
  var _name = '';
  var _grams = true;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    final gift = widget.gift;
    if (gift == null) {
      _date = DateTime.now();
      return;
    }
    _source = gift.source;
    _date = gift.date;
    _person.text = gift.person;
    _what.text = gift.title;
    final amount = gift.amount;
    if (amount != null) _amount.text = formatNumber(amount);
    final kind = gift.kind;
    final quantity = gift.quantity;
    if (kind == null || quantity == null) return;
    _item = itemKey(kind, gift.coinType, gift.coinSoot, gift.name);
    _name = gift.name;
    _grams = !isGold(kind) || quantity >= 1000;
    _quantity.text = quantityInput(kind, quantity, grams: _grams);
  }

  @override
  void dispose() {
    for (final c in [_person, _what, _amount, _quantity]) {
      c.dispose();
    }
    super.dispose();
  }

  void _choose(GiftSource source) => setState(() {
    _source = source;
    // An old gift's day is often not known.
    _date = source == GiftSource.earlier ? null : DateTime.now();
  });

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date ?? DateTime.now());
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
    final item = _source == GiftSource.investment ? _item : null;
    final old = widget.gift;
    final typed = _what.text.trim();
    await _write(
      () => ref
          .read(giftRepositoryProvider)
          .save(
            GiftsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              person: _person.text.trim(),
              // What was taken from the investments names itself.
              title: typed.isNotEmpty
                  ? typed
                  : itemLabel(
                      item!.kind,
                      item.coinType,
                      item.coinSoot,
                      _name,
                    ),
              source: _source,
              date: Value(_date),
              amount: Value(
                _source == GiftSource.investment
                    ? null
                    : parseAmount(_amount.text),
              ),
              kind: Value(item?.kind),
              coinType: Value(item?.coinType),
              coinSoot: Value(item?.coinSoot),
              name: Value(item == null ? '' : _name),
              quantity: Value(
                item == null
                    ? null
                    : storedQuantity(item.kind, _quantity.text, grams: _grams),
              ),
            ),
          ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف هدیه',
      message: switch (widget.gift!.source) {
        GiftSource.bought => 'هدیه و هزینه‌ی ثبت‌شده‌اش حذف می‌شود.',
        GiftSource.investment => 'هدیه حذف می‌شود و به سرمایه برمی‌گردد.',
        GiftSource.earlier => 'آیا از حذف این هدیه مطمئن هستید؟',
      },
    );
    if (!confirmed) return;
    await _write(
      () => ref.read(giftRepositoryProvider).delete(widget.gift!.id),
    );
  }

  /// What is held, to give from; the gift being edited counts as still held.
  List<Widget> _investmentFields(BuildContext context) {
    final portfolio = portfolioAsOf(
      ref.watch(investmentsProvider).value ?? const [],
      ref.watch(investmentSalesProvider).value ?? const [],
      topUps: ref.watch(investmentTopUpsProvider).value ?? const [],
      gifts: [
        for (final g in ref.watch(giftsProvider).value ?? const <Gift>[])
          if (g.id != widget.gift?.id) g,
      ],
    );
    final held = {for (final h in portfolio.holdings) h.item: h};
    final item = _item;
    final balance = item == null ? 0.0 : held[item]?.quantity ?? 0;
    return [
      if (held.isEmpty)
        const Text('در سرمایه چیزی با مقدارِ نوشته‌شده نداری.'),
      FormField<ItemKey>(
        validator: (_) => _item == null ? 'چه دادی؟' : null,
        builder: (state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final h in held.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  h.item == _item
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: AppColors.primary,
                ),
                title: Text(
                  itemLabel(
                    h.item.kind,
                    h.item.coinType,
                    h.item.coinSoot,
                    h.name,
                  ),
                ),
                subtitle: Text(
                  'موجودی: ${quantityText(h.item.kind, h.quantity)}',
                ),
                onTap: () => setState(() {
                  _item = h.item;
                  _name = h.name;
                  // Most often one coin is given.
                  _quantity.text = h.item.kind == InvestmentKind.coin
                      ? '1'
                      : '';
                }),
              ),
            if (state.hasError)
              Text(
                state.errorText!,
                style: const TextStyle(color: AppColors.expense, fontSize: 12),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      QuantityField(
        kind: item?.kind ?? InvestmentKind.stock,
        controller: _quantity,
        label: 'چقدر دادی؟',
        required: true,
        grams: _grams,
        onUnit: item != null && isGold(item.kind)
            ? (grams) => setState(() => _grams = grams)
            : null,
        check: (stored) => item == null || stored <= balance + 1e-8
            ? null
            : 'بیشتر از موجودی است',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final investment = _source == GiftSource.investment;
    final earlier = _source == GiftSource.earlier;
    final date = _date;
    return FormPage(
      title: widget.gift == null ? 'هدیه‌ی جدید' : 'ویرایش هدیه',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.gift == null ? null : _delete,
      children: [
        if (widget.gift == null)
          SegmentedButton<GiftSource>(
            showSelectedIcon: false,
            segments: [
              for (final MapEntry(:key, :value) in _sourceNames.entries)
                ButtonSegment(value: key, label: Text(value)),
            ],
            selected: {_source},
            onSelectionChanged: (value) => _choose(value.single),
          )
        else
          Text(_sourceNames[_source]!),
        gap,
        PersonField(controller: _person, label: 'برای کی؟'),
        gap,
        TextFormField(
          controller: _what,
          decoration: InputDecoration(
            labelText: investment ? 'چی؟ (اختیاری)' : 'چی؟',
          ),
          validator: (value) => !investment && (value ?? '').trim().isEmpty
              ? 'بنویسید چی بود'
              : null,
        ),
        gap,
        if (investment)
          ..._investmentFields(context)
        else
          AmountField(
            controller: _amount,
            label: earlier ? 'مبلغ (اختیاری)' : 'مبلغ',
            validator: earlier
                ? (value) => (value ?? '').trim().isEmpty
                      ? null
                      : validateAmount(value)
                : validateAmount,
          ),
        gap,
        if (!earlier)
          DateField(label: 'تاریخ', date: date!, onTap: _pickDate)
        else
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _pickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'تاریخ (اختیاری)',
                suffixIcon: date == null
                    ? const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.primary,
                      )
                    : IconButton(
                        tooltip: 'بدون تاریخ',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _date = null),
                      ),
              ),
              child: Text(date == null ? '' : formatDate(date)),
            ),
          ),
      ],
    );
  }
}
