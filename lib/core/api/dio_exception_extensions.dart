import 'package:dio/dio.dart';

extension DioExceptionExtension on DioException {
  String getErrorMessage() {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        return _handleBadResponse();
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.badCertificate:
        return 'Security certificate error.';
      case DioExceptionType.unknown:
        // If we have a response, treat it like badResponse
        if (response != null) return _handleBadResponse();
        return 'Something went wrong. Please try again.';
      case DioExceptionType.transformTimeout:
        return 'Something went wrong. Please try again.';
    }
  }

  String _handleBadResponse() {
    final statusCode = response?.statusCode;
    final data = response?.data;

    // 1. Backend-provided message wins
    if (data is Map && data['message'] != null) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) return msg;
    }

    // 2. Fall back to status-code defaults
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please wait a moment.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return statusCode == null
            ? 'Something went wrong. Please try again.'
            : 'Something went wrong. (Error: $statusCode)';
    }
  }
}
