/// Converts Persian (۰-۹) and Arabic-Indic (٠-٩) digits in [input] to
/// Latin digits (0-9), so numeric parsing works regardless of which
/// digit script the user's keyboard produced.
String normalizeDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final char in input.split('')) {
    final persianIndex = persian.indexOf(char);
    if (persianIndex != -1) {
      buffer.write(persianIndex);
      continue;
    }
    final arabicIndex = arabic.indexOf(char);
    if (arabicIndex != -1) {
      buffer.write(arabicIndex);
      continue;
    }
    buffer.write(char);
  }
  return buffer.toString();
}
