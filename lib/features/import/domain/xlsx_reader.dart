import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// The cell texts of every sheet of an `.xlsx` file, in workbook order. Empty
/// cells are empty strings. Throws a [FormatException] for any other file.
List<List<List<String>>> readXlsx(List<int> bytes) {
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    XmlDocument? read(String path) {
      final file = archive.findFile(path);
      return file == null
          ? null
          : XmlDocument.parse(utf8.decode(file.content as List<int>));
    }

    final shared = [
      for (final item
          in read('xl/sharedStrings.xml')?.findAllElements('si') ??
              const <XmlElement>[])
        _text(item),
    ];
    final targets = {
      for (final r in read(
        'xl/_rels/workbook.xml.rels',
      )!.findAllElements('Relationship'))
        r.getAttribute('Id'): r.getAttribute('Target')!,
    };

    return [
      for (final sheet in read('xl/workbook.xml')!.findAllElements('sheet'))
        _rows(read(_path(targets[sheet.getAttribute('r:id')]!))!, shared),
    ];
  } on FormatException {
    rethrow;
  } catch (_) {
    throw const FormatException('not an xlsx file');
  }
}

/// Targets are relative to `xl/`, or absolute within the package.
String _path(String target) =>
    target.startsWith('/') ? target.substring(1) : 'xl/$target';

/// The text of a string item, without the phonetic guides some writers add.
String _text(XmlElement element) => element
    .findAllElements('t')
    .where((t) => t.parentElement?.name.local != 'rPh')
    .map((t) => t.innerText)
    .join();

List<List<String>> _rows(XmlDocument sheet, List<String> shared) {
  final rows = <List<String>>[];
  for (final row in sheet.findAllElements('row')) {
    final number = int.tryParse(row.getAttribute('r') ?? '') ?? rows.length + 1;
    // Empty rows are left out of the file but keep their numbers.
    while (rows.length < number - 1) {
      rows.add(const []);
    }
    final cells = <String>[];
    for (final cell in row.findElements('c')) {
      final column = _column(cell.getAttribute('r'), cells.length);
      while (cells.length < column) {
        cells.add('');
      }
      final value = cell.getElement('v')?.innerText ?? '';
      cells.add(switch (cell.getAttribute('t')) {
        's' => shared[int.parse(value)],
        'inlineStr' => _text(cell),
        _ => value,
      });
    }
    rows.add(cells);
  }
  return rows;
}

/// `C7` is column 2.
int _column(String? reference, int fallback) {
  if (reference == null) return fallback;
  var column = 0;
  for (final unit in reference.codeUnits) {
    if (unit < 65 || unit > 90) break;
    column = column * 26 + unit - 64;
  }
  return column - 1;
}
