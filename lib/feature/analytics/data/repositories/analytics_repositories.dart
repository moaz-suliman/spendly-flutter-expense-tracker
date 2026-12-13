import 'package:spendly/feature/analytics/data/model/analytics_data_model.dart';

abstract class AnalyticsRepositories {
  Future<AnalyticsDataModel> getAnalytics(int month, int year);
}