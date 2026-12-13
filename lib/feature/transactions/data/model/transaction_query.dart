enum TransactionSort { newest, oldest, highestAmount, lowestAmount }

/// Filters sent to the server when loading transactions.
class TransactionQuery {
  const TransactionQuery({
    this.isIncome,
    this.from,
    this.to,
    this.search = '',
    this.matchingCategoryIds = const [],
    this.sort = TransactionSort.newest,
  });

  /// Null means both income and expense.
  final bool? isIncome;

  /// Inclusive date boundaries.
  final DateTime? from;
  final DateTime? to;

  final String search;

  /// Categories whose name matches [search] (resolved by the provider).
  final List<String> matchingCategoryIds;

  final TransactionSort sort;
}