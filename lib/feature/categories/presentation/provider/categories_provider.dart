import 'package:flutter/foundation.dart';
import 'package:spendly/core/services/app_exception.dart';
import 'package:spendly/data/models/category_model.dart';
import 'package:spendly/feature/categories/data/repositories/categories_repositories.dart';

class CategoriesProvider extends ChangeNotifier {
  CategoriesProvider(this._repository);

  final CategoriesRepositories _repository;

  List<CategoryModel> _categories = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<CategoryModel> get expense =>
      _categories.where((CategoryModel c) => !c.isIncome).toList();

  List<CategoryModel> get income =>
      _categories.where((CategoryModel c) => c.isIncome).toList();

  /// Loads once. Pass [force] to reload (retry button).
  Future<void> load({bool force = false}) async {
    if (_isLoading || (_hasLoaded && !force)) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _categories = _sorted(await _repository.getCategories());
      _hasLoaded = true;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns null on success, otherwise the error message.
  Future<String?> add(String name, {required bool isIncome}) {
    return _mutate(() async {
      final CategoryModel created =
          await _repository.createCategory(name: name, isIncome: isIncome);
      _categories = _sorted([..._categories, created]);
    });
  }

  Future<String?> rename(CategoryModel category, String name) {
    return _mutate(() async {
      final CategoryModel updated =
          await _repository.renameCategory(category.id, name);
      _categories = _sorted([
        for (final CategoryModel c in _categories)
          if (c.id == category.id) updated else c,
      ]);
    });
  }

  Future<String?> delete(CategoryModel category) {
    return _mutate(() async {
      await _repository.deleteCategory(category.id);
      _categories =
          _categories.where((CategoryModel c) => c.id != category.id).toList();
    });
  }

  /// Clears everything (called on logout so the next user starts clean).
  void reset() {
    _categories = const [];
    _isLoading = false;
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> _mutate(Future<void> Function() action) async {
    try {
      await action();
      notifyListeners();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  List<CategoryModel> _sorted(List<CategoryModel> items) {
    final List<CategoryModel> copy = [...items];
    copy.sort(
      (CategoryModel a, CategoryModel b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return copy;
  }
}