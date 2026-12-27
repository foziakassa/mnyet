import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/listing_event.dart';
import 'package:mnyet/domain/bloc/listing_state.dart';
import 'package:mnyet/domain/model/listing_model.dart';
import 'package:mnyet/repository/listing_repository.dart';
import 'package:mnyet/repository/user.dart';

class ListingBloc extends Bloc<ListingEvent, ListingState> {
  ListingBloc({ListingRepository? repository})
    : _repository = repository ?? listingRepository,
      super(const ListingState()) {
    on<ListingCreateRequested>(_onCreateRequested);
    on<ListingsByCategoryRequested>(_onListingsByCategoryRequested);
    on<ListingStatusReset>(_onStatusReset);
  }

  final ListingRepository _repository;

  Future<void> _onCreateRequested(
    ListingCreateRequested event,
    Emitter<ListingState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ListingStatus.submitting,
        clearError: true,
        clearMessage: true,
      ),
    );
    try {
      final response = await _repository.createListing(
        categoryId: event.categoryId,
        subcategoryId: event.subcategoryId,
        name: event.name,
        description: event.description,
        serviceLocation: event.serviceLocation,
        services: event.services,
        images: event.images,
      );

      final updatedListings = state.activeCategoryId == response.data.categoryId
          ? [response.data, ...state.listings]
          : state.listings;

      emit(
        state.copyWith(
          status: ListingStatus.success,
          createdListing: response.data,
          listings: updatedListings,
          message: response.message.isNotEmpty
              ? response.message
              : 'Listing created successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ListingStatus.failure,
          errorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  Future<void> _onListingsByCategoryRequested(
    ListingsByCategoryRequested event,
    Emitter<ListingState> emit,
  ) async {
    final isFirstPage = event.page <= 1;
    final isSameCategory = state.activeCategoryId == event.categoryId;

    emit(
      state.copyWith(
        activeCategoryId: event.categoryId,
        listings: (isFirstPage && !isSameCategory) ? const [] : state.listings,
        isLoadingListings: isFirstPage,
        isLoadingMore: !isFirstPage,
        clearListingsError: true,
      ),
    );

    try {
      final response = await _repository.getListings(
        categoryId: event.categoryId,
        isActive: event.isActive,
        page: event.page,
        limit: event.limit,
      );

      final fetched = response.data;
      final List<ListingModel> combined = isFirstPage
          ? fetched
          : [...state.listings, ...fetched];

      final hasMore = response.totalPages != null
          ? event.page < response.totalPages!
          : fetched.length >= event.limit;

      emit(
        state.copyWith(
          activeCategoryId: event.categoryId,
          listings: combined,
          isLoadingListings: false,
          isLoadingMore: false,
          currentPage: event.page,
          hasMore: hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingListings: false,
          isLoadingMore: false,
          listingsErrorMessage: getErrorMessage(e),
        ),
      );
    }
  }

  void _onStatusReset(
    ListingStatusReset event,
    Emitter<ListingState> emit,
  ) {
    emit(
      state.copyWith(
        status: ListingStatus.initial,
        clearCreatedListing: true,
        clearMessage: true,
        clearError: true,
      ),
    );
  }
}
