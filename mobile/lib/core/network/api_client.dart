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
    dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl ?? AppConfig.instance.apiBaseUrl,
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
      final message = data['message'] as String? ?? 'An unexpected server error occurred';
      final errors = data['errors'] as Map<String, dynamic>?;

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

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.get<T>(path, queryParameters: queryParameters, options: options);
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

    return await dio.post<T>(path, data: data, queryParameters: queryParameters, options: effectiveOptions);
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.put<T>(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.patch<T>(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio.delete<T>(path, data: data, queryParameters: queryParameters, options: options);
  }
}
