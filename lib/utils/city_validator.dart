import 'package:google_maps_flutter/google_maps_flutter.dart';

class CityBounds {
  final double north;
  final double south;
  final double east;
  final double west;

  const CityBounds({
    required this.north,
    required this.south,
    required this.east,
    required this.west,
  });

  bool contains(LatLng p) =>
      p.latitude <= north &&
      p.latitude >= south &&
      p.longitude <= east &&
      p.longitude >= west;

  bool containsLatLng(double lat, double lng) =>
      lat <= north && lat >= south && lng <= east && lng >= west;
}

class CityValidator {
  CityValidator._();

  /// Every city that can be used as pickup *or* dropoff for
  /// city-to-city bookings.
  static const List<String> allowedCities = [
    'Riyadh',
    'Dammam',
    'Al Khobar',
    'Jeddah',
    'Makkah',
    'Madinah',
    'Taif',
    'Al Ahsa',
    'Al Ula',
    'Al Kharj',
    'Al Qasim',
  ];

  static const Map<String, CityBounds> _cityBounds = {
    'Riyadh': CityBounds(north: 25.30, south: 24.30, east: 47.20, west: 46.20),
    'Dammam': CityBounds(north: 26.70, south: 26.20, east: 50.30, west: 49.70),
    'Al Khobar': CityBounds(
      north: 26.40,
      south: 25.95,
      east: 50.35,
      west: 49.95,
    ),
    'Jeddah': CityBounds(north: 22.00, south: 21.10, east: 39.50, west: 38.90),
    'Makkah': CityBounds(north: 21.65, south: 21.15, east: 40.05, west: 39.55),
    'Madinah': CityBounds(north: 24.70, south: 24.25, east: 39.85, west: 39.35),
    'Taif': CityBounds(north: 21.75, south: 21.00, east: 40.90, west: 40.05),
    'Al Ahsa': CityBounds(north: 25.65, south: 25.10, east: 49.90, west: 49.20),
    'Al Ula': CityBounds(north: 27.20, south: 26.40, east: 38.20, west: 37.60),
    'Al Kharj': CityBounds(
      north: 24.45,
      south: 23.95,
      east: 47.60,
      west: 47.00,
    ),
    'Al Qasim': CityBounds(
      north: 26.80,
      south: 25.50,
      east: 44.60,
      west: 43.20,
    ),
  };

  // ─── PUBLIC API ────────────────────────────────────────────────────

  /// For city-to-city: given the opposite side's city (or null), returns
  /// the cities valid for *this* side. At least one side must be Riyadh.
  static List<String> cityToCityCounterpartsFor(String? oppositeCity) {
    if (oppositeCity == null) {
      // Nothing chosen yet — any allowed city is fine.
      return List.unmodifiable(allowedCities);
    }
    if (oppositeCity == 'Riyadh') {
      // Opposite is Riyadh → this side must be any *other* allowed city.
      return allowedCities.where((c) => c != 'Riyadh').toList();
    }
    // Opposite is non-Riyadh → this side must be Riyadh.
    return const ['Riyadh'];
  }

  /// Returns true if (lat, lng) is inside one of [cities].
  /// If [cities] is null, checks all allowed cities.
  static bool isInsideAllowedCity(
    double lat,
    double lng, {
    List<String>? cities,
  }) {
    final list = cities ?? allowedCities;
    for (final city in list) {
      final box = _cityBounds[city];
      if (box != null && box.containsLatLng(lat, lng)) return true;
    }
    return false;
  }

  static bool isInsideAllowedCityAt(LatLng p, {List<String>? cities}) =>
      isInsideAllowedCity(p.latitude, p.longitude, cities: cities);

  /// Which allowed city contains the point? null if none.
  static String? detectCityAt(double lat, double lng) {
    for (final city in allowedCities) {
      final box = _cityBounds[city];
      if (box != null && box.containsLatLng(lat, lng)) return city;
    }
    return null;
  }

  /// Cities valid as pickup given the chosen dropoff city.
  /// Returns all allowed cities when dropoff is null.
  /// Excludes [dropoffCity] so a user can't book within the same city.
  static List<String> pickupCitiesFor(String? dropoffCity) {
    if (dropoffCity == null) return List.unmodifiable(allowedCities);
    return allowedCities.where((c) => c != dropoffCity).toList();
  }

  /// Cities valid as dropoff given the chosen pickup city.
  static List<String> dropoffCitiesFor(String? pickupCity) {
    if (pickupCity == null) return List.unmodifiable(allowedCities);
    return allowedCities.where((c) => c != pickupCity).toList();
  }

  /// True when both sides resolve to the same city — this is the
  /// "within the same city" case we want to block.
  static bool sameCity(String? a, String? b) =>
      a != null && b != null && a == b;

  static String get allowedCitiesLabel => allowedCities.join(', ');
}
