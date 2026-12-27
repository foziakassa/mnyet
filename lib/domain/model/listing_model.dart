class ListingImageModel {
  const ListingImageModel({
    required this.url,
    required this.publicId,
  });

  final String url;
  final String publicId;

  factory ListingImageModel.fromJson(Map<String, dynamic> json) {
    return ListingImageModel(
      url: json['url'] as String? ?? '',
      publicId: json['publicId'] as String? ?? '',
    );
  }
}

class ListingServiceItemModel {
  const ListingServiceItemModel({
    this.id,
    required this.name,
    this.description,
    required this.minPrice,
    required this.maxPrice,
    this.currency = 'ETB',
  });

  final String? id;
  final String name;
  final String? description;
  final num minPrice;
  final num maxPrice;
  final String currency;

  factory ListingServiceItemModel.fromJson(Map<String, dynamic> json) {
    return ListingServiceItemModel(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      minPrice: json['minPrice'] as num? ?? 0,
      maxPrice: json['maxPrice'] as num? ?? 0,
      currency: json['currency'] as String? ?? 'ETB',
    );
  }

  Map<String, dynamic> toPayloadJson() {
    return {
      'name': name,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currency': currency,
    };
  }
}

class ListingModel {
  const ListingModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    this.subcategoryId,
    required this.name,
    required this.description,
    this.imageUrl,
    this.images = const [],
    required this.serviceLocation,
    this.serviceLocationDetails,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.services = const [],
  });

  final String id;
  final String userId;
  final String categoryId;
  final String? subcategoryId;
  final String name;
  final String description;
  final String? imageUrl;
  final List<ListingImageModel> images;
  final String serviceLocation;
  final dynamic serviceLocationDetails;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ListingServiceItemModel> services;

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final imagesList = rawImages is List
        ? rawImages
            .whereType<Map<String, dynamic>>()
            .map(ListingImageModel.fromJson)
            .toList()
        : <ListingImageModel>[];

    final rawServices = json['services'];
    final servicesList = rawServices is List
        ? rawServices
            .whereType<Map<String, dynamic>>()
            .map(ListingServiceItemModel.fromJson)
            .toList()
        : <ListingServiceItemModel>[];

    return ListingModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      subcategoryId: json['subcategoryId'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      images: imagesList,
      serviceLocation: json['serviceLocation'] as String? ?? '',
      serviceLocationDetails: json['serviceLocationDetails'],
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      services: servicesList,
    );
  }
}

class CreateListingResponseModel {
  const CreateListingResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool success;
  final String message;
  final ListingModel data;

  factory CreateListingResponseModel.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>? ?? {};
    return CreateListingResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: ListingModel.fromJson(dataMap),
    );
  }
}

class ListingsResponseModel {
  const ListingsResponseModel({
    required this.success,
    required this.message,
    required this.data,
    this.page,
    this.totalPages,
    this.total,
  });

  final bool success;
  final String message;
  final List<ListingModel> data;
  final int? page;
  final int? totalPages;
  final int? total;

  factory ListingsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    List<dynamic> rawList = const [];
    int? page;
    int? totalPages;
    int? total;

    if (rawData is List) {
      rawList = rawData;
    } else if (rawData is Map<String, dynamic>) {
      final nested =
          rawData['listings'] ??
          rawData['items'] ??
          rawData['data'] ??
          rawData['rows'];
      if (nested is List) {
        rawList = nested;
      }
      page = (rawData['page'] as num?)?.toInt();
      totalPages = (rawData['totalPages'] as num?)?.toInt();
      total = (rawData['total'] as num?)?.toInt();
    }

    final pagination = json['pagination'] ?? json['meta'];
    if (pagination is Map<String, dynamic>) {
      page ??= (pagination['page'] as num?)?.toInt();
      totalPages ??= (pagination['totalPages'] as num?)?.toInt();
      total ??= (pagination['total'] as num?)?.toInt();
    }

    final listings = rawList
        .whereType<Map<String, dynamic>>()
        .map(ListingModel.fromJson)
        .toList();

    return ListingsResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: listings,
      page: page,
      totalPages: totalPages,
      total: total,
    );
  }
}
