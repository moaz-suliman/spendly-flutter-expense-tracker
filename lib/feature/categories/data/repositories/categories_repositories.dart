import 'package:spendly/data/models/category_model.dart';

abstract class CategoriesRepositories {
  Future<List<CategoryModel>> getCategories();

  Future<CategoryModel> createCategory({
    required String name,
    required bool isIncome,
  });

  Future<CategoryModel> renameCategory(String id, String name);

  Future<void> deleteCategory(String id);
}