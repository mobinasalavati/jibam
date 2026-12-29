import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../domain/debt_math.dart';
import '../domain/installment_plan.dart';

/// One installment being typed.
class InstallmentRow {
  InstallmentRow({this.date, int? amount})
    : picked = date != null,
      amount = TextEditingController(
        text: amount == null ? '' : formatNumber(amount),
      );
  final TextEditingController amount;
  DateTime? date;

  /// Chosen by the user or saved before, so an earlier row does not move it.
  bool picked;
}

/// What the rows add up to, and the installments among them.
List<Installment> planOf(List<InstallmentRow> rows) => [
  for (final row in rows)
    if (parseAmount(row.amount.text) case final amount?
        when amount > 0 && row.date != null)
      (date: row.date!, amount: amount),
];

/// The dated amounts of a purchase that differ from month to month. A row with
/// no amount is not an installment.
class InstallmentRows extends StatefulWidget {
  const InstallmentRows({super.key, required this.rows, required this.onAdd});

  /// Removed from here.
  final List<InstallmentRow> rows;
  final ValueChanged<InstallmentRow> onAdd;

  @override
  State<InstallmentRows> createState() => _InstallmentRowsState();
}

class _InstallmentRowsState extends State<InstallmentRows> {
  List<InstallmentRow> get _rows => widget.rows;

  Future<void> _pick(int index) async {
    final picked = await pickJalaliDate(
      context,
      _rows[index].date ?? DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _rows[index]
        ..date = picked
        ..picked = true;
      for (var i = index + 1; i < _rows.length; i++) {
        if (!_rows[i].picked) _rows[i].date = dueDate(picked, i - index);
      }
    });
  }

  void _add() {
    final last = _rows.lastOrNull?.date;
    setState(
      () => widget.onAdd(
        InstallmentRow()..date = last == null ? null : dueDate(last, 1),
      ),
    );
  }

  void _remove(int index) {
    final row = _rows[index];
    setState(() => _rows.removeAt(index));
    // Its field lets go of it after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.amount.dispose());
  }

  bool get _empty => _rows.every((r) => r.amount.text.trim().isEmpty);

  @override
  Widget build(BuildContext context) {
    final total = _rows.fold(
      0,
      (sum, r) => sum + (parseAmount(r.amount.text) ?? 0),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in _rows.indexed)
          Padding(
            key: ObjectKey(row),
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AmountField(
                  controller: row.amount,
                  label: 'مبلغ قسط ${index + 1}',
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return index == 0 && _empty
                          ? 'دست‌کم یک قسط را بنویسید'
                          : null;
                    }
                    final amount = parseAmount(value!);
                    return amount == null || amount <= 0
                        ? 'مبلغ باید بزرگتر از صفر باشد'
                        : null;
                  },
                ),
                const SizedBox(height: 8),
                FormField<DateTime>(
                  validator: (_) =>
                      row.date == null && row.amount.text.trim().isNotEmpty
                      ? 'تاریخ را انتخاب کنید'
                      : null,
                  builder: (field) => InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _pick(index),
                    child: InputDecorator(
                      isEmpty: row.date == null,
                      decoration: InputDecoration(
                        labelText: 'تاریخ قسط ${index + 1}',
                        errorText: field.errorText,
                        suffixIcon: _rows.length == 1
                            ? Icon(
                                Icons.calendar_today_outlined,
                                color: context.palette.primary,
                              )
                            : IconButton(
                                tooltip: 'حذف این قسط',
                                icon: const Icon(Icons.close),
                                onPressed: () => _remove(index),
                              ),
                      ),
                      child: row.date == null
                          ? null
                          : Text(formatDate(row.date!)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('قسط بعدی'),
          ),
        ),
        Text(
          'جمع: ${formatToman(total)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
