import 'package:dio/dio.dart';
import 'auth_interceptor.dart';
import 'error_interceptor.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio _dio;
  String? _authToken;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _initializeDio();
  }

  void _initializeDio() {
    final baseOptions = BaseOptions(
      baseUrl: 'https://api.whitelineglobal.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(baseOptions);

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor(this));
    _dio.interceptors.add(ErrorInterceptor());
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseBody: true,
      ),
    );
  }

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  String? getAuthToken() => _authToken;

  // API Methods
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      return await _dio.get(path, queryParameters: queryParams);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> patch(String path, {dynamic data}) async {
    try {
      return await _dio.patch(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Response> delete(String path, {dynamic data}) async {
    try {
      return await _dio.delete(path, data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
}

ApiMessageException _handleDioError(DioException e) {
  String message = 'Something went wrong';

  // Extract backend message if available
  final data = e.response?.data;
  if (data is Map<String, dynamic> && data['message'] != null) {
    message = data['message'].toString();
  } else if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout) {
    message = 'Connection timed out. Please try again.';
  } else if (e.type == DioExceptionType.connectionError) {
    message = 'No internet connection.';
  } else if (e.type == DioExceptionType.cancel) {
    message = 'Request cancelled.';
  }

  return ApiMessageException(message);
}

class ApiMessageException implements Exception {
  final String message;
  const ApiMessageException(this.message);
  @override
  String toString() => message; // no "Exception:" prefix
}
