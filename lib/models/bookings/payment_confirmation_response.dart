/// Response of `POST /api/v1/payments/paymob/intention`.
///
/// The backend picks the gateway (DEFAULT_PAYMENT_GATEWAY). For Paymob it
/// returns `public_key` + `client_secret` for the native Paymob SDK; every
/// gateway also returns a hosted `checkout_url`.
class PaymentIntentionResponse {
  final String transactionId;
  final String publicKey;
  final String clientSecret;
  final String checkoutUrl;
  final String checkoutId;
  final String amount;
  final String currency;

  PaymentIntentionResponse({
    required this.transactionId,
    required this.publicKey,
    required this.clientSecret,
    required this.checkoutUrl,
    required this.checkoutId,
    required this.amount,
    required this.currency,
  });

  factory PaymentIntentionResponse.fromJson(Map<String, dynamic> json) {
    return PaymentIntentionResponse(
      transactionId: json['transaction_id'] ?? '',
      publicKey: json['public_key'] ?? '',
      clientSecret: json['client_secret'] ?? '',
      checkoutUrl: json['checkout_url'] ?? '',
      checkoutId: json['checkout_id'] ?? '',
      amount: json['amount']?.toString() ?? '0',
      currency: json['currency'] ?? 'SAR',
    );
  }

  /// True when the backend returned Paymob SDK credentials.
  bool get isPaymob => publicKey.isNotEmpty && clientSecret.isNotEmpty;
}

class PaymentConfirmationResponse {
  final bool success;
  final String? status;
  final String? message;
  final String? bookingId;

  PaymentConfirmationResponse({
    required this.success,
    this.status,
    this.message,
    this.bookingId,
  });

  factory PaymentConfirmationResponse.fromJson(Map<String, dynamic> json) {
    return PaymentConfirmationResponse(
      success: json['success'] == true,
      status: json['data']?['status'] ?? json['status'],
      message: json['message'],
      bookingId: json['data']?['booking_id'],
    );
  }

  bool get isSuccessful =>
      success &&
      (status?.toLowerCase() == 'paid' ||
          status?.toLowerCase() == 'success' ||
          status?.toLowerCase() == 'authorised' ||
          status?.toLowerCase() == 'captured');
}
