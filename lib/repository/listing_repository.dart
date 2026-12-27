import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import './api_client.dart';
import '../domain/model/listing_model.dart';
import '../shared/constant/network.dart';

class ListingApiService {
  const ListingApiService();

  DioMediaType _imageMediaType(String filenameOrPath) {
    final lower = filenameOrPath.toLowerCase();
    if (lower.endsWith('.png')) return DioMediaType('image', 'png');
    if (lower.endsWith('.webp')) return DioMediaType('image', 'webp');
    if (lower.endsWith('.gif')) return DioMediaType('image', 'gif');
    return DioMediaType('image', 'jpeg');
  }

  Future<CreateListingResponseModel> createListing({
    required String categoryId,
    String? subcategoryId,
    required String name,
    required String description,
    required String serviceLocation,
    required List<ListingServiceItemModel> services,
    required List<XFile> images,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('categoryId', categoryId));
    if (subcategoryId != null && subcategoryId.isNotEmpty) {
      formData.fields.add(MapEntry('subcategoryId', subcategoryId));
    }
    formData.fields.addAll([
      MapEntry('name', name.trim()),
      MapEntry('description', description.trim()),
      MapEntry(
        'services',
        jsonEncode(services.map((item) => item.toPayloadJson()).toList()),
      ),
      MapEntry('serviceLocation', serviceLocation.trim()),
    ]);

    for (final img in images) {
      final filename = img.name.isNotEmpty
          ? img.name
          : 'listing_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final mediaType = _imageMediaType(filename);

      final multipartFile = kIsWeb
          ? MultipartFile.fromBytes(
              await img.readAsBytes(),
              filename: filename,
              contentType: mediaType,
            )
          : await MultipartFile.fromFile(
              img.path,
              filename: filename,
              contentType: mediaType,
            );

      formData.files.add(MapEntry('image', multipartFile));
    }

    final response = await ApiClient.post<Map<String, dynamic>>(
      ApiEndpoints.listings,
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );

    final responseData = response.data;
    if (responseData == null) {
      throw Exception('Empty response from server');
    }

    final parsed = CreateListingResponseModel.fromJson(responseData);
    if (!parsed.success) {
      throw Exception(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Failed to create listing',
      );
    }

    return parsed;
  }

  Future<ListingsResponseModel> getListings({
    required String categoryId,
    bool isActive = true,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get<Map<String, dynamic>>(
      ApiEndpoints.listings,
      queryParameters: {
        'categoryId': categoryId,
        'isActive': isActive,
        'page': page,
        'limit': limit,
      },
    );

    final responseData = response.data;
    if (responseData == null) {
      throw Exception('Empty response while fetching listings');
    }

    final parsed = ListingsResponseModel.fromJson(responseData);
    if (!parsed.success) {
      throw Exception(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Failed to fetch listings',
      );
    }

    return parsed;
  }
}

class ListingRepository {
  final ListingApiService _apiService;

  ListingRepository({ListingApiService? apiService})
    : _apiService = apiService ?? const ListingApiService();

  Future<CreateListingResponseModel> createListing({
    required String categoryId,
    String? subcategoryId,
    required String name,
    required String description,
    required String serviceLocation,
    required List<ListingServiceItemModel> services,
    required List<XFile> images,
  }) {
    return _apiService.createListing(
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      name: name,
      description: description,
      serviceLocation: serviceLocation,
      services: services,
      images: images,
    );
  }

  Future<ListingsResponseModel> getListings({
    required String categoryId,
    bool isActive = true,
    int page = 1,
    int limit = 20,
  }) {
    return _apiService.getListings(
      categoryId: categoryId,
      isActive: isActive,
      page: page,
      limit: limit,
    );
  }
}

final listingApiService = const ListingApiService();
final listingRepository = ListingRepository();
