import 'package:decimal/decimal.dart';

/// Parses user input such as "5", "5.", ".5" or "5.25".
/// Returns null for empty text, letters, or more than 2 decimal places.
Decimal? parseMoney(String? text) {
  String value = (text ?? '').trim();
  if (value.endsWith('.')) value = value.substring(0, value.length - 1);
  if (value.startsWith('.')) value = '0$value';
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value)) return null;
  return Decimal.tryParse(value);
}