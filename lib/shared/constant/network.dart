class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = 'users';
  static const String login = 'login';
  static const String refreshToken = 'refresh-token';
  static const String logout = 'logout';

  // Users
  static const String me = 'users/me';
  static const String updatePassword = 'users/me/password';
  static const String users = 'users';

  // Categories
  static const String categories = 'categories';

  // Listings
  static const String listings = 'listings';
}
