import 'package:mnyet/domain/model/listing_model.dart';

enum ListingStatus { initial, submitting, success, failure }

class ListingState {
  const ListingState({
    this.status = ListingStatus.initial,
    this.createdListing,
    this.message,
    this.errorMessage,
  });

  final ListingStatus status;
  final ListingModel? createdListing;
  final String? message;
  final String? errorMessage;

  bool get isSubmitting => status == ListingStatus.submitting;

  ListingState copyWith({
    ListingStatus? status,
    ListingModel? createdListing,
    bool clearCreatedListing = false,
    String? message,
    bool clearMessage = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ListingState(
      status: status ?? this.status,
      createdListing:
          clearCreatedListing ? null : (createdListing ?? this.createdListing),
      message: clearMessage ? null : (message ?? this.message),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
