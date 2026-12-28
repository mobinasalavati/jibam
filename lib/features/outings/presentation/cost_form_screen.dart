import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../investments/presentation/quantity_field.dart';
import '../data/outing_repository.dart';
import '../domain/outing_math.dart';
import 'outing_messages.dart';
import 'outing_view.dart';
import 'providers/outings_provider.dart';
import '../../../core/widgets/help_button.dart';

/// One person's part in the cost. [typed] is set once the share is written.
class _Share {
  final text = TextEditingController();
  final focus = FocusNode();
  bool takes = true;
  bool typed = false;
}

/// A cost of an outing: who paid, how much, and who it was for.
class CostFormScreen extends ConsumerStatefulWidget {
  const CostFormScreen(this.view, {super.key, this.index});
  final OutingView view;

  /// Which of the view's costs is edited; null for a new one.
  final int? index;

  @override
  ConsumerState<CostFormScreen> createState() => _CostFormScreenState();
}

class _CostFormScreenState extends ConsumerState<CostFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late final _shares = [for (final _ in widget.view.people) _Share()];
  late int _payer = widget.view.people.indexWhere((p) => p.isMe);
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.index case final index?) {
      final cost = widget.view.toDraft().costs[index];
      _payer = cost.payer;
      _amount.text = formatNumber(cost.amount);
      _note.text = cost.note;
      for (final (i, share) in _shares.indexed) {
        share.takes = cost.shares.containsKey(i);
        if (cost.shares[i] case final typed?) {
          share.typed = true;
          share.text.text = formatNumber(typed);
        }
      }
    }
    for (final share in _shares) {
      share.focus.addListener(() {
        if (!share.focus.hasFocus && mounted) _refill();
      });
    }
    _write(all: true);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    for (final share in _shares) {
      share.text.dispose();
      share.focus.dispose();
    }
    super.dispose();
  }

  CostSplit get _split => CostSplit(
    payer: _payer,
    amount: parseAmount(_amount.text) ?? 0,
    shares: {
      for (final (i, share) in _shares.indexed)
        if (share.takes)
          i: share.typed ? parseAmount(share.text.text) ?? 0 : null,
    },
  );

  Map<int, int>? _divide() =>
      costShares([for (var i = 0; i < _shares.length; i++) i], _split);

  /// Writes the automatic shares, except in the field being typed in.
  void _write({bool all = false}) {
    final shares = _divide();
    for (final (i, share) in _shares.indexed) {
      if (share.typed || (!all && share.focus.hasFocus)) continue;
      final value = shares?[i];
      share.text.text = value == null ? '' : formatNumber(value);
    }
  }

  void _refill() => setState(_write);

  Future<void> _store(List<CostDraft> costs) async {
    _saving = true;
    final draft = widget.view.toDraft();
    final navigator = Navigator.of(context);
    try {
      await ref
          .read(outingRepositoryProvider)
          .save(
            OutingDraft(
              title: draft.title,
              date: draft.date,
              categoryId: draft.categoryId,
              people: draft.people,
              costs: costs,
            ),
            id: widget.view.outing.id,
          );
      if (mounted) navigator.pop();
    } on OutingError catch (error) {
      _saving = false;
      if (mounted) showOutingError(context, error);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    _write(all: true);
    if (!_formKey.currentState!.validate()) return;
    if (!_shares.any((s) => s.takes)) {
      return say(context, 'دست‌کم یک نفر را انتخاب کن.');
    }
    if (_divide() == null) return say(context, 'سهم‌ها با مبلغ جور نیست.');
    final cost = CostDraft(
      payer: _payer,
      amount: parseAmount(_amount.text)!,
      note: _note.text,
      shares: _split.shares,
    );
    final costs = [...widget.view.toDraft().costs];
    if (widget.index case final index?) {
      costs[index] = cost;
    } else {
      costs.add(cost);
    }
    await _store(costs);
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف خرج',
      message: 'این خرج از دورهمی حذف می‌شود.',
    );
    if (!confirmed || !mounted || _saving) return;
    await _store([...widget.view.toDraft().costs]..removeAt(widget.index!));
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return FormPage(
      help: HelpTopic.outing,
      title: widget.index == null ? 'خرج تازه' : 'ویرایش خرج',
      formKey: _formKey,
      onSave: _save,
      onDelete: widget.index == null ? null : _delete,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _payer,
          decoration: const InputDecoration(labelText: 'کی داد؟'),
          items: [
            for (final (i, person) in widget.view.people.indexed)
              DropdownMenuItem(value: i, child: Text(person.name)),
          ],
          onChanged: (value) {
            _payer = value!;
            _refill();
          },
        ),
        gap,
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          validator: validateAmount,
          onChanged: (_) => _refill(),
        ),
        gap,
        TextFormField(
          inputFormatters: latinDigits,
          controller: _note,
          decoration: const InputDecoration(labelText: 'برای چه؟ (اختیاری)'),
        ),
        gap,
        const Text('برای کی‌ها؟'),
        for (final (i, person) in widget.view.people.indexed) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(person.name),
            value: _shares[i].takes,
            onChanged: (value) {
              final share = _shares[i];
              share.takes = value!;
              share.typed = false;
              _refill();
            },
          ),
          if (_shares[i].takes)
            AmountField(
              key: ObjectKey(_shares[i]),
              controller: _shares[i].text,
              focusNode: _shares[i].focus,
              label: 'سهم ${person.name}',
              validator: (value) {
                if ((value ?? '').isEmpty) return null;
                final share = parseAmount(value!);
                if (share == null) return 'عدد معتبر وارد کنید';
                return share < 0 ? 'سهم نمی‌تواند منفی باشد' : null;
              },
              onChanged: (value) {
                _shares[i].typed = value.isNotEmpty;
                _refill();
              },
            ),
        ],
      ],
    );
  }
}
