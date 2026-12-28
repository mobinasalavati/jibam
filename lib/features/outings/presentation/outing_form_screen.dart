import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/jalali_date_picker.dart';
import '../../../core/widgets/labeled_dropdown_field.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../claims/presentation/person_field.dart';
import '../../claims/presentation/providers/claims_provider.dart';
import '../data/outing_repository.dart';
import 'outing_messages.dart';
import 'outing_screen.dart';
import 'outing_view.dart';
import 'providers/outings_provider.dart';
import '../../../core/widgets/help_button.dart';

class _Friend {
  _Friend([this.person])
    : name = TextEditingController(text: person?.name ?? '');
  final OutingPerson? person;
  final TextEditingController name;
}

/// The name, date, category and people of an outing. Costs are added on its
/// page.
class OutingFormScreen extends ConsumerStatefulWidget {
  const OutingFormScreen({super.key, this.existing});
  final OutingView? existing;

  @override
  ConsumerState<OutingFormScreen> createState() => _OutingFormScreenState();
}

class _OutingFormScreenState extends ConsumerState<OutingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.existing?.outing.title ?? '',
  );
  late DateTime _date = widget.existing?.outing.date ?? DateTime.now();
  late int? _categoryId = widget.existing?.outing.categoryId;

  /// Kept when the number is lowered, so raising it brings the names back.
  late final _friends = <_Friend>[
    if (widget.existing case final view?)
      for (final p in view.people)
        if (!p.isMe) _Friend(p),
  ];

  /// Me included.
  late int _count = widget.existing?.people.length ?? minPeople;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    while (_friends.length < _count - 1) {
      _friends.add(_Friend());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    for (final friend in _friends) {
      friend.name.dispose();
    }
    super.dispose();
  }

  /// Whether the person paid, took part or settled.
  bool _used(OutingPerson person) {
    final view = widget.existing!;
    return view.costs.any((c) => c.payerId == person.id) ||
        view.shares.any((s) => s.personId == person.id) ||
        (ref.read(claimStatesProvider).value ?? const []).any(
          (s) => s.claim.outingPersonId == person.id && s.paid > 0,
        );
  }

  void _lower() {
    final friend = _friends[_count - 2];
    final person = friend.person;
    if (person != null && _used(person)) {
      return say(context, '${person.name} در خرج‌ها یا تسویه‌ها هست.');
    }
    setState(() => _count--);
  }

  void _raise() => setState(() {
    if (_friends.length < _count) _friends.add(_Friend());
    _count++;
  });

  Future<void> _pickDate() async {
    final picked = await pickJalaliDate(context, _date);
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _saving = true;
    final navigator = Navigator.of(context);
    try {
      final id = await ref
          .read(outingRepositoryProvider)
          .save(
            OutingDraft(
              title: _title.text,
              date: _date,
              categoryId: _categoryId!,
              people: [
                PersonDraft(
                  myName,
                  id: widget.existing?.people.firstWhere((p) => p.isMe).id,
                ),
                for (final f in _friends.take(_count - 1))
                  PersonDraft(f.name.text, id: f.person?.id),
              ],
              // Only people from the end can go, so the indexes still fit.
              costs: widget.existing?.toDraft().costs ?? const [],
            ),
            id: widget.existing?.outing.id,
          );
      if (!mounted) return;
      if (widget.existing == null) {
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => OutingScreen(id)),
        );
      } else {
        navigator.pop();
      }
    } on OutingError catch (error) {
      _saving = false;
      if (mounted) showOutingError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    // Listened to, so that it is loaded by the time the number is lowered.
    ref.watch(claimStatesProvider);
    return FormPage(
      title: widget.existing == null ? 'دورهمی تازه' : 'ویرایش دورهمی',
      help: HelpTopic.outing,
      formKey: _formKey,
      onSave: _save,
      children: [
        TextFormField(
          inputFormatters: latinDigits,
          controller: _title,
          decoration: const InputDecoration(labelText: 'اسم دورهمی (اختیاری)'),
        ),
        gap,
        DateField(label: 'تاریخ', date: _date, onTap: _pickDate),
        gap,
        labeledDropdownField<Category>(
          asyncItems: ref.watch(expenseCategoriesProvider),
          idOf: (c) => c.id,
          labelOf: (c) => c.name,
          label: 'دسته',
          value: _categoryId,
          onChanged: (value) => setState(() => _categoryId = value),
          validator: (value) => value == null ? 'دسته را انتخاب کنید' : null,
          loadErrorText: 'خطا در بارگذاری دسته‌ها',
        ),
        gap,
        Row(
          children: [
            const Expanded(child: Text('چند نفر بودید؟')),
            IconButton.filledTonal(
              tooltip: 'کمتر',
              onPressed: _count > minPeople ? _lower : null,
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$_count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'بیشتر',
              onPressed: _count < maxPeople ? _raise : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        gap,
        const Text('نفر اول: من'),
        for (final friend in _friends.take(_count - 1)) ...[
          const SizedBox(height: 10),
          PersonField(
            key: ObjectKey(friend),
            controller: friend.name,
            label: 'اسم دوست',
          ),
        ],
      ],
    );
  }
}
