import 'package:flutter/material.dart';
import './api_client.dart';
import '../domain/model/category_model.dart';
import '../shared/constant/network.dart';

class CategoryApiService {
  const CategoryApiService();

  Future<List<CategoryModel>> getCategories({String parentId = 'root'}) async {
    final response = await ApiClient.get<Map<String, dynamic>>(
      ApiEndpoints.categories,
      queryParameters: {'parentId': parentId},
    );

    final responseData = response.data;
    if (responseData == null) {
      throw Exception('Empty response while fetching categories');
    }

    final parsed = CategoriesResponseModel.fromJson(responseData);
    if (!parsed.success) {
      throw Exception(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Failed to fetch categories',
      );
    }

    return parsed.data;
  }
}

class CategoryRepository {
  final CategoryApiService _apiService;
  List<CategoryModel> cachedCategories = const [];

  CategoryRepository({CategoryApiService? apiService})
    : _apiService = apiService ?? const CategoryApiService();

  Future<List<CategoryModel>> fetchCategories({
    String parentId = 'root',
  }) async {
    final categories = await _apiService.getCategories(parentId: parentId);
    if (parentId == 'root') {
      cachedCategories = categories;
    }
    return categories;
  }
}

final categoryApiService = const CategoryApiService();
final categoryRepository = CategoryRepository();

IconData categoryIcon(String name) {
  final key = name.trim().toLowerCase();
  if (key.contains('car')) return Icons.directions_car_outlined;
  if (key.contains('cloth')) return Icons.checkroom_outlined;
  if (key.contains('electron')) return Icons.devices_other_outlined;
  if (key.contains('food')) return Icons.restaurant_outlined;
  if (key.contains('beauty') || key.contains('spa')) return Icons.spa_outlined;
  if (key.contains('hotel') || key.contains('rest')) return Icons.hotel_outlined;
  if (key.contains('art') || key.contains('craft')) return Icons.palette_outlined;
  if (key.contains('event')) return Icons.event_outlined;
  if (key.contains('cin') || key.contains('movie')) return Icons.movie_outlined;
  return Icons.category_outlined;
}
