import 'dart:io';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../errors/exceptions.dart';
import '../storage/secure_storage_service.dart';

class ApiClient {
  late final Dio dio;
  final SecureStorageService secureStorage;

  ApiClient({
    required this.secureStorage,
    Dio? customDio,
    String? baseUrl,
  }) {
    final rawBaseUrl = baseUrl ?? AppConfig.instance.apiBaseUrl;
    final normalizedBaseUrl = rawBaseUrl.endsWith('/') ? rawBaseUrl : '$rawBaseUrl/';

    dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: normalizedBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach auth token if available
          final token = await secureStorage.getAuthToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Attach guest ID if available
          final guestId = await secureStorage.getGuestId();
          if (guestId != null && guestId.isNotEmpty) {
            options.headers['X-Guest-Id'] = guestId;
          }

          // Attach current language header
          options.headers['Accept-Language'] = 'en';

          return handler.next(options);
        },
        onError: (DioException error, handler) {
          // Transform DioException into typed app exceptions
          final transformedError = _handleDioError(error);
          return handler.reject(transformedError);
        },
      ),
    );
  }

  DioException _handleDioError(DioException error) {
    if (error.error is SocketException ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return DioException(
        requestOptions: error.requestOptions,
        error: const NetworkException('Unable to connect to Cave X servers. Please check your connection.'),
      );
    }

    final response = error.response;
    if (response != null && response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      String message = data['message'] as String? ?? 'An unexpected server error occurred';
      final errors = data['errors'] as Map<String, dynamic>?;

      if (errors != null && errors.isNotEmpty) {
        final firstVal = errors.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          message = firstVal.first.toString();
        } else if (firstVal is String) {
          message = firstVal;
        }
      }

      return DioException(
        requestOptions: error.requestOptions,
        response: response,
        error: ServerException(
          message: message,
          statusCode: response.statusCode,
          errors: errors,
        ),
      );
    }

    return DioException(
      requestOptions: error.requestOptions,
      response: response,
      error: ServerException(
        message: error.message ?? 'Unknown server error',
        statusCode: response?.statusCode ?? 500,
      ),
    );
  }

  String _normalizePath(String path) {
    var p = path.trim();
    if (p.startsWith('/api/v1/')) {
      p = p.substring(8);
    } else if (p.startsWith('api/v1/')) {
      p = p.substring(7);
    } else if (p.startsWith('/v1/')) {
      p = p.substring(4);
    } else if (p.startsWith('v1/')) {
      p = p.substring(3);
    } else if (p.startsWith('/')) {
      p = p.substring(1);
    }
    return p;
  }

  Future<Response<T>> _execute<T>(Future<Response<T>> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      if (e.error is ServerException) {
        throw e.error as ServerException;
      }
      if (e.error is NetworkException) {
        throw e.error as NetworkException;
      }
      throw ServerException(
        message: e.message ?? 'Unknown server error',
        statusCode: e.response?.statusCode ?? 500,
      );
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _execute(() => dio.get<T>(_normalizePath(path), queryParameters: queryParameters, options: options));
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? idempotencyKey,
  }) async {
    final effectiveOptions = options ?? Options();
    if (idempotencyKey != null) {
      effectiveOptions.headers = {
        ...?effectiveOptions.headers,
        'Idempotency-Key': idempotencyKey,
      };
    }

    return _execute(() => dio.post<T>(_normalizePath(path), data: data, queryParameters: queryParameters, options: effectiveOptions));
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _execute(() => dio.put<T>(_normalizePath(path), data: data, queryParameters: queryParameters, options: options));
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _execute(() => dio.patch<T>(_normalizePath(path), data: data, queryParameters: queryParameters, options: options));
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _execute(() => dio.delete<T>(_normalizePath(path), data: data, queryParameters: queryParameters, options: options));
  }
}
