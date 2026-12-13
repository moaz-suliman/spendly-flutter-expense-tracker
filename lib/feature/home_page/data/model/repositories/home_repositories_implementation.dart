import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/home_page/data/model/home_data_model.dart';
import 'package:spendly/feature/home_page/data/model/home_summary_model.dart';
import 'package:spendly/feature/home_page/data/model/monthly_summary_model.dart';
import 'package:spendly/feature/home_page/data/model/repositories/home_repositories.dart';
import 'package:spendly/feature/home_page/data/model/services/home_service.dart';

import 'package:spendly/feature/transactions/data/model/transaction_query.dart';
import 'package:spendly/feature/transactions/data/repositories/transactions_repositories.dart';

class HomeRepositoriesImplementation implements HomeRepositories {
  HomeRepositoriesImplementation({
    required HomeService service,
    required TransactionsRepositories transactions,
  })  : _service = service,
        _transactions = transactions;

  static const int _monthsCount = 4;
  static const int _recentCount = 4;

  final HomeService _service;
  final TransactionsRepositories _transactions;

  @override
  Future<HomeDataModel> getHomeData() async {
    final DateTime now = DateTime.now();
    // DateTime handles month underflow (month 0 becomes December).
    final DateTime from = DateTime(now.year, now.month - (_monthsCount - 1), 1);

    final List<Object?> results = await Future.wait<Object?>([
      _service.getAllTimeTotals(),
      _service.getMonthlyTotals(from),
      _transactions.getTransactions(
        const TransactionQuery(),
        limit: _recentCount,
        offset: 0,
      ),
    ]);

    try {
      final Map<String, dynamic> totals = results[0] as Map<String, dynamic>;
      final List<Map<String, dynamic>> rows =
          results[1] as List<Map<String, dynamic>>;
      final List<TransactionModel> recent =
          results[2] as List<TransactionModel>;

      final Map<String, Map<String, dynamic>> byMonth = {
        for (final Map<String, dynamic> row in rows)
          _key(DateTime.parse(row['month_start'] as String)): row,
      };

      // Months without transactions are shown as zero.
      final List<MonthlySummaryModel> months = [
        for (int i = 0; i < _monthsCount; i++)
          _buildMonth(
            DateTime(now.year, now.month - (_monthsCount - 1) + i, 1),
            byMonth,
          ),
      ];

      final MonthlySummaryModel current = months.last;
      return HomeDataModel(
        summary: HomeSummaryModel(
          totalIncome: _decimal(totals['income']),
          totalExpenses: _decimal(totals['expenses']),
          monthlyIncome: current.income,
          monthlyExpenses: current.expenses,
        ),
        months: months,
        recentTransactions: recent,
      );
    } on TypeError {
      throw const ServerException('Unexpected server response.');
    } on FormatException {
      throw const ServerException('Unexpected server response.');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────

  MonthlySummaryModel _buildMonth(
    DateTime month,
    Map<String, Map<String, dynamic>> byMonth,
  ) {
    final Map<String, dynamic>? row = byMonth[_key(month)];
    return MonthlySummaryModel(
      monthLabel: DateFormat('MMM').format(month),
      income: _decimal(row?['income']),
      expenses: _decimal(row?['expenses']),
    );
  }

  String _key(DateTime date) => '${date.year}-${date.month}';

  Decimal _decimal(dynamic value) {
    if (value == null) return Decimal.zero;
    return Decimal.tryParse(value.toString()) ?? Decimal.zero;
  }
}