import 'package:spendly/data/models/transaction_model.dart';
import 'package:spendly/feature/home_page/data/model/home_summary_model.dart';
import 'package:spendly/feature/home_page/data/model/monthly_summary_model.dart';

/// Everything the Home screen shows, loaded together.
class HomeDataModel {
  const HomeDataModel({
    required this.summary,
    required this.months,
    required this.recentTransactions,
  });

  final HomeSummaryModel summary;

  /// Last 4 months, oldest first. The last item is the current month.
  final List<MonthlySummaryModel> months;
  final List<TransactionModel> recentTransactions;
}