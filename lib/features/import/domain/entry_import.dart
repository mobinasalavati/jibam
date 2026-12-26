import 'package:shamsi_date/shamsi_date.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/digit_normalizer.dart';

/// One entry read from the file, not yet saved.
class ImportRow {
  const ImportRow({
    required this.date,
    required this.amount,
    required this.category,
    required this.type,
    required this.note,
  });
  final DateTime date;
  final int amount;
  final String category;
  final TransactionType type;
  final String note;
}

/// A row that cannot be saved; [line] is its number in the sheet.
class ImportError {
  const ImportError(this.line, this.message);
  final int line;
  final String message;
}

class ParsedImport {
  const ParsedImport(this.rows, this.errors);
  final List<ImportRow> rows;
  final List<ImportError> errors;
}

/// Makes the same name typed on different keyboards compare equal.
String foldName(String name) => name
    .replaceAll('ي', 'ی')
    .replaceAll('ك', 'ک')
    .replaceAll(RegExp(r'[\s\u200c-\u200f]'), '');

/// Reads the first sheet that has the template's header row. Throws a
/// [FormatException] when none does.
ParsedImport parseImport(List<List<List<String>>> sheets) {
  for (final sheet in sheets) {
    for (var header = 0; header < sheet.length && header < 10; header++) {
      final names = [for (final cell in sheet[header]) foldName(cell)];
      int column(String start) =>
          names.indexWhere((n) => n.startsWith(foldName(start)));
      final date = column('تاریخ');
      final amount = column('مبلغ');
      final category = column('دسته');
      if (date < 0 || amount < 0 || category < 0) continue;
      return _parse(
        sheet,
        first: header + 1,
        date: date,
        amount: amount,
        category: category,
        type: column('نوع'),
        note: column('یادداشت'),
      );
    }
  }
  throw const FormatException('no header row');
}

ParsedImport _parse(
  List<List<String>> sheet, {
  required int first,
  required int date,
  required int amount,
  required int category,
  required int type,
  required int note,
}) {
  final rows = <ImportRow>[];
  final errors = <ImportError>[];
  for (var i = first; i < sheet.length; i++) {
    String cell(int column) => column < 0 || column >= sheet[i].length
        ? ''
        : sheet[i][column].trim();
    if (sheet[i].every((c) => c.trim().isEmpty)) continue;

    final parsedDate = _date(cell(date));
    final parsedAmount = _amount(cell(amount));
    final parsedType = switch (foldName(cell(type))) {
      '' || 'هزینه' => TransactionType.expense,
      'درآمد' || 'درامد' => TransactionType.income,
      _ => null,
    };
    final message = parsedDate == null
        ? 'تاریخ نامعتبر'
        : parsedAmount == null
        ? 'مبلغ نامعتبر'
        : cell(category).isEmpty
        ? 'دسته خالی است'
        : parsedType == null
        ? 'نوع باید هزینه یا درآمد باشد'
        : null;
    if (message != null) {
      errors.add(ImportError(i + 1, message));
      continue;
    }
    rows.add(
      ImportRow(
        date: parsedDate!,
        amount: parsedAmount!,
        category: cell(category),
        type: parsedType!,
        note: cell(note),
      ),
    );
  }
  return ParsedImport(rows, errors);
}

/// A Jalali `1405/07/12`, or the day number Excel stores for a Gregorian date
/// it recognised by itself.
DateTime? _date(String text) {
  final clean = normalizeDigits(text).replaceAll(RegExp(r'[\u200e\u200f]'), '');
  final match = RegExp(
    r'^(\d{4})\s*[/\-.]\s*(\d{1,2})\s*[/\-.]\s*(\d{1,2})$',
  ).firstMatch(clean);
  if (match != null) {
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    if (year < 1300 || year > 1500 || month < 1 || month > 12) return null;
    if (day < 1 || day > Jalali(year, month, 1).monthLength) return null;
    final date = Jalali(year, month, day).toDateTime();
    return DateTime(date.year, date.month, date.day);
  }
  final serial = double.tryParse(clean)?.floor();
  // 36526 is the year 2000 and 73051 is 2100.
  if (serial == null || serial < 36526 || serial > 73051) return null;
  return DateTime(1899, 12, 30 + serial);
}

/// A positive whole number of Toman, with or without thousands separators.
int? _amount(String text) {
  final clean = normalizeDigits(text).replaceAll(RegExp(r'[,٬،\s]'), '');
  final number = num.tryParse(clean);
  if (number == null || number <= 0 || number > 1e15) return null;
  return number == number.roundToDouble() ? number.toInt() : null;
}
