import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/time/now_provider.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/help_button.dart';
import '../../../core/widgets/hidden_amounts.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../../core/widgets/state_views.dart';
import '../../home/presentation/providers/hide_amounts_provider.dart';
import '../../investments/presentation/labels.dart';
import '../../investments/presentation/quantity_field.dart';
import '../../payments/presentation/undo_bar.dart';
import '../data/credit_repository.dart';
import '../domain/credit_math.dart';
import '../domain/installment_plan.dart';
import 'credit_service_screen.dart';
import 'providers/debts_provider.dart';

/// A purchase on a service's credit. What it will cost and when is shown
/// before it is saved.
class CreditPurchaseFormScreen extends ConsumerStatefulWidget {
  const CreditPurchaseFormScreen(this.serviceId, {super.key});
  final int serviceId;

  @override
  ConsumerState<CreditPurchaseFormScreen> createState() => _State();
}

class _State extends ConsumerState<CreditPurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _credit = TextEditingController();
  late DateTime _date;
  int _available = 0;

  /// The user wrote the share themselves; it no longer follows the price.
  bool _typed = false;

  /// Null until the user touches them.
  int? _paidCount;
  bool? _asExpense;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _date = _day(ref.read(nowProvider));
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _credit.dispose();
    super.dispose();
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Price, date or share changed: what follows from them starts over.
  void _changed() => setState(() {
    _paidCount = null;
    if (!_typed) {
      final price = parseAmount(_price.text) ?? 0;
      _credit.text = formatNumber(max(0, min(price, _available)));
    }
  });

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked == null || !mounted) return;
    _date = picked;
    _asExpense = null;
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(creditServicesProvider);
    final states = ref.watch(debtStatesProvider);
    final today = _day(ref.watch(nowProvider));
    final service = services.value
        ?.where((s) => s.id == widget.serviceId)
        .firstOrNull;

    if (service == null || !states.hasValue) {
      return AppScaffold(
        appBar: AppBar(
          title: const Text('خرید جدید'),
          actions: const [HelpButton(HelpTopic.creditPurchase)],
        ),
        body: services.hasValue && states.hasValue
            ? const Center(child: Text('این سرویس دیگر نیست'))
            : const LoadingView(),
      );
    }
    _available = creditSummary(service, states.requireValue).available;

    final price = parseAmount(_price.text) ?? 0;
    final past = _date.isBefore(today);
    final future = _date.isAfter(today);
    final asks = price > 0 && (past || _available < price);
    final chosen = asks && _typed ? parseAmount(_credit.text) ?? 0 : null;
    final credit = creditShare(price, _available, chosen: chosen);
    final plan = creditSchedule(_date, price: price, credit: credit);
    final most = plan.takeWhile((i) => !i.date.isAfter(today)).length;
    final paidCount = min(_paidCount ?? most, most);
    final asExpense = _asExpense ?? !past;
    // With the first installment paid, as it usually is, and any others marked.
    final paidAtOnce = plan
        .take(max(1, paidCount))
        .fold<int>(0, (sum, i) => sum + i.amount);
    final int stillUsed = min(credit, price - paidAtOnce);
    final availableAfter = max(0, _available - stillUsed);

    return HiddenAmounts(
      hidden: ref.watch(hideAmountsProvider),
      // A builder, so that what is below sees whether amounts are hidden.
      child: Builder(
        builder: (context) => FormPage(
          help: HelpTopic.creditPurchase,
          title: 'خرید از ${service.name}',
          formKey: _formKey,
          onSave: () => _save(
            price: price,
            credit: chosen,
            share: credit,
            today: today,
            paidCount: paidCount,
            asExpense: asExpense,
          ),
          children: [
            TextFormField(
              inputFormatters: latinDigits,
              controller: _name,
              decoration: const InputDecoration(labelText: 'چه خریدی؟'),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'اسم را بنویس' : null,
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: _price,
              label: 'قیمت',
              validator: validateAmount,
              onChanged: (_) => _changed(),
            ),
            const SizedBox(height: 16),
            DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
            if (future)
              Text(
                'تاریخ آینده نمی‌شود',
                style: TextStyle(fontSize: 12, color: context.palette.expense),
              ),
            if (asks) ...[
              const SizedBox(height: 16),
              AmountField(
                controller: _credit,
                label: 'چقدرش قسطی شد',
                onChanged: (_) {
                  _typed = true;
                  _changed();
                },
              ),
            ],
            if (price > 0 && !future) ...[
              const SizedBox(height: 16),
              if (credit == 0)
                Text(
                  'اعتبار تمام است',
                  style: TextStyle(color: context.palette.expense),
                )
              else ...[
                for (var k = 0; k < plan.length; k++)
                  _row(context, plan, k, price - credit, most, paidCount),
                Text(
                  'اعتبار بعد از این خرید: '
                  '${maskable(context, formatNumber(availableAfter))}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (paidCount > 0)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('در هزینه ثبت شود'),
                    value: asExpense,
                    onChanged: (value) => setState(() => _asExpense = value),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// One installment; those whose day has come can be marked paid, in order.
  Widget _row(
    BuildContext context,
    List<Installment> plan,
    int k,
    int cash,
    int most,
    int paidCount,
  ) {
    final row = plan[k];
    final title = Row(
      children: [
        Expanded(
          child: Text(
            formatJalaliDate(row.date),
            style: const TextStyle(fontSize: 13),
          ),
        ),
        Text(
          maskable(context, formatNumber(row.amount)),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
    final detail = k == 0 && cash > 0
        ? Text(
            'قسط اول ${maskable(context, formatNumber(row.amount - cash))} + '
            'نقدی ${maskable(context, formatNumber(cash))}',
            style: TextStyle(fontSize: 11, color: context.palette.textMuted),
          )
        : null;
    if (k >= most) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: title,
        subtitle: detail,
      );
    }
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      value: k < paidCount,
      title: title,
      subtitle: detail,
      // Unticking one unticks those after it.
      onChanged: (on) => setState(() => _paidCount = on! ? k + 1 : k),
    );
  }

  Future<void> _save({
    required int price,
    required int? credit,
    required int share,
    required DateTime today,
    required int paidCount,
    required bool asExpense,
  }) async {
    // A second tap would buy twice and close the page under the form as well.
    if (_saving || !_formKey.currentState!.validate()) return;
    if (share == 0 || _date.isAfter(today)) return;
    _saving = true;
    final repository = ref.read(creditRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final id = await repository.buy(
        serviceId: widget.serviceId,
        name: _name.text.trim(),
        price: price,
        date: _date,
        creditPart: credit,
        paidCount: paidCount,
        asExpense: asExpense,
        now: today,
      );
      if (!mounted) return;
      navigator.pop();
      showUndo(messenger, 'خرید ثبت شد', () => repository.removePurchase(id));
    } on CreditError catch (error) {
      _saving = false;
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (error.reason) {
            CreditRefusal.noCredit => 'اعتبار تمام است',
            CreditRefusal.futureDate => 'تاریخ آینده نمی‌شود',
          }),
        ),
      );
    }
  }
}
