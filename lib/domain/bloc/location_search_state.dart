import 'package:mnyet/repository/location_service.dart';

class LocationSearchState {
  const LocationSearchState({
    this.suggestions = const [],
    this.isSearching = false,
    this.isResolvingAddress = false,
    this.resolvedAddress,
  });

  final List<LocationSuggestion> suggestions;
  final bool isSearching;
  final bool isResolvingAddress;
  final String? resolvedAddress;

  LocationSearchState copyWith({
    List<LocationSuggestion>? suggestions,
    bool? isSearching,
    bool? isResolvingAddress,
    String? resolvedAddress,
    bool clearResolvedAddress = false,
  }) {
    return LocationSearchState(
      suggestions: suggestions ?? this.suggestions,
      isSearching: isSearching ?? this.isSearching,
      isResolvingAddress: isResolvingAddress ?? this.isResolvingAddress,
      resolvedAddress: clearResolvedAddress
          ? null
          : (resolvedAddress ?? this.resolvedAddress),
    );
  }
}
