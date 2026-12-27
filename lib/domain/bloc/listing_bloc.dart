import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/listing_event.dart';
import 'package:mnyet/domain/bloc/listing_state.dart';
import 'package:mnyet/repository/listing_repository.dart';
import 'package:mnyet/repository/user.dart';

class ListingBloc extends Bloc<ListingEvent, ListingState> {
  ListingBloc({ListingRepository? repository})
    : _repository = repository ?? listingRepository,
      super(const ListingState()) {
    on<ListingCreateRequested>(_onCreateRequested);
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
      emit(
        state.copyWith(
          status: ListingStatus.success,
          createdListing: response.data,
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

  void _onStatusReset(
    ListingStatusReset event,
    Emitter<ListingState> emit,
  ) {
    emit(const ListingState());
  }
}
