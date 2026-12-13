/// Shared category model. Maps the `categories` table.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.isIncome,
    this.userId,
    this.icon = 'more_horiz',
    this.color = 'gray',
  });

  final String id;
  final String name;
  final bool isIncome;

  /// Null for predefined system categories.
  final String? userId;

  /// Icon identifier stored in the database (e.g. 'shopping_cart').
  final String icon;

  /// Color identifier stored in the database (e.g. 'red').
  final String color;

  /// System categories cannot be edited or deleted.
  bool get isSystem => userId == null;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      name: (json['name'] as String?) ?? '',
      isIncome: json['type'] == 'income',
      icon: (json['icon'] as String?) ?? 'more_horiz',
      color: (json['color'] as String?) ?? 'gray',
    );
  }
}