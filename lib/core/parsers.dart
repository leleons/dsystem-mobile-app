abstract final class Parsers {
  static String digitsOnly(String value) =>
      value.replaceAll(RegExp(r'\D'), '');

  static double? decimal(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    if (text.contains(',')) {
      return double.tryParse(text.replaceAll('.', '').replaceAll(',', '.'));
    }
    return double.tryParse(text);
  }

  static int? integer(String raw) {
    final value = decimal(raw);
    if (value == null) return null;
    return value.round();
  }
}
