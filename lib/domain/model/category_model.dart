class CategoryModel {
  const CategoryModel({
    required this.id,
    this.parentId,
    required this.name,
    this.description = '',
    this.isActive = true,
    this.listingCount,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? parentId;
  final String name;
  final String description;
  final bool isActive;
  final int? listingCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final countObj = json['_count'];
    final rawCount =
        json['listingCount'] ??
        json['listingsCount'] ??
        (countObj is Map<String, dynamic> ? countObj['listings'] : null);

    return CategoryModel(
      id: json['id'] as String? ?? '',
      parentId: json['parentId'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      listingCount: (rawCount as num?)?.toInt(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentId': parentId,
      'name': name,
      'description': description,
      'isActive': isActive,
      if (listingCount != null) 'listingCount': listingCount,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  CategoryModel copyWith({
    String? id,
    String? parentId,
    String? name,
    String? description,
    bool? isActive,
    int? listingCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      listingCount: listingCount ?? this.listingCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CategoriesResponseModel {
  const CategoriesResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool success;
  final String message;
  final List<CategoryModel> data;

  factory CategoriesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final categories = rawList is List
        ? rawList
              .whereType<Map<String, dynamic>>()
              .map(CategoryModel.fromJson)
              .toList()
        : <CategoryModel>[];

    return CategoriesResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: categories,
    );
  }
}
