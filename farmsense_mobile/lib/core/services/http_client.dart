import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

/// HTTP Client service for API communication
class HttpClient {
  late Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger = Logger();

  HttpClient({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage {
    _initializeDio();
  }
  
  // Expose Dio for repositories that need direct access
  Dio get dio => _dio;

  // Lock to prevent multiple refresh attempts
  bool _isRefreshing = false;

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: Duration(seconds: AppConstants.connectTimeout),
        receiveTimeout: Duration(seconds: AppConstants.receiveTimeout),
        sendTimeout: Duration(seconds: AppConstants.sendTimeout),
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
        onResponse: _onResponse,
      ),
    );
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    _logger.d('REQUEST => PATH: ${options.path}, METHOD: ${options.method}');

    // Add JWT token to header if available
    final token = await _secureStorage.read(key: AppConstants.tokenKey);
    if (token != null) {
      options.headers[AppConstants.authorizationHeader] =
          '${AppConstants.bearerPrefix}$token';
    }

    return handler.next(options);
  }

  void _onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.d(
      'RESPONSE => STATUS: ${response.statusCode}, PATH: ${response.requestOptions.path}',
    );
    return handler.next(response);
  }

  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    _logger.e(
      'ERROR => PATH: ${err.requestOptions.path}, MESSAGE: ${err.message}',
    );
    if (err.response?.data != null) {
      _logger.e('ERROR BODY: ${err.response?.data}');
    }

    // Handle token refresh on 401 Unauthorized
    if (err.response?.statusCode == 401) {
      final refreshToken = await getRefreshToken();
      
      if (refreshToken == null) {
        _logger.w('No refresh token available. Logging out.');
        await clearToken();
        return handler.next(err);
      }

      // If we are already refreshing, queue this request
      if (_isRefreshing) {
        return handler.next(err);
      }

      _logger.i('Token expired, attempting refresh...');
      _isRefreshing = true;

      try {
        final newAccessToken = await _refreshToken(refreshToken);
        _isRefreshing = false;

        if (newAccessToken != null) {
          _logger.i('Token refreshed successfully');
          // Retry the original request with new token
          final opts = err.requestOptions;
          
          // Update the header with the new token
          opts.headers[AppConstants.authorizationHeader] = '${AppConstants.bearerPrefix}$newAccessToken';
          
          try {
            final cloneReq = await _dio.request(
              opts.path,
              options: Options(
                method: opts.method,
                headers: opts.headers,
                extra: opts.extra,
                responseType: opts.responseType,
                contentType: opts.contentType,
                validateStatus: opts.validateStatus,
                receiveTimeout: opts.receiveTimeout,
                sendTimeout: opts.sendTimeout,
              ),
              data: opts.data,
              queryParameters: opts.queryParameters,
            );
            return handler.resolve(cloneReq);
          } catch (e) {
             _logger.e('Retry failed: $e');
             // Validate if the retry error is also 401, if so, force logout
             if (e is DioException && e.response?.statusCode == 401) {
                _logger.e('Retry also returned 401. Force logout.');
                await clearToken();
             }
             return handler.next(err);
          }
        } else {
           _logger.w('Refresh failed');
           await clearToken();
           return handler.next(err);
        }
      } catch (e) {
        _logger.e('Refresh exception: $e');
        _isRefreshing = false;
        await clearToken();
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
  
  Future<String?> _refreshToken(String refreshToken) async {
    try {
      // Make a call to refresh endpoint
      // We create a new Dio instance to avoid interceptor loops
      final tokenDio = Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          contentType: 'application/json',
          validateStatus: (status) => status! < 500,
        )
      );
      
      final response = await tokenDio.post('/auth/jwt/refresh/', data: {
        'refresh': refreshToken,
      });

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'];
        await setToken(newAccessToken);
        return newAccessToken;
      }
      return null;
    } catch (e) {
      _logger.e('Failed to refresh token: $e');
      return null;
    }
  }

  /// GET request
  Future<T> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic) converter,
    bool Function(int?)? validateStatus,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: validateStatus != null 
            ? Options(validateStatus: validateStatus) 
            : null,
      );
      return converter(response.data);
    } on DioException {
      rethrow;
    }
  }

  /// POST request
  Future<T> post<T>(
    String endpoint, {
    required dynamic data,
    required T Function(dynamic) converter,
  }) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return converter(response.data);
    } on DioException {
      rethrow;
    }
  }

  /// PUT request
  Future<T> put<T>(
    String endpoint, {
    required dynamic data,
    required T Function(dynamic) converter,
  }) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return converter(response.data);
    } on DioException {
      rethrow;
    }
  }

  /// DELETE request
  Future<T> delete<T>(
    String endpoint, {
    required T Function(dynamic) converter,
  }) async {
    try {
      final response = await _dio.delete(endpoint);
      return converter(response.data);
    } on DioException {
      rethrow;
    }
  }

  /// Set JWT token
  Future<void> setToken(String token) async {
    await _secureStorage.write(key: AppConstants.tokenKey, value: token);
  }

  /// Set Refresh token
  Future<void> setRefreshToken(String token) async {
    await _secureStorage.write(key: AppConstants.refreshTokenKey, value: token);
  }

  /// Get JWT token
  Future<String?> getToken() async {
    return await _secureStorage.read(key: AppConstants.tokenKey);
  }

  /// Get Refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: AppConstants.refreshTokenKey);
  }

  /// Clear token
  Future<void> clearToken() async {
    await _secureStorage.delete(key: AppConstants.tokenKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
  }

  /// Check if token exists
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
