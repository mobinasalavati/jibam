import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../data/debt_check.dart';
import '../domain/debt_math.dart';
import '../domain/installment_plan.dart';
import '../../investments/presentation/quantity_field.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import 'credit_service_screen.dart';
import 'credit_service_form_screen.dart';
import 'debt_messages.dart';
import 'installment_rows.dart';
import 'providers/debts_provider.dart';
import 'schedule_fields.dart';
import '../../../core/widgets/help_button.dart';

/// Something bought in installments that is not an investment.
class PurchaseDebtFormScreen extends ConsumerStatefulWidget {
  const PurchaseDebtFormScreen({super.key, this.existing});
  final DebtState? existing;

  @override
  ConsumerState<PurchaseDebtFormScreen> createState() =>
      _PurchaseDebtFormScreenState();
}

class _PurchaseDebtFormScreenState
    extends ConsumerState<PurchaseDebtFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _total = TextEditingController();
  final _paid = TextEditingController();
  final _monthly = TextEditingController();
  DateTime? _due;
  late DateTime _date;

  /// Null until the user touches the switch.
  bool? _asExpense;

  /// The amount differs from month to month. Decided when the purchase is new:
  /// payments already made could not be told apart afterwards.
  bool _varies = false;

  /// A new purchase through a credit service; the service is chosen next.
  bool _byService = false;
  final _rows = <InstallmentRow>[];

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    _date = old?.date ?? DateTime.now();
    if (old != null) _fill(old);
    // Added last: the switch's default depends on this field.
    _paid.addListener(() => setState(() {}));
  }

  void _addRow(InstallmentRow row) {
    // For the sum under the rows.
    row.amount.addListener(() => setState(() {}));
    _rows.add(row);
  }

  void _fill(DebtState old) {
    _name.text = old.name;
    if (old.debt.installments case final text?) {
      _varies = true;
      for (final i in decodePlan(text)) {
        _addRow(InstallmentRow(date: i.date, amount: i.amount));
      }
      return;
    }
    _total.text = formatNumber(old.total);
    if (old.debt.paidBefore > 0) {
      _paid.text = formatNumber(old.debt.paidBefore);
    }
    final monthly = old.debt.monthly;
    if (monthly != null) {
      _monthly.text = formatNumber(monthly);
      _due = old.formDue;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _total,
      _paid,
      _monthly,
      for (final row in _rows) row.amount,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Money paid today is most likely not in the expenses yet.
  bool get _recordExpense {
    final now = DateTime.now();
    return _asExpense ??
        (_date.year == now.year &&
            _date.month == now.month &&
            _date.day == now.day);
  }

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref
          .read(debtRepositoryProvider)
          .savePurchase(
            old: widget.existing?.debt,
            name: _name.text.trim(),
            total: _varies ? 0 : parseAmount(_total.text)!,
            date: _date,
            paidBefore: _varies ? 0 : parseAmount(_paid.text) ?? 0,
            schedule: _varies ? null : scheduleOf(_monthly, _due),
            recordPaidAsExpense:
                !_varies && widget.existing == null && _recordExpense,
            plan: _varies ? planOf(_rows) : null,
          );
      if (mounted) Navigator.of(context).pop();
    } on DebtError catch (error) {
      if (mounted) showDebtError(context, error);
    }
  }

  Widget _kind() => SegmentedButton<bool>(
    segments: const [
      ButtonSegment(value: false, label: Text('معمولی')),
      ButtonSegment(value: true, label: Text('سرویس جدید')),
    ],
    selected: {_byService},
    showSelectedIcon: false,
    onSelectionChanged: (value) => setState(() => _byService = value.single),
  );

  /// The services to buy through. A service's page takes this page's place,
  /// and the purchase is made from there.
  Widget _services() {
    final services =
        ref.watch(creditServicesProvider).value ?? const <CreditService>[];
    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => screen));
    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      child: AppScaffold(
      appBar: AppBar(
        title: const Text('خرید قسطی'),
        actions: const [HelpButton(HelpTopic.purchaseForm)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _kind(),
          for (final service in services) ...[
            const SizedBox(height: 10),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                title: Text(service.name),
                subtitle: Builder(
                  builder: (context) => Text(
                    'اعتبار کل '
                    '${maskable(context, formatNumber(service.creditLimit))}',
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'ویرایش',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      open(CreditServiceFormScreen(existing: service)),
                ),
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => CreditServiceScreen(service.id),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextButton.icon(
            icon: const Icon(Icons.add_card_outlined),
            label: const Text('تعریف سرویس تازه'),
            onPressed: () => open(const CreditServiceFormScreen()),
          ),
        ],
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    if (_byService) return _services();
    return FormPage(
      help: HelpTopic.purchaseForm,
      title: widget.existing == null ? 'خرید قسطی' : 'ویرایش خرید قسطی',
      formKey: _formKey,
      onSave: _save,
      children: [
        if (widget.existing == null) ...[_kind(), gap],
        TextFormField(
          inputFormatters: latinDigits,
          controller: _name,
          decoration: const InputDecoration(labelText: 'چه خریدی؟'),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? 'اسم را بنویسید' : null,
        ),
        if (widget.existing == null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('مبلغ هر ماه فرق دارد'),
            value: _varies,
            onChanged: (value) => setState(() {
              _varies = value;
              if (value && _rows.isEmpty) {
                for (var i = 0; i < 3; i++) {
                  _addRow(InstallmentRow());
                }
              }
            }),
          ),
        gap,
        if (_varies)
          InstallmentRows(rows: _rows, onAdd: _addRow)
        else
          ..._fixed(gap),
      ],
    );
  }

  /// The fields of a purchase with one price and equal installments.
  List<Widget> _fixed(Widget gap) => [
    AmountField(
      controller: _total,
      label: 'قیمت کامل',
      validator: validateAmount,
    ),
    gap,
    DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
    gap,
    AmountField(
      controller: _paid,
      label: 'تا الان چقدر داده‌ام (اختیاری)',
      validator: validatePaid,
      helperText: paidHelper(widget.existing),
    ),
    if (widget.existing == null && (parseAmount(_paid.text) ?? 0) > 0)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('در هزینه ثبت شود'),
        value: _recordExpense,
        onChanged: (value) => setState(() => _asExpense = value),
      ),
    gap,
    ScheduleFields(
      amount: _monthly,
      date: _due,
      onDate: (date) => setState(() => _due = date),
    ),
    const SizedBox(height: 8),
    const Text(paidOnlyHint, style: TextStyle(fontSize: 12)),
  ];
}
