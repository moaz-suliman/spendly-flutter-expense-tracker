import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Formats money values, e.g. $8,420.50 or +$4,200.00.
/// The currency is the user's preference (display only, no conversion).
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Supported currencies: code -> symbol shown before the amount.
  static const Map<String, String> symbols = {
    'USD': r'$',
    'EUR': '€',
    'GBP': '£',
    'JOD': 'JD ',
    'SAR': 'SAR ',
    'AED': 'AED ',
  };

  static String _code = 'USD';
  static NumberFormat _format = _build('USD');

  static String get code => _code;

  /// Symbol without trailing space (for labels).
  static String get symbol => symbols[_code]!.trim();

  /// Unknown codes are ignored.
  static void setCurrency(String code) {
    if (code == _code || !symbols.containsKey(code)) return;
    _code = code;
    _format = _build(code);
  }

  static NumberFormat _build(String code) =>
      NumberFormat.currency(symbol: symbols[code]!, decimalDigits: 2);

  static String format(double value) => _format.format(value);

  static String signed(double value, {required bool isIncome}) {
    return '${isIncome ? '+' : '-'}${_format.format(value.abs())}';
  }

  // Display only: the Decimal value itself is never changed.
  static String formatDecimal(Decimal value) =>
      _format.format(value.toDouble());

  static String signedDecimal(Decimal value, {required bool isIncome}) {
    return '${isIncome ? '+' : '-'}${_format.format(value.abs().toDouble())}';
  }
}