import 'package:decimal/decimal.dart';

/// Data the user entered for a new or edited transaction.
class TransactionDraft {
  const TransactionDraft({
    required this.categoryId,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.description,
  });

  final String categoryId;
  final String title;
  final Decimal amount;
  final bool isIncome;
  final DateTime date;
  final String? description;

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'title': title,
      // Sent as text so the value is never rounded as a double.
      'amount': amount.toStringAsFixed(2),
      'type': isIncome ? 'income' : 'expense',
      'description': description,
      'transaction_date': _formatDate(date),
    };
  }

  static String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}