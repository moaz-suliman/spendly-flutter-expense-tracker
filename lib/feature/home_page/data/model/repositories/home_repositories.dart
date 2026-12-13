import 'package:spendly/feature/home_page/data/model/home_data_model.dart';

abstract class HomeRepositories {
  Future<HomeDataModel> getHomeData();
}