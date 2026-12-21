class RecentTrip {
  final String id;
  final String bookingNumber;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String dropoffAddress;
  final double dropoffLat;
  final double dropoffLng;
  final String serviceType;
  final String status;
  final String scheduledDatetime;

  RecentTrip({
    required this.id,
    required this.bookingNumber,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffAddress,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.serviceType,
    required this.status,
    required this.scheduledDatetime,
  });

  /// Name to display in the list (e.g. pickup or dropoff depending on context)
  String get name => pickupAddress.split(',').first.trim();

  /// Full address
  String get address => pickupAddress;

  factory RecentTrip.fromJson(Map<String, dynamic> json) {
    return RecentTrip(
      id: json['id']?.toString() ?? '',
      bookingNumber: json['bookingNumber']?.toString() ?? '',
      pickupAddress: json['pickupAddress']?.toString() ?? '',
      pickupLat: double.tryParse(json['pickupLat']?.toString() ?? '') ?? 0.0,
      pickupLng: double.tryParse(json['pickupLng']?.toString() ?? '') ?? 0.0,
      dropoffAddress: json['dropoffAddress']?.toString() ?? '',
      dropoffLat: double.tryParse(json['dropoffLat']?.toString() ?? '') ?? 0.0,
      dropoffLng: double.tryParse(json['dropoffLng']?.toString() ?? '') ?? 0.0,
      serviceType: json['serviceType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      scheduledDatetime: json['scheduledDatetime']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingNumber': bookingNumber,
    'pickupAddress': pickupAddress,
    'pickupLat': pickupLat,
    'pickupLng': pickupLng,
    'dropoffAddress': dropoffAddress,
    'dropoffLat': dropoffLat,
    'dropoffLng': dropoffLng,
    'serviceType': serviceType,
    'status': status,
    'scheduledDatetime': scheduledDatetime,
  };
}
