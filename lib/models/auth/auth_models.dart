class SendOtpRequest {
  final String mobile;

  SendOtpRequest({required this.mobile});

  Map<String, dynamic> toJson() {
    return {'mobile': mobile};
  }
}

class SendOtpResponse {
  final String message;
  final int expiresIn;

  SendOtpResponse({required this.message, required this.expiresIn});

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      message: json['data']['message'] ?? '',
      expiresIn: json['data']['expires_in'] ?? 0,
    );
  }
}

class VerifyOtpRequest {
  final String mobile;
  final String otpCode;
  final String purpose;
  final String fcmToken;

  VerifyOtpRequest({
    required this.mobile,
    required this.otpCode,
    required this.fcmToken,
    this.purpose = 'customer_auth',
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'otp_code': otpCode,
      'purpose': purpose,
      'fcm_token': fcmToken,
    };
  }
}

class VerifyOtpResponse {
  final String accessToken;
  final String refreshToken;
  final String username;
  final String email;
  final String userId;
  final String phone;
  final int isProfileCompleted;

  VerifyOtpResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.username,
    required this.email,
    required this.userId,
    required this.phone,
    required this.isProfileCompleted,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map<String, dynamic>?) ?? const {};
    return VerifyOtpResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      username: json['user']['fullName'] ?? '',
      email: json['user']['email'] ?? '',
      userId: user['id'] ?? user['user_id'] ?? '',
      phone: user['mobile'] ?? user['phone'] ?? '',
      isProfileCompleted: json['is_profile_completed'] ?? 0,
    );
  }
}

class SsoRequest {
  final String provider; // 'google' | 'apple'
  final String token;

  /// Apple only sends the user's name in the credential (never in the
  /// identity token) and only on the very first authorization, so the app
  /// must forward it or it is lost. Optional for other providers.
  final String? fullName;
  final String? email;

  SsoRequest({
    required this.provider,
    required this.token,
    this.fullName,
    this.email,
  });

  Map<String, dynamic> toJson() => {
    'provider': provider,
    'token': token,
    if (fullName != null && fullName!.isNotEmpty) 'full_name': fullName,
    if (email != null && email!.isNotEmpty) 'email': email,
  };
}

class SsoResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final int isProfileCompleted;

  SsoResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.isProfileCompleted,
  });

  factory SsoResponse.fromJson(Map<String, dynamic> json) {
    return SsoResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      userId: json['user_id'] ?? '',
      isProfileCompleted: json['is_profile_completed'] ?? 0,
    );
  }
}
