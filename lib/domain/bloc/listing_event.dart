import 'package:image_picker/image_picker.dart';
import 'package:mnyet/domain/model/listing_model.dart';

sealed class ListingEvent {
  const ListingEvent();
}

final class ListingCreateRequested extends ListingEvent {
  const ListingCreateRequested({
    required this.categoryId,
    this.subcategoryId,
    required this.name,
    required this.description,
    required this.serviceLocation,
    required this.services,
    required this.images,
  });

  final String categoryId;
  final String? subcategoryId;
  final String name;
  final String description;
  final String serviceLocation;
  final List<ListingServiceItemModel> services;
  final List<XFile> images;
}

final class ListingStatusReset extends ListingEvent {
  const ListingStatusReset();
}
