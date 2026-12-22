import 'package:dsystem_mobile/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('formats currency in pt_BR', () {
    final text = Formatters.currency(1234.5);
    expect(text, contains('R\$'));
    expect(text, contains('1.234,50'));
  });

  test('formats date in pt_BR', () {
    expect(Formatters.date(DateTime(2026, 12, 22)), '22/12/2026');
  });

  test('formats percent with Brazilian decimal comma', () {
    expect(Formatters.percent(521.4), '+521,4%');
    expect(Formatters.percentPlain(46.4), '46,4%');
  });
}
