import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../claims/presentation/person_field.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../investments/domain/holdings.dart';
import '../../investments/domain/quantity.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/providers/investments_provider.dart';
import '../../investments/presentation/quantity_field.dart';
import '../../investments/presentation/unquantified_screen.dart';
import '../../transactions/presentation/providers/transactions_provider.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import '../domain/received_kind.dart';
import 'expense_picker_screen.dart';
import 'occasion_field.dart';
import 'providers/gifts_provider.dart';
import 'received_fields.dart';
import '../../../core/widgets/help_button.dart';

const _sourceNames = {
  GiftSource.picked: 'از تراکنش‌ها',
  GiftSource.investment: 'از سرمایه',
  // Only on gifts saved before these two could not be added any more.
  GiftSource.bought: 'تازه خریدم',
  GiftSource.earlier: 'از قبل بوده',
  GiftSource.received: 'گرفته‌ام',
};

const _newSources = [GiftSource.picked, GiftSource.investment];

/// The title a gift gets when none is typed, from what it holds.
String? _automaticTitle(Gift gift) {
  final kind = gift.kind;
  if (gift.source == GiftSource.received) {
    if (kind == null) return gift.amount == null ? null : 'پول نقد';
  } else if (gift.source != GiftSource.investment || kind == null) {
    return null;
  }
  return itemLabel(kind, gift.coinType, gift.coinSoot, gift.name);
}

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
  final _occasion = TextEditingController();
  final _coinSoot = TextEditingController();
  var _source = GiftSource.picked;
  var _received = ReceivedKind.item;
  var _goldKind = InvestmentKind.goldJewelry;
  CoinType? _coinType;
  var _toInvestments = true;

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
    _what.text = gift.title == _automaticTitle(gift) ? '' : gift.title;
    _occasion.text = gift.occasion;
    if (gift.source == GiftSource.received) {
      _received = receivedKind(gift);
      _toInvestments = gift.toInvestments;
      _coinType = gift.coinType;
      _coinSoot.text = gift.coinSoot?.toString() ?? '';
      if (_received == ReceivedKind.gold) _goldKind = gift.kind!;
    }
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
    for (final c in [
      _person,
      _what,
      _amount,
      _quantity,
      _occasion,
      _coinSoot,
    ]) {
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
        SnackBar(
          content: Text(
            _source == GiftSource.received
                ? 'این تغییر، مقدارِ فروخته یا هدیه‌داده‌شده را از موجودی '
                      'بیشتر می‌کند.'
                : 'در آن تاریخ این مقدار را نداشته‌اید.',
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_source == GiftSource.received) return _saveReceived();
    final item = _source == GiftSource.investment ? _item : null;
    final old = widget.gift;
    final typed = _what.text.trim();
    final expense = _source == GiftSource.picked ? _expense : null;
    final categories = {
      for (final c
          in ref.read(allCategoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    // A saved picked gift with nothing newly chosen still has its expense,
    // unless the user has deleted that; then it keeps its title.
    final linked =
        expense ??
        (_source != GiftSource.picked || old == null
            ? null
            : (ref.read(allTransactionsProvider).value ??
                      const <TransactionEntry>[])
                  .where((e) => e.giftId == old.id)
                  .firstOrNull);
    await _write(
      () => ref
          .read(giftRepositoryProvider)
          .save(
            GiftsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              person: _person.text.trim(),
              // What came from the investments or an expense names itself.
              occasion: Value(_occasion.text.trim()),
              toInvestments: const Value(false),
              title: typed.isNotEmpty
                  ? typed
                  : linked != null
                  ? expenseTitle(linked, categories)
                  : item != null
                  ? itemLabel(item.kind, item.coinType, item.coinSoot, _name)
                  : old!.title,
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

  /// Writes only what the chosen kind holds, whatever was typed before it.
  Future<void> _saveReceived() async {
    final old = widget.gift;
    final typed = _what.text.trim();
    final kind = switch (_received) {
      ReceivedKind.coin => InvestmentKind.coin,
      ReceivedKind.gold => _goldKind,
      ReceivedKind.item || ReceivedKind.cash => null,
    };
    final coinType = _received == ReceivedKind.coin ? _coinType : null;
    final soot = coinType == CoinType.parsian
        ? wholeQuantity(parseQuantity(_coinSoot.text)!)!.toInt()
        : null;
    await _write(
      () => ref
          .read(giftRepositoryProvider)
          .save(
            GiftsCompanion.insert(
              id: old == null ? const Value.absent() : Value(old.id),
              person: _person.text.trim(),
              title: typed.isNotEmpty
                  ? typed
                  : kind == null
                  ? 'پول نقد'
                  : itemLabel(kind, coinType, soot, ''),
              source: GiftSource.received,
              date: Value(_date),
              amount: Value(
                _received == ReceivedKind.item
                    ? null
                    : parseAmount(_amount.text),
              ),
              kind: Value(kind),
              coinType: Value(coinType),
              coinSoot: Value(soot),
              name: const Value(''),
              quantity: Value(
                kind == null
                    ? null
                    : storedQuantity(kind, _quantity.text, grams: _grams),
              ),
              occasion: Value(_occasion.text.trim()),
              toInvestments: Value(kind != null && _toInvestments),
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
        GiftSource.picked => 'هدیه حذف می‌شود و خریدش در تراکنش‌ها می‌ماند.',
        GiftSource.received =>
          receivedKind(widget.gift!) == ReceivedKind.cash
              ? 'هدیه و درآمدش حذف می‌شود.'
              : widget.gift!.toInvestments
              ? 'هدیه حذف می‌شود و از سرمایه کم می‌شود.'
              : 'هدیه حذف می‌شود.',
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
                  color: context.palette.primary,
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
                leading: Icon(
                  Icons.edit_outlined,
                  color: context.palette.textMuted,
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
                style: TextStyle(color: context.palette.expense, fontSize: 12),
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
            suffixIcon: Icon(
              Icons.receipt_long_outlined,
              color: context.palette.primary,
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

  /// The switch between the two directions, and for a new gift where a given
  /// one comes from or what a received one is.
  List<Widget> _choices() {
    final received = _source == GiftSource.received;
    if (widget.gift != null) {
      return [
        Text(
          received
              ? '${_sourceNames[_source]} · ${receivedKindNames[_received]}'
              : _sourceNames[_source]!,
        ),
      ];
    }
    return [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('می‌دهم')),
          ButtonSegment(value: true, label: Text('گرفته‌ام')),
        ],
        selected: {received},
        onSelectionChanged: (value) => setState(() {
          _source = value.single ? GiftSource.received : GiftSource.picked;
          _quantity.clear();
          _grams = true;
        }),
      ),
      if (!received) ...[
        const SizedBox(height: 8),
        SegmentedButton<GiftSource>(
          showSelectedIcon: false,
          segments: [
            for (final source in _newSources)
              ButtonSegment(value: source, label: Text(_sourceNames[source]!)),
          ],
          selected: {_source},
          onSelectionChanged: (value) => setState(() => _source = value.single),
        ),
      ],
    ];
  }

  /// Where a given gift comes from, with what it is and when.
  List<Widget> _givenFields(BuildContext context) {
    const gap = SizedBox(height: 16);
    final picked = _source == GiftSource.picked;
    final investment = _source == GiftSource.investment;
    final earlier = _source == GiftSource.earlier;
    return [
      TextFormField(
        inputFormatters: latinDigits,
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
              ? (value) =>
                    (value ?? '').trim().isEmpty ? null : validateAmount(value)
              : validateAmount,
        ),
    ];
  }

  Widget _dateField() {
    final date = _date;
    if (_source != GiftSource.earlier) {
      return DateField(label: 'تاریخ', date: date!, onTap: _pickDate);
    }
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _pickDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'تاریخ (اختیاری)',
          suffixIcon: date == null
              ? Icon(
                  Icons.calendar_today_outlined,
                  color: context.palette.primary,
                )
              : IconButton(
                  tooltip: 'بدون تاریخ',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _date = null),
                ),
        ),
        child: Text(date == null ? '' : formatDate(date)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final received = _source == GiftSource.received;
    return FormPage(
      help: HelpTopic.giftForm,
      title: widget.gift == null ? 'هدیه‌ی جدید' : 'ویرایش هدیه',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.gift == null ? null : _delete,
      children: [
        ..._choices(),
        gap,
        PersonField(
          controller: _person,
          label: received ? 'از کی؟' : 'برای کی؟',
        ),
        gap,
        if (received) ...[
          if (widget.gift == null) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final kind in ReceivedKind.values)
                  ChoiceChip(
                    label: Text(receivedKindNames[kind]!),
                    selected: kind == _received,
                    onSelected: (_) => setState(() {
                      _received = kind;
                      _quantity.clear();
                      _grams = true;
                    }),
                  ),
              ],
            ),
            gap,
          ],
          ReceivedFields(
            kind: _received,
            what: _what,
            amount: _amount,
            quantity: _quantity,
            coinType: _coinType,
            onCoinType: (value) => setState(() => _coinType = value),
            coinSoot: _coinSoot,
            goldKind: _goldKind,
            onGoldKind: (value) => setState(() => _goldKind = value),
            grams: _grams,
            onGrams: (value) => setState(() => _grams = value),
            toInvestments: _toInvestments,
            onToInvestments: (value) => setState(() => _toInvestments = value),
          ),
        ] else
          ..._givenFields(context),
        gap,
        OccasionField(controller: _occasion),
        // A picked gift takes its day from the expense.
        if (_source != GiftSource.picked) ...[gap, _dateField()],
      ],
    );
  }
}
