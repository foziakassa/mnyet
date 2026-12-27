import 'package:mnyet/domain/model/listing_model.dart';

enum ListingStatus { initial, submitting, success, failure }

class ListingState {
  const ListingState({
    this.status = ListingStatus.initial,
    this.createdListing,
    this.message,
    this.errorMessage,
    this.listings = const [],
    this.activeCategoryId,
    this.isLoadingListings = false,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.hasMore = false,
    this.listingsErrorMessage,
  });

  final ListingStatus status;
  final ListingModel? createdListing;
  final String? message;
  final String? errorMessage;

  final List<ListingModel> listings;
  final String? activeCategoryId;
  final bool isLoadingListings;
  final bool isLoadingMore;
  final int currentPage;
  final bool hasMore;
  final String? listingsErrorMessage;

  bool get isSubmitting => status == ListingStatus.submitting;

  ListingState copyWith({
    ListingStatus? status,
    ListingModel? createdListing,
    bool clearCreatedListing = false,
    String? message,
    bool clearMessage = false,
    String? errorMessage,
    bool clearError = false,
    List<ListingModel>? listings,
    String? activeCategoryId,
    bool? isLoadingListings,
    bool? isLoadingMore,
    int? currentPage,
    bool? hasMore,
    String? listingsErrorMessage,
    bool clearListingsError = false,
  }) {
    return ListingState(
      status: status ?? this.status,
      createdListing:
          clearCreatedListing ? null : (createdListing ?? this.createdListing),
      message: clearMessage ? null : (message ?? this.message),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      listings: listings ?? this.listings,
      activeCategoryId: activeCategoryId ?? this.activeCategoryId,
      isLoadingListings: isLoadingListings ?? this.isLoadingListings,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      listingsErrorMessage: clearListingsError
          ? null
          : (listingsErrorMessage ?? this.listingsErrorMessage),
    );
  }
}
