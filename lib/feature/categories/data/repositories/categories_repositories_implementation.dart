import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/core/services/secure_storage_service.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/categories/data/repositories/categories_repositories.dart';
import 'package:spendly/feature/categories/data/services/categories_service.dart';

class CategoriesRepositoriesImplementation implements CategoriesRepositories {
  CategoriesRepositoriesImplementation({
    required CategoriesService service,
    required SecureStorageService storage,
  }) : _service = service,
       _storage = storage;

  final CategoriesService _service;
  final SecureStorageService _storage;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final List<Map<String, dynamic>> rows = await _service.getCategories();
    return rows.map(CategoryModel.fromJson).toList();
  }

  @override
  Future<CategoryModel> createCategory({
    required String name,
    required bool isIncome,
  }) async {
    final String? userId = await _storage.readUserId();
    if (userId == null || userId.isEmpty) throw const UnauthorizedException();

    try {
      final Map<String, dynamic> row = await _service.createCategory(
        userId: userId,
        name: name,
        icon: 'more_horiz',
        color: isIncome ? 'green' : 'red',
        type: isIncome ? 'income' : 'expense',
      );
      return CategoryModel.fromJson(row);
    } on ConflictException {
      throw const ConflictException(
        'A category with this name already exists.',
      );
    }
  }

  @override
  Future<CategoryModel> renameCategory(String id, String name) async {
    try {
      return CategoryModel.fromJson(await _service.updateName(id, name));
    } on ConflictException {
      throw const ConflictException(
        'A category with this name already exists.',
      );
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _service.deleteCategory(id);
    } on ConflictException {
      // Foreign key: transactions still use this category.
      throw const ConflictException(
        'This category is used by transactions. '
        'Delete or change those transactions first.',
      );
    }
  }
}
