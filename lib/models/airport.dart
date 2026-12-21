class Airport {
  final String id;
  final String name;
  final String city;
  final String code;
  final String address;
  final double lat;
  final double lng;

  Airport({
    required this.id,
    required this.name,
    required this.city,
    required this.code,
    required this.address,
    required this.lat,
    required this.lng,
  });

  String get displayName => '$name ($code)';
  String get fullAddress => '$name, $city';

  factory Airport.fromJson(Map<String, dynamic> json) {
    return Airport(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      city: json['city'] ?? '',
      code: json['code'] ?? '',
      address: json['address'] ?? '',
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'code': code,
      'address': address,
      'lat': lat,
      'lng': lng,
    };
  }
}
