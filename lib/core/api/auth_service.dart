import 'dart:async';
import 'dart:developer';
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/models/auth/auth_models.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  void initializeAuthToken() {
    final token = _prefs.getAccessToken();
    if (token.isNotEmpty) {
      _apiClient.setAuthToken(token);
    }
  }

  // Send OTP
  Future<SendOtpResponse> sendOtp(String mobile) async {
    try {
      final request = SendOtpRequest(mobile: mobile);
      final response = await _apiClient.post(
        '/api/v1/auth/customer/send-otp',
        data: request.toJson(),
      );

      return SendOtpResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Verify OTP
  Future<VerifyOtpResponse> verifyOtp({
    required String mobile,
    required String otpCode,
    required String fcmToken,
    String purpose = 'customer_auth',
  }) async {
    try {
      final request = VerifyOtpRequest(
        mobile: mobile,
        otpCode: otpCode,
        purpose: purpose,
        fcmToken: PrefsManager().getString(PrefsManager.fcmToken),
      );

      final response = await _apiClient.post(
        '/api/v1/auth/otp/verify',
        data: request.toJson(),
      );

      final result = VerifyOtpResponse.fromJson(response.data['data']);

      // Save auth data immediately
      await _prefs.saveAuthData(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        username: result.username,
        email: result.email,
        userId: result.userId,
        isProfileCompleted: result.isProfileCompleted,
        phone: mobile,
      );

      // Update API client with new token
      _apiClient.setAuthToken(result.accessToken);

      return result;
    } catch (e) {
      rethrow;
    }
  }

  // Resend OTP (same as send OTP)
  Future<SendOtpResponse> resendOtp(String mobile) {
    return sendOtp(mobile);
  }

  Future<bool> completeProfile({
    required String fullName,
    required String email,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/v1/customers/profile/complete',
        data: {'full_name': fullName, 'email': email},
      );

      // Check if request was successful (status code 200-299)
      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
    } catch (e) {
      rethrow;
    }
  }

  // Delete Account
  Future<void> deleteAccount() async {
    try {
      final response = await _apiClient.delete('/api/v1/customers/account');

      // Check if deletion was successful
      if (response.statusCode != 200 && response.statusCode != 204) {
        String errorMessage = 'Failed to delete account';
        try {
          final data = response.data;
          if (data is Map<String, dynamic> && data.containsKey('message')) {
            errorMessage = data['message'].toString();
          }
        } catch (e) {
          errorMessage =
              'Failed to delete account (Status: ${response.statusCode})';
        }
        throw ApiMessageException(errorMessage);
      }

      // Clear all auth data after successful deletion
      await _prefs.clearAuthData();
      _apiClient.clearAuthToken();
    } catch (e) {
      // If it's already an Exception, rethrow it
      if (e is Exception) {
        rethrow;
      }
      // Otherwise wrap it
      throw ApiMessageException('Failed to delete account: $e');
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String email,
    String? preferredLanguage,
  }) async {
    try {
      final requestData = {'full_name': fullName, 'email': email};

      if (preferredLanguage != null && preferredLanguage.isNotEmpty) {
        requestData['preferred_language'] = preferredLanguage;
      }

      requestData['fcm_token'] = PrefsManager().getString(
        PrefsManager.fcmToken,
      );

      final response = await _apiClient.put(
        '/api/v1/customers/profile',
        data: requestData,
      );

      print('Update Profile Response: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] == true) {
        // Update local storage with new values
        final data = jsonResponse['data'] as Map<String, dynamic>?;
        if (data != null) {
          final prefs = PrefsManager();
          if (data.containsKey('fullName')) {
            prefs.saveString(
              PrefsManager.userNameKey,
              data['fullName'].toString(),
            );
          }
          if (data.containsKey('email')) {
            prefs.saveString(
              PrefsManager.userEmailKey,
              data['email'].toString(),
            );
          }
        }
        return jsonResponse;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to update profile',
        );
      }
    } catch (e) {
      print('Error in updateProfile: $e');
      rethrow;
    }
  }

  // Update preferred language
  Future<void> updatePreferredLanguage(String preferredLanguage) async {
    try {
      final response = await _apiClient.patch(
        '/api/v1/customers/profile/language',
        data: {'preferred_language': preferredLanguage},
      );

      // Check if request was successful (status code 200)
      if (response.statusCode != 200) {
        String errorMessage = 'Failed to update preferred language';
        try {
          final data = response.data;
          if (data is Map<String, dynamic> && data.containsKey('message')) {
            errorMessage = data['message'].toString();
          }
        } catch (e) {
          errorMessage =
              'Failed to update preferred language (Status: ${response.statusCode})';
        }
        throw ApiMessageException(errorMessage);
      }

      // Save the preferred language locally
      final prefs = PrefsManager();
      prefs.saveString('preferred_language', preferredLanguage);
    } catch (e) {
      // If it's already an Exception, rethrow it
      if (e is Exception) {
        rethrow;
      }
      // Otherwise wrap it
      throw ApiMessageException('Failed to update preferred language: $e');
    }
  }

  // Request phone number change
  Future<void> requestPhoneChange(String mobile) async {
    try {
      final requestData = {'mobile': mobile};

      final response = await _apiClient.post(
        '/api/v1/customers/phone/request-change',
        data: requestData,
      );

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] != true) {
        // Extract message from response
        final message = jsonResponse['message'] ?? 'Failed to send OTP';
        throw ApiMessageException(message);
      }
    } catch (e) {
      // If it's already an Exception with a message, rethrow it
      if (e is Exception) {
        rethrow;
      }
      // Otherwise wrap it
      throw ApiMessageException('Failed to send OTP');
    }
  }

  // Verify phone number change
  Future<void> verifyPhoneChange({
    required String mobile,
    required String otp,
  }) async {
    try {
      final requestData = {'mobile': mobile, 'otp': otp};

      final response = await _apiClient.post(
        '/api/v1/customers/phone/verify-change',
        data: requestData,
      );

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] != true) {
        // Extract message from response
        final message = jsonResponse['message'] ?? 'Failed to verify OTP';
        throw ApiMessageException(message);
      }

      // Update local storage with new phone number
      final prefs = PrefsManager();
      prefs.saveString(PrefsManager.userPhoneKey, mobile);
    } catch (e) {
      // If it's already an Exception with a message, rethrow it
      if (e is Exception) {
        rethrow;
      }
      // Otherwise wrap it
      throw ApiMessageException('Failed to verify OTP');
    }
  }

  Future<VerifyOtpResponse> ssoLogin({
    required String provider, // 'google' | 'apple'
    required String token,
    String? fullName,
    String? email,
  }) async {
    try {
      final request = SsoRequest(
        provider: provider,
        token: token,
        fullName: fullName,
        email: email,
      );
      log("SSO REQ ${request.toJson()}");
      final response = await _apiClient.post(
        '/api/v1/auth/sso',
        data: request.toJson(),
      );
      log("SSO RES ${response.data}");
      print("SSO RES ${response.data}");

      // Handle wrapped or unwrapped response
      final body = response.data;
      final Map<String, dynamic> payload =
          (body is Map && body['data'] is Map<String, dynamic>)
          ? body['data'] as Map<String, dynamic>
          : body as Map<String, dynamic>;

      final result = VerifyOtpResponse.fromJson(payload);

      // Save everything — user object is now populated
      await _prefs.saveAuthData(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        // Fall back to what the provider gave us so the profile screen never
        // re-asks for name/email already shared via Sign in with Apple.
        username: result.username.isNotEmpty
            ? result.username
            : (fullName ?? ''),
        email: result.email.isNotEmpty ? result.email : (email ?? ''),
        userId: result.userId,
        isProfileCompleted: result.isProfileCompleted,
        phone: result.phone ?? '', // ← add `phone` to the model (see below)
      );

      _apiClient.setAuthToken(result.accessToken);
      return result;
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    await _prefs.clearAuthData();
    _apiClient.clearAuthToken();
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _prefs.isLoggedIn();
  }
}
