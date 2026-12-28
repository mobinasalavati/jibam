import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../investments/presentation/quantity_field.dart';
import '../data/claim_repository.dart';
import 'claim_messages.dart';
import 'person_field.dart';
import 'providers/claims_provider.dart';
import '../../../core/widgets/help_button.dart';

/// Money lent or borrowed, new or being changed.
class ClaimFormScreen extends ConsumerStatefulWidget {
  const ClaimFormScreen({super.key, this.existing});
  final Claim? existing;

  @override
  ConsumerState<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends ConsumerState<ClaimFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _person = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date;
  late ClaimDirection _direction;

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    _date = old?.date ?? DateTime.now();
    _direction = old?.direction ?? ClaimDirection.theyOwe;
    if (old != null) {
      _person.text = old.person;
      _amount.text = formatNumber(old.amount);
      _note.text = old.note;
    }
  }

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref
          .read(claimRepositoryProvider)
          .saveClaim(
            old: widget.existing,
            person: _person.text,
            direction: _direction,
            amount: parseAmount(_amount.text)!,
            date: _date,
            note: _note.text,
          );
      if (mounted) Navigator.of(context).pop();
    } on ClaimError catch (error) {
      if (mounted) {
        showClaimError(context, error, overpaid: 'از مبلغ تسویه‌شده کمتر است.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return FormPage(
      help: HelpTopic.claims,
      title: widget.existing == null ? 'قرض' : 'ویرایش',
      formKey: _formKey,
      onSave: _save,
      children: [
        if (widget.existing == null) ...[
          // Said from my side: what I gave is owed to me.
          SegmentedButton<ClaimDirection>(
            segments: const [
              ButtonSegment(value: ClaimDirection.theyOwe, label: Text('دادم')),
              ButtonSegment(value: ClaimDirection.iOwe, label: Text('گرفتم')),
            ],
            selected: {_direction},
            onSelectionChanged: (value) =>
                setState(() => _direction = value.single),
          ),
          gap,
        ],
        PersonField(controller: _person, label: 'اسم'),
        gap,
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          validator: validateAmount,
        ),
        gap,
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        gap,
        TextFormField(
          inputFormatters: latinDigits,
          controller: _note,
          decoration: const InputDecoration(labelText: 'توضیح (اختیاری)'),
        ),
      ],
    );
  }
}
