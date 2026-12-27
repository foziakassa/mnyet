import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mnyet/domain/bloc/location_search_event.dart';
import 'package:mnyet/domain/bloc/location_search_state.dart';
import 'package:mnyet/repository/location_service.dart';

class LocationSearchBloc
    extends Bloc<LocationSearchEvent, LocationSearchState> {
  LocationSearchBloc() : super(const LocationSearchState()) {
    on<LocationQueryChanged>(_onQueryChanged);
    on<LocationReverseGeocodeRequested>(_onReverseGeocodeRequested);
    on<LocationSearchCleared>(_onCleared);
  }

  int _searchToken = 0;

  Future<void> _onQueryChanged(
    LocationQueryChanged event,
    Emitter<LocationSearchState> emit,
  ) async {
    final token = ++_searchToken;
    final trimmed = event.query.trim();
    if (trimmed.length < 2) {
      emit(state.copyWith(suggestions: const [], isSearching: false));
      return;
    }

    await Future.delayed(const Duration(milliseconds: 400));
    if (token != _searchToken || isClosed) return;

    emit(state.copyWith(isSearching: true));
    final results = await LocationService.searchLocations(trimmed);
    if (token != _searchToken || isClosed) return;

    emit(state.copyWith(suggestions: results, isSearching: false));
  }

  Future<void> _onReverseGeocodeRequested(
    LocationReverseGeocodeRequested event,
    Emitter<LocationSearchState> emit,
  ) async {
    emit(
      state.copyWith(
        suggestions: const [],
        isResolvingAddress: true,
        clearResolvedAddress: true,
      ),
    );
    final address = await LocationService.reverseGeocode(
      event.latitude,
      event.longitude,
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        isResolvingAddress: false,
        resolvedAddress: address,
      ),
    );
  }

  void _onCleared(
    LocationSearchCleared event,
    Emitter<LocationSearchState> emit,
  ) {
    _searchToken++;
    emit(
      state.copyWith(
        suggestions: const [],
        isSearching: false,
        isResolvingAddress: false,
        clearResolvedAddress: true,
      ),
    );
  }
}
