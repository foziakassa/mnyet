import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import './api_client.dart';
import './token_storage.dart';
import '../domain/model/auth_response_model.dart';
import '../domain/model/user_model.dart';
import '../shared/constant/network.dart';

enum UserRole { marketer, buyer, seller }

class AuthApiService {
  const AuthApiService();

  String _normalizeRole(String role) {
    final lower = role.toLowerCase();
    return (lower == 'marketer' || lower == 'seller') ? 'seller' : 'buyer';
  }

  Future<UserModel> createUser({
    required String fullName,
    required String phone,
    required String password,
    String role = 'buyer',
  }) async {
    // Map marketer -> seller for backend API compatibility
    final backendRole = _normalizeRole(role);

    final response = await ApiClient.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: {
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'password': password,
        'role': backendRole,
      },
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw Exception(response.data?['message'] ?? 'Failed to create user');
    }

    return UserModel.fromJson(data);
  }

  Future<AuthResponseModel> login({
    required String phone,
    required String password,
  }) async {
    final response = await ApiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'phone': phone.trim(),
        'password': password,
      },
    );

    final responseData = response.data;
    if (responseData == null) {
      throw Exception('Empty login response from server');
    }

    final authModel = AuthResponseModel.fromJson(responseData);
    if (authModel.accessToken.isNotEmpty) {
      await TokenStorage.saveTokens(
        accessToken: authModel.accessToken,
        refreshToken: authModel.refreshToken,
      );
      await TokenStorage.saveUser(authModel.user);
    }
    return authModel;
  }

  Future<UserModel> getMe() async {
    final response = await ApiClient.get<Map<String, dynamic>>(
      ApiEndpoints.me,
    );

    final data = response.data?['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw Exception(response.data?['message'] ?? 'Failed to fetch user profile');
    }

    final user = UserModel.fromJson(data);
    await TokenStorage.saveUser(user);
    return user;
  }

  Future<UserModel> updateMe({
    required String fullName,
    required String phone,
    String? password,
    String role = 'buyer',
  }) async {
    final backendRole = _normalizeRole(role);
    final payload = <String, dynamic>{
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      if (password != null && password.isNotEmpty) 'password': password,
      'role': backendRole,
    };

    final response = await ApiClient.put<Map<String, dynamic>>(
      ApiEndpoints.me,
      data: payload,
    );

    final rawData = response.data;
    final dataField = rawData?['data'];
    Map<String, dynamic>? userMap;
    if (dataField is Map<String, dynamic>) {
      userMap = dataField['user'] is Map<String, dynamic>
          ? dataField['user'] as Map<String, dynamic>
          : dataField;
    } else if (rawData != null && rawData.containsKey('fullName')) {
      userMap = rawData;
    }

    if (userMap == null) {
      throw Exception(rawData?['message'] ?? 'Failed to update profile');
    }

    final user = UserModel.fromJson(userMap);
    await TokenStorage.saveUser(user);
    return user;
  }

  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await ApiClient.patch<Map<String, dynamic>>(
      ApiEndpoints.updatePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );

    final responseData = response.data;
    if (responseData != null && responseData['success'] == false) {
      throw Exception(responseData['message'] ?? 'Failed to update password');
    }

    return responseData?['message']?.toString() ??
        'Password updated successfully';
  }

  Future<AuthResponseModel> refreshToken() async {
    final currentRefreshToken = await TokenStorage.getRefreshToken();
    if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
      throw Exception('No refresh token available');
    }

    final response = await ApiClient.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {'refreshToken': currentRefreshToken},
    );

    final responseData = response.data;
    if (responseData == null) {
      throw Exception('Empty response from refresh token');
    }

    final authModel = AuthResponseModel.fromJson(responseData);
    if (authModel.accessToken.isNotEmpty) {
      await TokenStorage.saveTokens(
        accessToken: authModel.accessToken,
        refreshToken: authModel.refreshToken.isNotEmpty ? authModel.refreshToken : currentRefreshToken,
      );
    }
    return authModel;
  }

  Future<void> logout() async {
    final refreshToken = await TokenStorage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await ApiClient.post<Map<String, dynamic>>(
          ApiEndpoints.logout,
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Ignore network errors on logout
    } finally {
      await TokenStorage.clear();
    }
  }
}

class UserRepository {
  final AuthApiService _apiService;
  final ValueNotifier<UserModel?> userNotifier = ValueNotifier<UserModel?>(null);

  UserModel? get currentUser => userNotifier.value;
  set currentUser(UserModel? user) => userNotifier.value = user;

  UserRepository({AuthApiService? apiService})
      : _apiService = apiService ?? const AuthApiService();

  Future<void> init() async {
    currentUser = await TokenStorage.getSavedUser();
  }

  Future<UserModel> signUp({
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    required String password,
  }) async {
    final user = await _apiService.createUser(
      fullName: fullName,
      phone: phoneNumber,
      password: password,
      role: role == UserRole.buyer ? 'buyer' : 'seller',
    );
    currentUser = user;
    return user;
  }

  Future<AuthResponseModel> login({
    required String phone,
    required String password,
  }) async {
    final auth = await _apiService.login(
      phone: phone,
      password: password,
    );
    currentUser = auth.user;
    return auth;
  }

  Future<UserModel> fetchMe() async {
    final user = await _apiService.getMe();
    currentUser = user;
    return user;
  }

  Future<UserModel> updateProfile({
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? password,
  }) async {
    final user = await _apiService.updateMe(
      fullName: fullName,
      phone: phoneNumber,
      password: password,
      role: role == UserRole.buyer ? 'buyer' : 'seller',
    );
    currentUser = user;
    return user;
  }

  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _apiService.updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() async {
    await _apiService.logout();
    currentUser = null;
  }
}

final authApiService = const AuthApiService();
final userRepository = UserRepository();

String getErrorMessage(dynamic error) {
  if (error is DioException) {
    final responseData = error.response?.data;
    if (responseData is Map<String, dynamic>) {
      if (responseData['errors'] is List) {
        final errs = (responseData['errors'] as List)
            .map((e) => e is Map ? e['message']?.toString() : e.toString())
            .whereType<String>()
            .toList();
        if (errs.isNotEmpty) return errs.join('\n');
      }
      if (responseData['message'] != null) {
        return responseData['message'].toString();
      }
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Please try again.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Cannot connect to server. Check your internet connection.';
    }
    if (error.response?.statusCode == 401) {
      return 'Invalid credentials or session expired.';
    }
  }
  return error.toString().replaceFirst('Exception: ', '');
}
