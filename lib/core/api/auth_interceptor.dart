// lib/core/interceptors/auth_interceptor.dart
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/core/service/dialog_service.dart';
import 'package:dio/dio.dart';
import 'api_client.dart';

class AuthInterceptor extends Interceptor {
  final ApiClient apiClient;
  final PrefsManager _prefs = PrefsManager();
  final DialogService _dialogService = DialogService();

  bool _isRefreshing = false;
  final List<
    ({
      RequestOptions options,
      ErrorInterceptorHandler handler,
      RequestInterceptorHandler? requestHandler,
    })
  >
  _failedRequests = [];

  AuthInterceptor(this.apiClient);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = apiClient.getAuthToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _handleTokenRefresh(err, handler);
    } else {
      handler.next(err);
    }
  }

  Future<void> _handleTokenRefresh(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      if (_isRefreshing) {
        _failedRequests.add((
          options: err.requestOptions,
          handler: handler,
          requestHandler: null,
        ));
        return;
      }

      _isRefreshing = true;

      final refreshToken = _prefs.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        _handleLogout(err, handler);
        return;
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: err.requestOptions.baseUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      try {
        final response = await dio.post(
          '/api/v1/auth/refresh',
          data: {'refresh_token': refreshToken},
        );

        if (response.statusCode == 200) {
          final newAccessToken =
              response.data['data']['access_token'] as String;
          final newRefreshToken =
              response.data['data']['refresh_token'] as String;

          await _prefs.saveString(PrefsManager.accessTokenKey, newAccessToken);
          await _prefs.saveString(
            PrefsManager.refreshTokenKey,
            newRefreshToken,
          );

          apiClient.setAuthToken(newAccessToken);

          _retryFailedRequests(newAccessToken);

          final newRequest = await _retryRequest(
            err.requestOptions,
            newAccessToken,
          );
          handler.resolve(newRequest);
        } else {
          _handleLogout(err, handler);
        }
      } catch (e) {
        _handleLogout(err, handler);
      } finally {
        _isRefreshing = false;
        _failedRequests.clear();
      }
    } catch (e) {
      _isRefreshing = false;
      _failedRequests.clear();
      handler.next(err);
    }
  }

  Future<void> _retryFailedRequests(String newToken) async {
    final failedRequests = List.from(_failedRequests);
    _failedRequests.clear();

    for (final failed in failedRequests) {
      try {
        final response = await _retryRequest(failed.options, newToken);
        failed.handler.resolve(response);
      } catch (e) {
        failed.handler.reject(e as DioException);
      }
    }
  }

  Future<Response> _retryRequest(
    RequestOptions options,
    String newToken,
  ) async {
    final newOptions = options.copyWith(
      headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: options.baseUrl,
        connectTimeout: options.connectTimeout,
        receiveTimeout: options.receiveTimeout,
        headers: options.headers,
      ),
    );

    switch (options.method.toUpperCase()) {
      case 'GET':
        return await dio.get(
          options.path,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'POST':
        return await dio.post(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'PUT':
        return await dio.put(
          options.path,
          data: options.data,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      case 'DELETE':
        return await dio.delete(
          options.path,
          queryParameters: options.queryParameters,
          options: Options(
            headers: newOptions.headers,
            responseType: options.responseType,
          ),
        );
      default:
        throw DioException(
          requestOptions: options,
          error: 'Unsupported HTTP method: ${options.method}',
        );
    }
  }

  void _handleLogout(DioException err, ErrorInterceptorHandler handler) {
    // Clear all auth data
    _prefs.clearAuthData();
    apiClient.clearAuthToken();

    // Show session expired dialog
    _dialogService.showSessionExpiredDialog();

    // Pass the error to be handled by the UI
    handler.next(err);
  }
}
