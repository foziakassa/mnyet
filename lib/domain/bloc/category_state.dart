import 'package:mnyet/domain/model/category_model.dart';

class CategoryState {
  const CategoryState({
    this.categories = const [],
    this.subcategories = const [],
    this.isLoadingCategories = false,
    this.isLoadingSubcategories = false,
    this.errorMessage,
    this.subcategoryError,
  });

  final List<CategoryModel> categories;
  final List<CategoryModel> subcategories;
  final bool isLoadingCategories;
  final bool isLoadingSubcategories;
  final String? errorMessage;
  final String? subcategoryError;

  CategoryState copyWith({
    List<CategoryModel>? categories,
    List<CategoryModel>? subcategories,
    bool? isLoadingCategories,
    bool? isLoadingSubcategories,
    String? errorMessage,
    bool clearError = false,
    String? subcategoryError,
    bool clearSubcategoryError = false,
  }) {
    return CategoryState(
      categories: categories ?? this.categories,
      subcategories: subcategories ?? this.subcategories,
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      isLoadingSubcategories:
          isLoadingSubcategories ?? this.isLoadingSubcategories,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      subcategoryError: clearSubcategoryError
          ? null
          : (subcategoryError ?? this.subcategoryError),
    );
  }
}
