import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A [DropdownButtonFormField] backed by an [AsyncValue] list (e.g. a
/// Riverpod `StreamProvider`'s accounts/categories), with shared
/// loading/error handling. Extracted after the account/category/to-account
/// dropdowns in the transaction and recurring-transaction forms turned out
/// to be near-identical copy-paste.
Widget labeledDropdownField<T>({
  required AsyncValue<List<T>> asyncItems,
  required int Function(T) idOf,
  required String Function(T) labelOf,
  required String label,
  required int? value,
  required ValueChanged<int?>? onChanged,
  required String? Function(int?) validator,
  required String loadErrorText,
  bool Function(T)? exclude,
}) {
  return asyncItems.when(
    data: (items) {
      final visible = exclude == null
          ? items
          : items.where((item) => !exclude(item));
      return DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        borderRadius: BorderRadius.circular(16),
        decoration: InputDecoration(labelText: label),
        items: visible.map((item) {
          return DropdownMenuItem(
            value: idOf(item),
            child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: onChanged,
        validator: validator,
      );
    },
    loading: () => const LinearProgressIndicator(),
    error: (_, _) => Text(loadErrorText),
  );
}
