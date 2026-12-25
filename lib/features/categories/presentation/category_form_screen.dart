import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/category_icons.dart';
import '../../../core/widgets/form_widgets.dart';
import 'providers/categories_provider.dart';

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
  late String _icon;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _icon = widget.category?.icon ?? categoryIconMap.keys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repository = ref.read(categoryRepositoryProvider);
    if (_isEditing) {
      await repository.update(
        id: widget.category!.id,
        name: _nameController.text.trim(),
        icon: _icon,
      );
    } else {
      await repository.add(
        name: _nameController.text.trim(),
        icon: _icon,
        kind: widget.kind,
      );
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
      title: _isEditing ? 'ویرایش دسته' : 'دسته جدید',
      formKey: _formKey,
      onSave: _save,
      onDelete: _isEditing && !widget.category!.isDefault ? _delete : null,
      children: [
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'نام دسته'),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'نام را وارد کنید'
              : null,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categoryIconMap.entries.map((entry) {
            final selected = entry.key == _icon;
            return ChoiceChip(
              label: Icon(entry.value, color: AppColors.primary),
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
