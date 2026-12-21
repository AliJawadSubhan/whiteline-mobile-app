class Vehicle {
  final String id;
  final String make;
  final String model;
  final int year;
  final String plateNumber;
  final String? color;
  final String? category;
  final String status;
  final String? baseFare;

  /// Full quote (base + distance/duration + fees + VAT) when the vehicles API
  /// is called with the trip's coordinates; null if it can't be priced.
  final double? totalPrice;

  /// This vehicle's own capacity. Null if the API doesn't send it, in which
  /// case the vehicle class capacity is shown.
  final int? passengerCapacity;
  final int? luggageCapacity;
  final String? vehicleFrontPhotoUrl;
  final String? vehicleRearPhotoUrl;

  Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.plateNumber,
    this.color,
    this.category,
    required this.status,
    this.baseFare,
    this.totalPrice,
    this.passengerCapacity,
    this.luggageCapacity,
    this.vehicleFrontPhotoUrl,
    this.vehicleRearPhotoUrl,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] ?? 0,
      plateNumber: json['plate_number'] ?? '',
      color: json['color'] ?? "Black",
      category: json['category'],
      status: json['status'] ?? '',
      baseFare: json['base_fare'].toString(),
      totalPrice: json['total_price'] == null
          ? null
          : double.tryParse(json['total_price'].toString()),
      passengerCapacity: int.tryParse('${json['passenger_capacity']}'),
      luggageCapacity: int.tryParse('${json['luggage_capacity']}'),
      vehicleFrontPhotoUrl: json['vehicle_front_photo_url'] ?? json['imageUrl'],
      vehicleRearPhotoUrl: json['vehicle_rear_photo_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'plate_number': plateNumber,
      'color': color,
      'category': category,
      'status': status,
      'vehicle_front_photo_url': vehicleFrontPhotoUrl,
      'vehicle_rear_photo_url': vehicleRearPhotoUrl,
    };
  }

  // Helper getter for display name
  String get displayName => '$make $model';
}
