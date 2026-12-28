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
import '../../categories/presentation/providers/categories_provider.dart';
import '../../investments/domain/holdings.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/providers/investments_provider.dart';
import '../../investments/presentation/quantity_field.dart';
import '../../investments/presentation/unquantified_screen.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import 'expense_picker_screen.dart';
import 'providers/gifts_provider.dart';

const _sourceNames = {
  GiftSource.picked: 'از تراکنش‌ها',
  GiftSource.investment: 'از سرمایه',
  // Only on gifts saved before these two could not be added any more.
  GiftSource.bought: 'تازه خریدم',
  GiftSource.earlier: 'از قبل بوده',
  GiftSource.received: 'گرفته‌ام',
};

const _newSources = [GiftSource.picked, GiftSource.investment];

/// What a tap on [entry], the expense of the gift with [id], opens: the gift,
/// or the expense itself when it was only picked for the gift.
class GiftLink extends ConsumerWidget {
  const GiftLink(this.id, this.entry, {super.key});
  final int id;
  final TransactionEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gift = ref
        .watch(giftsProvider)
        .value
        ?.where((g) => g.id == id)
        .firstOrNull;
    return switch (gift?.source) {
      null => Scaffold(appBar: AppBar()),
      GiftSource.picked => TransactionFormScreen(entry: entry),
      _ => GiftFormScreen(gift: gift),
    };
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
  var _source = GiftSource.picked;

  /// Chosen here; a saved picked gift otherwise keeps its own.
  TransactionEntry? _expense;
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
    final expense = _source == GiftSource.picked ? _expense : null;
    final categories = {
      for (final c
          in ref.read(allCategoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    await _write(
      () => ref
          .read(giftRepositoryProvider)
          .save(
            GiftsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              person: _person.text.trim(),
              // What came from the investments or an expense names itself.
              title: typed.isNotEmpty
                  ? typed
                  : expense != null
                  ? expenseTitle(expense, categories)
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
            expenseId: expense?.id,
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
        GiftSource.picked =>
          'هدیه حذف می‌شود و خریدش در تراکنش‌ها می‌ماند.',
        GiftSource.received => 'هدیه حذف می‌شود.',
      },
    );
    if (!confirmed) return;
    await _write(
      () => ref.read(giftRepositoryProvider).delete(widget.gift!.id),
    );
  }

  /// What is held, to give from; the gift being edited counts as still held.
  List<Widget> _investmentFields(BuildContext context) {
    final purchases = ref.watch(investmentsProvider).value ?? const [];
    final portfolio = portfolioAsOf(
      purchases,
      ref.watch(investmentSalesProvider).value ?? const [],
      topUps: ref.watch(investmentTopUpsProvider).value ?? const [],
      gifts: [
        for (final g in ref.watch(giftsProvider).value ?? const <Gift>[])
          if (g.id != widget.gift?.id) g,
      ],
    );
    final held = {for (final h in portfolio.holdings) h.item: h};
    // Bought without saying how much, so there is nothing to give yet.
    final blocked = <ItemKey, List<Investment>>{};
    for (final p in purchases) {
      if (p.quantity != null) continue;
      final key = itemKey(p.kind, p.coinType, p.coinSoot, p.name);
      if (held.containsKey(key)) continue;
      blocked.putIfAbsent(key, () => []).add(p);
    }
    final item = _item;
    final balance = item == null ? 0.0 : held[item]?.quantity ?? 0;
    return [
      if (held.isEmpty && blocked.isEmpty)
        const Text('در سرمایه چیزی برای دادن ثبت نشده است.'),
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
            for (final MapEntry(:key, :value) in blocked.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.textMuted,
                ),
                title: Text(
                  itemLabel(
                    key.kind,
                    key.coinType,
                    key.coinSoot,
                    value.first.name,
                  ),
                ),
                subtitle: const Text('اول مقدارش را بنویس'),
                onTap: () => completePurchases(context, value),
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

  /// The expense that is this gift.
  Widget _expenseField(BuildContext context) {
    final id = widget.gift?.id;
    // Watched here so that the title is at hand on save.
    final categories = {
      for (final c
          in ref.watch(allCategoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    final all =
        ref.watch(allTransactionsProvider).value ?? const <TransactionEntry>[];
    final expense =
        _expense ??
        (id == null ? null : all.where((e) => e.giftId == id).firstOrNull);
    return FormField<int>(
      validator: (_) =>
          widget.gift == null && _expense == null ? 'خریدش را انتخاب کن' : null,
      builder: (state) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final picked = await Navigator.of(context).push<TransactionEntry>(
            MaterialPageRoute(builder: (_) => ExpensePickerScreen(giftId: id)),
          );
          if (picked != null && mounted) setState(() => _expense = picked);
        },
        child: InputDecorator(
          isEmpty: expense == null,
          decoration: InputDecoration(
            labelText: 'کدام خرید؟',
            errorText: state.errorText,
            suffixIcon: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.primary,
            ),
          ),
          child: expense == null
              ? null
              : Text(
                  '${expenseTitle(expense, categories)} · '
                  '${formatToman(expense.amount)}',
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final picked = _source == GiftSource.picked;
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
              for (final source in _newSources)
                ButtonSegment(
                  value: source,
                  label: Text(_sourceNames[source]!),
                ),
            ],
            selected: {_source},
            onSelectionChanged: (value) =>
                setState(() => _source = value.single),
          )
        else
          Text(_sourceNames[_source]!),
        gap,
        PersonField(controller: _person, label: 'برای کی؟'),
        gap,
        TextFormField(
          controller: _what,
          decoration: InputDecoration(
            labelText: investment || picked ? 'چی؟ (اختیاری)' : 'چی؟',
          ),
          validator: (value) =>
              !investment && !picked && (value ?? '').trim().isEmpty
              ? 'بنویسید چی بود'
              : null,
        ),
        gap,
        if (picked)
          _expenseField(context)
        else if (investment)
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
        if (!picked) gap,
        if (picked)
          const SizedBox.shrink()
        else if (!earlier)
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
