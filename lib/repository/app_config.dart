import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static String get apiBaseUrl {
    final value = dotenv.maybeGet('API_BASE_URL');

    if (value == null || value.trim().isEmpty) {
      throw Exception('API_BASE_URL is missing in .env');
    }

    return value.trim();
  }

  static String? get googleMapsApiKey {
    final value = dotenv.maybeGet('GOOGLE_MAPS_API_KEY')?.trim();
    if (value == null || value.isEmpty || value == 'YOUR_GOOGLE_MAPS_API_KEY') {
      return null;
    }
    return value;
  }
}
