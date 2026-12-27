sealed class LocationSearchEvent {
  const LocationSearchEvent();
}

final class LocationQueryChanged extends LocationSearchEvent {
  const LocationQueryChanged(this.query);

  final String query;
}

final class LocationReverseGeocodeRequested extends LocationSearchEvent {
  const LocationReverseGeocodeRequested({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

final class LocationSearchCleared extends LocationSearchEvent {
  const LocationSearchCleared();
}
