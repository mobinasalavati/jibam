import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../debts/domain/debt_math.dart';
import '../../recurring/domain/recurring_schedule.dart';
import '../../recurring/presentation/providers/recurring_provider.dart';

/// A yes or no before something that is hard to notice afterwards.
Future<bool> askToGo(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;

/// What a [DueDialog] did; it closes with nothing when it did nothing.
enum DueOutcome { paid, skipped }

const skipLabel = 'این بار نه / قبلاً ثبت کرده‌ام';

/// Confirms one recurring cost: its amount and day, or that it is not wanted.
class DueDialog extends ConsumerStatefulWidget {
  const DueDialog(this.due, {super.key, required this.title, required this.now});
  final UnpaidDue due;
  final String title;
  final DateTime now;

  @override
  ConsumerState<DueDialog> createState() => _DueDialogState();
}

class _DueDialogState extends ConsumerState<DueDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: formatNumber(widget.due.amount),
  );

  /// A late one counts on its own day, so that it stays in its own month.
  late DateTime _date = daysUntil(widget.due.day, widget.now) < 0
      ? widget.due.day
      : widget.now;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  bool _paying = false;

  Future<void> _pay() async {
    // A second tap would close the page under the dialog as well.
    if (_paying || !_formKey.currentState!.validate()) return;
    _paying = true;
    final navigator = Navigator.of(context);
    final paid = await ref
        .read(recurringRepositoryProvider)
        .pay(
          widget.due.rule.id,
          widget.due.day,
          amount: parseAmount(_amount.text),
          date: _date,
        );
    if (mounted) navigator.pop(paid ? DueOutcome.paid : null);
  }

  Future<void> _skip() async {
    final navigator = Navigator.of(context);
    final repository = ref.read(recurringRepositoryProvider);
    final sure = await askToGo(
      context,
      title: skipLabel,
      message:
          'این نوبت (${formatJalaliDate(widget.due.day)}) بدون ثبت هزینه '
          'کنار گذاشته می‌شود.',
      action: 'کنار بگذار',
    );
    if (!sure) return;
    await repository.skip(widget.due.rule.id, widget.due.day);
    if (mounted) navigator.pop(DueOutcome.skipped);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),
                AmountField(
                  controller: _amount,
                  label: 'مبلغ',
                  validator: (value) => (parseAmount(value ?? '') ?? 0) > 0
                      ? null
                      : 'مبلغ را وارد کنید',
                ),
                const SizedBox(height: 14),
                DateField(
                  label: 'تاریخ پرداخت',
                  date: _date,
                  onTap: _pickDate,
                ),
                const SizedBox(height: 6),
                TextButton(onPressed: _skip, child: const Text(skipLabel)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(onPressed: _pay, child: const Text('پرداخت کردم')),
      ],
    );
  }
}
