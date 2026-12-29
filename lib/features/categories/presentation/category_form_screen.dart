import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/category_icons.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../budget/presentation/providers/budget_provider.dart';
import 'providers/categories_provider.dart';
import '../../../core/widgets/help_button.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({super.key, required this.kind, this.category});
  final CategoryKind kind;
  final Category? category;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _limitController = TextEditingController();
  late String _icon;
  var _isFixed = false;

  /// Until the stored budget has been read, saving must not replace it.
  late bool _budgetLoaded = !_isEditing;

  bool get _isEditing => widget.category != null;
  bool get _hasBudget => widget.kind == CategoryKind.expense;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _icon = widget.category?.icon ?? categoryIconMap.keys.first;
    if (_hasBudget && _isEditing) {
      ref.listenManual(budgetsProvider, (_, budgets) {
        final list = budgets.value;
        if (_budgetLoaded || list == null) return;
        final budget = list
            .where((b) => b.categoryId == widget.category!.id)
            .firstOrNull;
        setState(() {
          _budgetLoaded = true;
          _limitController.text = switch (budget?.monthlyLimit) {
            null => '',
            final limit => formatNumber(limit),
          };
          _isFixed = budget?.isFixed ?? false;
        });
      }, fireImmediately: true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(categoryRepositoryProvider);
    final budgets = ref.read(budgetRepositoryProvider);
    final limit = parseAmount(_limitController.text);
    final int id;
    if (_isEditing) {
      id = widget.category!.id;
      await repository.update(
        id: id,
        name: _nameController.text.trim(),
        icon: _icon,
      );
    } else {
      id = await repository.add(
        name: _nameController.text.trim(),
        icon: _icon,
        kind: widget.kind,
      );
    }
    if (_hasBudget && _budgetLoaded) {
      await budgets.save(id, monthlyLimit: limit, isFixed: _isFixed);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'حذف دسته',
      message: 'آیا از حذف این دسته مطمئن هستید؟',
    );
    if (!confirmed) return;

    try {
      await ref.read(categoryRepositoryProvider).delete(widget.category!.id);
      if (mounted) Navigator.of(context).pop();
    } on StateError {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('دسته‌ای که تراکنش دارد قابل حذف نیست.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      help: HelpTopic.categories,
      title: _isEditing ? 'ویرایش دسته' : 'دسته جدید',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing && !widget.category!.isDefault ? _delete : null,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'نام دسته'),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'نام را وارد کنید'
              : null,
        ),
        if (_hasBudget) ...[
          const SizedBox(height: 16),
          AmountField(
            controller: _limitController,
            enabled: _budgetLoaded,
            label: 'سقف ماهانه — اختیاری',
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              final amount = parseAmount(text);
              if (amount == null) return 'عدد معتبر وارد کنید';
              return amount <= 0 ? 'مبلغ باید بزرگتر از صفر باشد' : null;
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('مبلغ ثابت (مثل اجاره)'),
            value: _isFixed,
            onChanged: _budgetLoaded
                ? (value) => setState(() => _isFixed = value)
                : null,
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categoryIconMap.entries.map((entry) {
            final selected = entry.key == _icon;
            return ChoiceChip(
              label: Icon(entry.value, color: context.palette.primary),
              showCheckmark: false,
              selected: selected,
              onSelected: (_) => setState(() => _icon = entry.key),
            );
          }).toList(),
        ),
      ],
    );
  }
}
