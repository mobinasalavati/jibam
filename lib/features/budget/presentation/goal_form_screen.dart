import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import 'providers/budget_provider.dart';

class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goal});
  final Goal? goal;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _target;
  late final TextEditingController _saved;
  late DateTime _date;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _name = TextEditingController(text: goal?.name ?? '');
    _target = TextEditingController(text: goal?.targetAmount.toString() ?? '');
    _saved = TextEditingController(text: goal?.savedAmount.toString() ?? '');
    final now = DateTime.now();
    _date = goal?.targetDate ?? DateTime(now.year + 1, now.month, now.day);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  int? _amount(TextEditingController controller) =>
      int.tryParse(normalizeDigits(controller.text.trim()));

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(goalRepositoryProvider);
    final name = _name.text.trim();
    final target = _amount(_target)!;
    final saved = _amount(_saved) ?? 0;
    if (_isEditing) {
      await repository.update(
        widget.goal!.copyWith(
          name: name,
          targetAmount: target,
          savedAmount: saved,
          targetDate: _date,
        ),
      );
    } else {
      await repository.add(
        name: name,
        targetAmount: target,
        savedAmount: saved,
        targetDate: _date,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف هدف',
      message: 'آیا از حذف این هدف مطمئن هستید؟',
    );
    if (!confirmed) return;
    await ref.read(goalRepositoryProvider).delete(widget.goal!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: _isEditing ? 'ویرایش هدف' : 'هدف تازه',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'نام هدف'),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'نام را وارد کنید'
              : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _target,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'مبلغ هدف (تومان)'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'مبلغ را وارد کنید';
            }
            final amount = _amount(_target);
            if (amount == null) return 'عدد معتبر وارد کنید';
            return amount <= 0 ? 'مبلغ باید بزرگتر از صفر باشد' : null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _saved,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'پس‌انداز شده (تومان)'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            final amount = _amount(_saved);
            return amount == null || amount < 0 ? 'عدد معتبر وارد کنید' : null;
          },
        ),
        const SizedBox(height: 16),
        DateField(label: 'تاریخ هدف', date: _date, onTap: _pickDate),
      ],
    );
  }
}
