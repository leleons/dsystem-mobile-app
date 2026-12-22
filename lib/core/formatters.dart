import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
  );

  static final NumberFormat _decimal = NumberFormat('#,##0.0', 'pt_BR');

  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _dateShort = DateFormat('dd/MM', 'pt_BR');
  static final DateFormat _month = DateFormat('MMM', 'pt_BR');

  static String currency(num value) => _currency.format(value);

  static String chartAxis(num value) {
    if (value >= 1000) {
      return '${_decimal.format(value / 1000)} mil';
    }
    return _decimal.format(value);
  }

  static String decimal(num value) => _decimal.format(value);

  static String date(DateTime value) => _date.format(value);

  static String dateShort(DateTime value) => _dateShort.format(value);

  static String monthLabel(DateTime value) {
    final raw = _month.format(value);
    if (raw.isEmpty) return raw;
    return '${raw[0].toUpperCase()}${raw.substring(1)}'.replaceAll('.', '');
  }

  static String percent(num value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${_decimal.format(value)}%';
  }

  static String percentPlain(num value) => '${_decimal.format(value)}%';
}
