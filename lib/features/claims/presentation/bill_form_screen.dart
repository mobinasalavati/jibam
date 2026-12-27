import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../investments/presentation/quantity_field.dart';
import '../data/claim_repository.dart';
import '../domain/claim_math.dart';
import 'claim_messages.dart';
import 'person_field.dart';
import 'providers/claims_provider.dart';

/// One friend of a bill. [typed] is set once the user writes their share.
class _Friend {
  final name = TextEditingController();
  final share = TextEditingController();
  final focus = FocusNode();
  bool typed = false;

  void dispose() {
    name.dispose();
    share.dispose();
    focus.dispose();
  }
}

/// A bill one person paid for several: mine, or a friend's.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key});

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  static const _tooMuch = 'سهم دیگران از مبلغ کل بیشتر است.';

  final _formKey = GlobalKey<FormState>();
  final _total = TextEditingController();
  final _note = TextEditingController();
  final _payer = TextEditingController();
  final _myShare = TextEditingController();
  final _friends = <_Friend>[];
  bool _iPaid = true;
  int? _categoryId;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    for (final c in [_total, _note, _payer, _myShare]) {
      c.dispose();
    }
    for (final friend in _friends) {
      friend.dispose();
    }
    super.dispose();
  }

  ({List<int> friends, int mine}) get _split => splitBill(
    parseAmount(_total.text) ?? 0,
    [
      for (final f in _friends)
        f.typed ? parseAmount(f.share.text) ?? 0 : null,
    ],
  );

  /// Writes the automatic shares, except in the field being typed in.
  void _refill({bool all = false}) {
    final shares = _split.friends;
    for (final (i, friend) in _friends.indexed) {
      if (friend.typed || (!all && friend.focus.hasFocus)) continue;
      friend.share.text = formatNumber(shares[i]);
    }
    setState(() {});
  }

  void _add() {
    final friend = _Friend();
    friend.focus.addListener(() {
      if (!friend.focus.hasFocus && mounted) _refill();
    });
    _friends.add(friend);
    _refill();
  }

  void _remove(_Friend friend) {
    _friends.remove(friend);
    _refill();
    // Its fields are still mounted until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => friend.dispose());
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    if (_iPaid) _refill(all: true);
    if (!_formKey.currentState!.validate()) return;
    if (_iPaid && _friends.isEmpty) return _say('دست‌کم یک دوست اضافه کن.');
    if (_iPaid && _split.mine < 0) return _say(_tooMuch);
    final repository = ref.read(claimRepositoryProvider);
    try {
      if (_iPaid) {
        await repository.addBill(
          total: parseAmount(_total.text)!,
          note: _note.text,
          categoryId: _categoryId!,
          date: _date,
          friends: [
            for (final f in _friends)
              (person: f.name.text, share: parseAmount(f.share.text) ?? 0),
          ],
        );
      } else {
        await repository.addFriendBill(
          person: _payer.text,
          myShare: parseAmount(_myShare.text)!,
          note: _note.text,
          categoryId: _categoryId!,
          date: _date,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on ClaimError catch (error) {
      if (mounted) showClaimError(context, error, overpaid: _tooMuch);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final categories = ref.watch(expenseCategoriesProvider);
    final note = TextFormField(
      controller: _note,
      decoration: const InputDecoration(labelText: 'چه خریدی؟ (اختیاری)'),
    );
    final category = labeledDropdownField<Category>(
      asyncItems: categories,
      idOf: (c) => c.id,
      labelOf: (c) => c.name,
      label: 'دسته',
      value: _categoryId,
      onChanged: (value) => setState(() => _categoryId = value),
      validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
      loadErrorText: 'خطا در بارگذاری دسته‌ها',
    );
    final date = DateField(label: 'تاریخ', date: _date, onTap: _pickDate);
    final mine = _split.mine;
    return FormPage(
      title: 'دنگی',
      formKey: _formKey,
      onSave: _save,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('خودم کشیدم')),
            ButtonSegment(value: false, label: Text('دوستم کشید')),
          ],
          selected: {_iPaid},
          onSelectionChanged: (value) => setState(() => _iPaid = value.single),
        ),
        gap,
        if (_iPaid) ...[
          AmountField(
            key: const ValueKey('total'),
            controller: _total,
            label: 'مبلغ کل',
            validator: validateAmount,
            onChanged: (_) => _refill(),
          ),
          gap,
          note,
          gap,
          category,
          gap,
          date,
          for (final friend in _friends) ...[
            const Divider(height: 24),
            Row(
              key: ObjectKey(friend),
              children: [
                Expanded(
                  child: PersonField(
                    controller: friend.name,
                    label: 'اسم دوست',
                  ),
                ),
                IconButton(
                  tooltip: 'برداشتن دوست',
                  icon: const Icon(Icons.close),
                  onPressed: () => _remove(friend),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AmountField(
              key: ObjectKey(friend.share),
              controller: friend.share,
              focusNode: friend.focus,
              label: 'سهم او',
              validator: (value) {
                if ((value ?? '').isEmpty) return null;
                final share = parseAmount(value!);
                if (share == null) return 'عدد معتبر وارد کنید';
                return share < 0 ? 'سهم نمی‌تواند منفی باشد' : null;
              },
              onChanged: (value) {
                friend.typed = value.isNotEmpty;
                _refill();
              },
            ),
          ],
          gap,
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.person_add_alt_outlined),
            label: const Text('افزودن دوست'),
          ),
          const SizedBox(height: 12),
          Text(
            'سهم من: ${formatToman(mine)}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ] else ...[
          PersonField(
            key: const ValueKey('payer'),
            controller: _payer,
            label: 'اسم دوست',
          ),
          gap,
          AmountField(
            controller: _myShare,
            label: 'سهم من',
            validator: validateAmount,
          ),
          gap,
          note,
          gap,
          category,
          gap,
          date,
        ],
      ],
    );
  }
}
