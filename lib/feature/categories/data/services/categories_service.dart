import 'package:spendly/core/services/api_client.dart';
import 'package:spendly/core/services/app_exception.dart';

/// Raw Supabase calls for the categories table. Returns JSON only.
class CategoriesService {
  CategoriesService(this._api);

  final ApiClient _api;

  /// System categories (user_id null) and the user's own, allowed by RLS.
  Future<List<Map<String, dynamic>>> getCategories() async {
    final dynamic json = await _api.get(
      '/rest/v1/categories',
      query: {
        'select': 'id,user_id,name,icon,color,type',
        'order': 'name.asc',
      },
    );
    if (json is! List) {
      throw const ServerException('Unexpected server response.');
    }
    return json.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createCategory({
    required String userId,
    required String name,
    required String icon,
    required String color,
    required String type,
  }) async {
    final dynamic json = await _api.post(
      '/rest/v1/categories',
      body: {
        'user_id': userId,
        'name': name,
        'icon': icon,
        'color': color,
        'type': type,
      },
    );
    return _firstRow(json, 'Could not create the category.');
  }

  Future<Map<String, dynamic>> updateName(String id, String name) async {
    final dynamic json = await _api.patch(
      '/rest/v1/categories',
      query: {'id': 'eq.$id'},
      body: {'name': name},
    );
    // RLS matches zero rows when the update is not allowed.
    return _firstRow(json, 'Could not update this category.');
  }

  Future<void> deleteCategory(String id) async {
    final dynamic json = await _api.delete(
      '/rest/v1/categories',
      query: {'id': 'eq.$id'},
      // Ask PostgREST to return the deleted row so we can verify it.
      headers: {'Prefer': 'return=representation'},
    );
    if (json is! List || json.isEmpty) {
      throw const ServerException('Could not delete this category.');
    }
  }

  Map<String, dynamic> _firstRow(dynamic json, String errorMessage) {
    if (json is List && json.isNotEmpty && json.first is Map<String, dynamic>) {
      return json.first as Map<String, dynamic>;
    }
    throw ServerException(errorMessage);
  }
}