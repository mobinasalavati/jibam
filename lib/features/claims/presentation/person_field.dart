import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/fold_name.dart';
import '../../../core/widgets/latin_digits.dart';
import '../../gifts/presentation/providers/gifts_provider.dart';
import 'providers/claims_provider.dart';

/// A free name, offering the ones written before.
class PersonField extends ConsumerStatefulWidget {
  const PersonField({super.key, required this.controller, required this.label});
  final TextEditingController controller;
  final String label;

  @override
  ConsumerState<PersonField> createState() => _PersonFieldState();
}

class _PersonFieldState extends ConsumerState<PersonField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final claims = ref.watch(claimsProvider).value ?? const [];
    final gifts = ref.watch(giftsProvider).value ?? const [];
    final names = <String, String>{
      for (final g in gifts) foldName(g.person): g.person,
      for (final c in claims) foldName(c.person): c.person,
    };
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (value) {
        final typed = foldName(value.text);
        return [
          for (final MapEntry(:key, value: name) in names.entries)
            if (key.contains(typed) && name != value.text) name,
        ];
      },
      // A suggestion is taken by tapping it only: the keyboard's done key must
      // not swap the typed name for another one.
      fieldViewBuilder: (context, controller, focus, _) => TextFormField(
        inputFormatters: latinDigits,
        controller: controller,
        focusNode: focus,
        decoration: InputDecoration(labelText: widget.label),
        validator: (value) =>
            (value ?? '').trim().isEmpty ? 'اسم را بنویسید' : null,
      ),
      optionsViewBuilder: (context, choose, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200, maxWidth: 260),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final name in options)
                  ListTile(title: Text(name), onTap: () => choose(name)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
