class ServicePriceItem {
  const ServicePriceItem({
    required this.name,
    required this.minPrice,
    required this.maxPrice,
  });

  final String name;
  final double minPrice;
  final double maxPrice;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
    };
  }
}

class SellerPostModel {
  const SellerPostModel({
    required this.name,
    required this.locationAddress,
    this.latitude,
    this.longitude,
    required this.serviceOrShopName,
    required this.items,
    required this.description,
    required this.imagePaths,
  });

  final String name;
  final String locationAddress;
  final double? latitude;
  final double? longitude;
  final String serviceOrShopName;
  final List<ServicePriceItem> items;
  final String description;
  final List<String> imagePaths;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': {
        'address': locationAddress,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
      'serviceOrShopName': serviceOrShopName,
      'items': items.map((item) => item.toJson()).toList(),
      'description': description,
      'images': imagePaths,
    };
  }
}
