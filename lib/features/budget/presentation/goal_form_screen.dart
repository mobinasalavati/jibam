import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/latin_digits.dart';
import 'providers/budget_provider.dart';
import '../../../core/widgets/help_button.dart';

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
  late bool _countsInvestments;
  late bool _big;
  late int _stars;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _name = TextEditingController(text: goal?.name ?? '');
    _target = TextEditingController(
      text: goal == null ? '' : formatNumber(goal.targetAmount),
    );
    _saved = TextEditingController(
      text: switch (goal?.savedAmount) {
        null || 0 => '',
        final saved => formatNumber(saved),
      },
    );
    _countsInvestments = goal?.countsInvestments ?? true;
    _big = goal?.isBig ?? true;
    _stars = goal?.stars ?? 1;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  int? _amount(TextEditingController controller) =>
      parseAmount(controller.text);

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
          countsInvestments: _countsInvestments,
          isBig: _big,
          stars: _stars,
        ),
      );
    } else {
      await repository.add(
        name: name,
        targetAmount: target,
        savedAmount: saved,
        countsInvestments: _countsInvestments,
        isBig: _big,
        stars: _stars,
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
      help: HelpTopic.goalForm,
      title: _isEditing ? 'ویرایش هدف' : 'هدف تازه',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing ? _delete : null,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: _name,
          decoration: const InputDecoration(labelText: 'نام هدف'),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'نام را وارد کنید'
              : null,
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('بزرگ')),
            ButtonSegment(value: false, label: Text('روزمره')),
          ],
          selected: {_big},
          onSelectionChanged: (value) => setState(() => _big = value.single),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: Text('چقدر مهم است؟')),
            for (var k = 1; k <= 3; k++)
              IconButton(
                key: Key('star-$k'),
                tooltip: '$k ستاره',
                isSelected: k <= _stars,
                icon: const Icon(Icons.star_border),
                selectedIcon: const Icon(Icons.star),
                color: context.palette.primary,
                onPressed: () => setState(() => _stars = k),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AmountField(
          controller: _target,
          label: 'مبلغ هدف',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'مبلغ را وارد کنید';
            }
            final amount = _amount(_target);
            if (amount == null) return 'عدد معتبر وارد کنید';
            return amount <= 0 ? 'مبلغ باید بزرگتر از صفر باشد' : null;
          },
        ),
        // Money typed in earlier; a new goal is saved for in investments.
        if ((widget.goal?.savedAmount ?? 0) > 0) ...[
          const SizedBox(height: 16),
          AmountField(
          controller: _saved,
          label: 'پس‌انداز شده',
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            final amount = _amount(_saved);
            return amount == null || amount < 0 ? 'عدد معتبر وارد کنید' : null;
          },
          ),
        ],
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('سرمایه‌ام هم حساب شود'),
          subtitle: const Text('به قیمت امروز، منهای قسط‌های مانده'),
          value: _countsInvestments,
          onChanged: (value) => setState(() => _countsInvestments = value),
        ),
      ],
    );
  }
}
