import 'package:customerapp/core/api/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../prefs_manager.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final PrefsManager _prefs = PrefsManager();

  bool _isLoading = false;
  String? _error;
  bool _isOtpSent = false;
  int _otpExpirySeconds = 0;
  bool _isLoggedIn = false;
  bool _isInitialized = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isOtpSent => _isOtpSent;
  int get otpExpirySeconds => _otpExpirySeconds;
  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;

  // Initialize auth - called from splash screen
  Future<void> initializeAuth() async {
    try {
      // Initialize token in API client
      _authService.initializeAuthToken();

      // Check login status
      _isLoggedIn = _authService.isLoggedIn();
      _isInitialized = true;

      notifyListeners();
    } catch (e) {
      _isInitialized = true;
      _isLoggedIn = false;
      notifyListeners();
    }
  }

  // Send OTP
  Future<bool> sendOtp(String mobile) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _authService.sendOtp(mobile);
      _isOtpSent = true;
      _otpExpirySeconds = response.expiresIn;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = _handleError(e);
      _setLoading(false);
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp({
    required String mobile,
    required String otpCode,
    required String fcmToken,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _authService.verifyOtp(
        mobile: mobile,
        otpCode: otpCode,
        fcmToken: fcmToken,
      );

      _setLoading(false);

      // Update login status
      _isLoggedIn = true;
      notifyListeners();

      return response.accessToken.isNotEmpty;
    } catch (e) {
      _error = _handleError(e);
      _setLoading(false);
      return false;
    }
  }

  // Resend OTP
  Future<bool> resendOtp(String mobile) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _authService.resendOtp(mobile);
      _isOtpSent = true;
      _otpExpirySeconds = response.expiresIn;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = _handleError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> ssoLogin({
    required String provider,
    required String token,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final response = await _authService.ssoLogin(
        provider: provider,
        token: token,
      );

      _isLoggedIn = true;
      _setLoading(false);
      notifyListeners();

      return response.accessToken.isNotEmpty;
    } catch (e) {
      _error = _handleError(e);
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _authService.logout();
    _isLoggedIn = false;
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response?.statusCode == 429) {
        return 'Too many attempts. Please wait 5 minutes.';
      } else if (error.response?.statusCode == 400) {
        return 'Invalid OTP. Please try again.';
      } else if (error.error?.toString().contains('timeout') ?? false) {
        return 'Connection timeout. Please check your internet.';
      }
      return error.message ?? 'Something went wrong';
    }
    return error.toString();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
