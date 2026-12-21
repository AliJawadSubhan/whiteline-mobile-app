// lib/models/fleet_vehicle.dart

/// A vehicle from `GET /api/v1/public/pricing/vehicles`, shown in the home
/// screen's "Our Premium Fleet" section.
class FleetVehicle {
  final String id;
  final String make;
  final String model;
  final String className;
  final String? displayImage;

  const FleetVehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.className,
    this.displayImage,
  });

  /// e.g. "BMW 5 Series"
  String get displayName => '$make $model'.trim();

  factory FleetVehicle.fromJson(Map<String, dynamic> json) {
    final vehicleClass = json['vehicle_class'];
    return FleetVehicle(
      id: json['id']?.toString() ?? '',
      make: json['make']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      className: vehicleClass is Map
          ? vehicleClass['class_name']?.toString() ?? ''
          : '',
      displayImage: json['display_image']?.toString(),
    );
  }

  /// Same shape as the API, so cached JSON goes back through [fromJson].
  Map<String, dynamic> toJson() => {
    'id': id,
    'make': make,
    'model': model,
    'vehicle_class': {'class_name': className},
    'display_image': displayImage,
  };
}
