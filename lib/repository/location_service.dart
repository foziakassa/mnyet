import 'package:dio/dio.dart';
import '../repository/app_config.dart';

class LocationSuggestion {
  const LocationSuggestion({
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });

  final String displayName;
  final double latitude;
  final double longitude;
}

class LocationService {
  LocationService._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'mnYetApp/1.0',
      },
    ),
  );

  static Future<List<LocationSuggestion>> searchLocations(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final apiKey = AppConfig.googleMapsApiKey;
    if (apiKey != null) {
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          'https://maps.googleapis.com/maps/api/geocode/json',
          queryParameters: {
            'address': trimmed,
            'components': 'country:ET',
            'region': 'et',
            'key': apiKey,
          },
        );
        final results = response.data?['results'];
        if (results is List && results.isNotEmpty) {
          return results
              .whereType<Map<String, dynamic>>()
              .map((item) {
                final geometry = item['geometry'] as Map<String, dynamic>?;
                final loc = geometry?['location'] as Map<String, dynamic>?;
                final lat = (loc?['lat'] as num?)?.toDouble();
                final lng = (loc?['lng'] as num?)?.toDouble();
                final address = item['formatted_address'] as String? ?? '';
                if (lat == null || lng == null || address.isEmpty) return null;
                return LocationSuggestion(
                  displayName: address,
                  latitude: lat,
                  longitude: lng,
                );
              })
              .whereType<LocationSuggestion>()
              .toList();
        }
      } catch (_) {
        // Fall back to OpenStreetMap Nominatim when Google Geocoding fails
      }
    }

    try {
      final response = await _dio.get<List<dynamic>>(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'q': trimmed,
          'countrycodes': 'et',
          'format': 'json',
          'limit': 5,
        },
      );
      final list = response.data ?? const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final lat = double.tryParse(item['lat']?.toString() ?? '');
            final lng = double.tryParse(item['lon']?.toString() ?? '');
            final name = item['display_name']?.toString() ?? '';
            if (lat == null || lng == null || name.isEmpty) return null;
            return LocationSuggestion(
              displayName: name,
              latitude: lat,
              longitude: lng,
            );
          })
          .whereType<LocationSuggestion>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<String> reverseGeocode(double lat, double lng) async {
    final fallback = '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
    final apiKey = AppConfig.googleMapsApiKey;

    if (apiKey != null) {
      try {
        final response = await _dio.get<Map<String, dynamic>>(
          'https://maps.googleapis.com/maps/api/geocode/json',
          queryParameters: {
            'latlng': '$lat,$lng',
            'key': apiKey,
          },
        );
        final results = response.data?['results'];
        if (results is List && results.isNotEmpty) {
          final first = results.first;
          if (first is Map<String, dynamic>) {
            final address = first['formatted_address']?.toString();
            if (address != null && address.isNotEmpty) return address;
          }
        }
      } catch (_) {
        // Fall back to Nominatim
      }
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'lat': lat,
          'lon': lng,
          'format': 'json',
        },
      );
      final displayName = response.data?['display_name']?.toString();
      if (displayName != null && displayName.isNotEmpty) {
        return displayName;
      }
    } catch (_) {
      // Return coordinate fallback
    }

    return fallback;
  }
}
