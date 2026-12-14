import 'dart:async';
import 'package:dio/dio.dart';
import './app_config.dart';
import './token_storage.dart';
import '../shared/constant/network.dart';

class ApiClient {
  ApiClient._();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  )..interceptors.add(_authInterceptor());

  static Dio get dio => _dio;

  // Separate Dio instance for token refresh to avoid interceptor recursion
  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  static Completer<String?>? _refreshCompleter;

  static Interceptor _authInterceptor() {
    return QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) async {
        final statusCode = error.response?.statusCode;
        final path = error.requestOptions.path;
        final isAuthEndpoint = path.contains(ApiEndpoints.login) ||
            path.contains(ApiEndpoints.refreshToken) ||
            path.contains(ApiEndpoints.logout) ||
            path == ApiEndpoints.register ||
            path.endsWith('/${ApiEndpoints.register}');

        if (statusCode == 401 && !isAuthEndpoint) {
          final isAlreadyRetried = error.requestOptions.extra['retried'] == true;
          if (isAlreadyRetried) {
            handler.next(error);
            return;
          }

          try {
            final newAccessToken = await _handleTokenRefresh();
            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              final requestOptions = error.requestOptions;
              requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
              requestOptions.extra['retried'] = true;

              final retryResponse = await _dio.fetch(requestOptions);
              return handler.resolve(retryResponse);
            }
          } catch (_) {
            await TokenStorage.clear();
          }
        }

        handler.next(error);
      },
    );
  }

  static Future<String?> _handleTokenRefresh() async {
    // If a refresh is already in progress, await its result
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await TokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        throw Exception('No refresh token available');
      }

      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data?['data'] as Map<String, dynamic>?;
      final newAccessToken = data?['accessToken'] as String? ?? data?['token'] as String?;
      final newRefreshToken = data?['refreshToken'] as String?;

      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        await TokenStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken ?? refreshToken,
        );
        _refreshCompleter?.complete(newAccessToken);
        return newAccessToken;
      } else {
        throw Exception('Refresh token response missing access token');
      }
    } catch (e) {
      await TokenStorage.clear();
      _refreshCompleter?.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  static Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  static Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  static Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  static Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
