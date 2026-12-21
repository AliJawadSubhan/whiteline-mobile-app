class BookingResponse {
  final String id;
  final String bookingNumber;
  final String status;
  final FareBreakdown fare;

  BookingResponse({
    required this.id,
    required this.bookingNumber,
    required this.status,
    required this.fare,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      id: json['id'] ?? '',
      bookingNumber: json['booking_number'] ?? '',
      status: json['status'] ?? '',
      fare: FareBreakdown.fromJson(json['fare'] ?? {}),
    );
  }
}

class FareBreakdown {
  final double baseFare;
  final double distanceFare;
  final double serviceFee;
  final double vatAmount;
  final double totalFare;

  FareBreakdown({
    required this.baseFare,
    required this.distanceFare,
    required this.serviceFee,
    required this.vatAmount,
    required this.totalFare,
  });

  factory FareBreakdown.fromJson(Map<String, dynamic> json) {
    return FareBreakdown(
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      distanceFare: (json['distance_fare'] ?? 0).toDouble(),
      serviceFee: (json['service_fee'] ?? 0).toDouble(),
      vatAmount: (json['vat_amount'] ?? 0).toDouble(),
      totalFare: (json['total_fare'] ?? 0).toDouble(),
    );
  }
}

// class PaymentIntentionResponse {
//   final String transactionId;
//   final String checkoutUrl;
//   final String clientSecret;
//   final String amount;
//   final String currency;
//
//   PaymentIntentionResponse({
//     required this.transactionId,
//     required this.checkoutUrl,
//     required this.clientSecret,
//     required this.amount,
//     required this.currency,
//   });
//
//   factory PaymentIntentionResponse.fromJson(Map<String, dynamic> json) {
//     return PaymentIntentionResponse(
//       transactionId: json['transaction_id'] ?? '',
//       checkoutUrl: json['checkout_url'] ?? '',
//       clientSecret: json['client_secret'] ?? '',
//       amount: (json['amount'] ?? '0'),
//       currency: json['currency'] ?? 'SAR',
//     );
//   }
// }

/// Response of `GET /api/v1/payments/bookings/{bookingId}/transaction`.
class PaymentStatusResponse {
  /// Transaction status from the backend, e.g. `pending`, `paid`, `failed`.
  final String? status;
  final String? provider;

  PaymentStatusResponse({this.status, this.provider});

  factory PaymentStatusResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return PaymentStatusResponse(
      status: data['status']?.toString(),
      provider: data['provider']?.toString(),
    );
  }

  bool get isSuccessful => status == 'paid';
  bool get isPending => status == null || status == 'pending';
}
