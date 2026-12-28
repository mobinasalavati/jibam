import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../investments/presentation/quantity_field.dart';
import '../data/claim_repository.dart';
import '../domain/claim_math.dart';
import 'claim_messages.dart';
import 'providers/claims_provider.dart';
import '../../../core/widgets/help_button.dart';

/// What I got back, or paid back: all of it or a part.
class SettleFormScreen extends ConsumerStatefulWidget {
  const SettleFormScreen(this.state, {super.key});
  final ClaimState state;

  @override
  ConsumerState<SettleFormScreen> createState() => _SettleFormScreenState();
}

class _SettleFormScreenState extends ConsumerState<SettleFormScreen> {
  static const _tooMuch = 'از مانده بیشتر است.';

  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: formatNumber(widget.state.remaining),
  );
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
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
          .settle(
            widget.state.claim.id,
            amount: parseAmount(_amount.text)!,
            date: _date,
          );
      if (mounted) Navigator.of(context).pop();
    } on ClaimError catch (error) {
      if (mounted) showClaimError(context, error, overpaid: _tooMuch);
    }
  }

  @override
  Widget build(BuildContext context) {
    final claim = widget.state.claim;
    final mine = claim.direction == ClaimDirection.theyOwe;
    return FormPage(
      help: HelpTopic.claims,
      title: mine ? 'گرفتم از ${claim.person}' : 'دادم به ${claim.person}',
      formKey: _formKey,
      onSave: _save,
      children: [
        AmountField(
          controller: _amount,
          label: 'مبلغ',
          validator: (value) =>
              validateAmount(value) ??
              (parseAmount(value!)! > widget.state.remaining ? _tooMuch : null),
        ),
        const SizedBox(height: 16),
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
      ],
    );
  }
}
