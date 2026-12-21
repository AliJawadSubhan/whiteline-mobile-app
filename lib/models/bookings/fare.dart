class FareResponse {
  final double baseFare;
  final double distanceFare;
  final double serviceFee;
  final double subtotal;
  final double vatAmount;
  final double totalFare;
  final double distanceKms;
  final int durationMinutes;

  FareResponse({
    required this.baseFare,
    required this.distanceFare,
    required this.serviceFee,
    required this.subtotal,
    required this.vatAmount,
    required this.totalFare,
    required this.distanceKms,
    required this.durationMinutes,
  });

  factory FareResponse.fromJson(Map<String, dynamic> json) {
    return FareResponse(
      baseFare: (json['base_fare'] ?? 0).toDouble(),
      distanceFare: (json['distance_fare'] ?? 0).toDouble(),
      serviceFee: (json['service_fee'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      vatAmount: (json['vat_amount'] ?? 0).toDouble(),
      totalFare: (json['total_fare'] ?? 0).toDouble(),
      distanceKms: (json['distance_km'] ?? 0).toDouble(),
      durationMinutes: json['duration_minutes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base_fare': baseFare,
      'distance_fare': distanceFare,
      'service_fee': serviceFee,
      'subtotal': subtotal,
      'vat_amount': vatAmount,
      'total_fare': totalFare,
      'distance_kms': distanceKms,
      'duration_minutes': durationMinutes,
    };
  }
}

class CalculateFareRequest {
  final String vehicleId;
  final String vehicleClassId;
  final String serviceType;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final int? durationHours;

  CalculateFareRequest({
    required this.vehicleId,
    required this.vehicleClassId,
    required this.serviceType,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    this.durationHours,
  });

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'vehicle_class_id': vehicleClassId,
      'service_type': serviceType,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dropoff_lat': dropoffLat,
      'dropoff_lng': dropoffLng,
      if (durationHours != null) 'duration_hours': durationHours,
    };
  }
}
