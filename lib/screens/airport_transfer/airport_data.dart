import 'package:customerapp/models/airport.dart';
import 'package:easy_localization/easy_localization.dart';

class AirportsData {
  /// Static list of airport ids + coordinates.
  /// Names/cities are resolved at runtime via `.tr()`.
  static const List<_AirportSeed> _seed = [
    _AirportSeed(
      id: 'ruh',
      nameKey: 'airport_ruh_name',
      cityKey: 'airport_ruh_city',
      code: 'RUH',
      address: 'Airport Road',
      lat: 24.9594,
      lng: 46.7011,
    ),
    _AirportSeed(
      id: 'jed',
      nameKey: 'airport_jed_name',
      cityKey: 'airport_jed_city',
      code: 'JED',
      address: 'Al Madinah Al Munawarah Road',
      lat: 21.6796,
      lng: 39.1565,
    ),
    _AirportSeed(
      id: 'dmm',
      nameKey: 'airport_dmm_name',
      cityKey: 'airport_dmm_city',
      code: 'DMM',
      address: 'King Fahd Road',
      lat: 26.4711,
      lng: 49.7973,
    ),
    _AirportSeed(
      id: 'med',
      nameKey: 'airport_med_name',
      cityKey: 'airport_med_city',
      code: 'MED',
      address: 'Al Madinah Al Munawarah',
      lat: 24.5534,
      lng: 39.7051,
    ),
  ];

  /// Materialised, localized airport list.
  /// **Call this from widgets/state** (not from a `const` context).
  static List<Airport> get airports => _seed
      .map(
        (s) => Airport(
          id: s.id,
          name: s.nameKey.tr(),
          city: s.cityKey.tr(),
          code: s.code,
          address: s.address,
          lat: s.lat,
          lng: s.lng,
        ),
      )
      .toList();

  static Airport? getAirportByCode(String code) {
    return airports.firstWhere(
      (airport) => airport.code == code.toUpperCase(),
      orElse: () => airports.first,
    );
  }

  static Airport? getAirportByName(String name) {
    return airports.firstWhere(
      (airport) => airport.name.toLowerCase() == name.toLowerCase(),
      orElse: () => airports.first,
    );
  }

  static List<Airport> searchAirports(String query) {
    final list = airports;
    if (query.isEmpty) return list;
    final lowerQuery = query.toLowerCase();
    return list.where((airport) {
      return airport.name.toLowerCase().contains(lowerQuery) ||
          airport.city.toLowerCase().contains(lowerQuery) ||
          airport.code.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static List<Airport> getAirportsByCity(String city) {
    return airports
        .where((airport) => airport.city.toLowerCase() == city.toLowerCase())
        .toList();
  }

  static List<Airport> getMajorAirports() {
    const majorCodes = ['RUH', 'JED', 'DMM', 'MED'];
    return airports.where((airport) {
      return majorCodes.contains(airport.code);
    }).toList();
  }

  static List<Airport> getAirportsByRegion(String region) => airports;

  static List<Airport> getAirportsSortedByCity() {
    final sorted = List<Airport>.from(airports);
    sorted.sort((a, b) => a.city.compareTo(b.city));
    return sorted;
  }

  static List<String> getAllCities() {
    final cities = airports.map((airport) => airport.city).toSet().toList();
    cities.sort();
    return cities;
  }
}

class _AirportSeed {
  final String id;
  final String nameKey;
  final String cityKey;
  final String code;
  final String address;
  final double lat;
  final double lng;

  const _AirportSeed({
    required this.id,
    required this.nameKey,
    required this.cityKey,
    required this.code,
    required this.address,
    required this.lat,
    required this.lng,
  });
}

// Regional/Other International Airports
// Airport(
//   id: 'tif',
//   name: 'Taif International Airport',
//   city: 'Taif',
//   code: 'TIF',
//   address: 'Taif',
//   lat: 21.4834,
//   lng: 40.5434,
// ),
// Airport(
//   id: 'ahb',
//   name: 'Abha International Airport',
//   city: 'Abha',
//   code: 'AHB',
//   address: 'Abha',
//   lat: 18.2404,
//   lng: 42.6566,
// ),
// Airport(
//   id: 'elq',
//   name: 'Al Qaisumah International Airport',
//   city: 'Al Qaisumah',
//   code: 'ELQ',
//   address: 'Al Qaisumah',
//   lat: 28.3356,
//   lng: 46.1256,
// ),
// Airport(
//   id: 'hgu',
//   name: 'Al Hofuf International Airport',
//   city: 'Al Hofuf',
//   code: 'HOF',
//   address: 'Al Hofuf',
//   lat: 25.2853,
//   lng: 49.4854,
// ),
// Airport(
//   id: 'tru',
//   name: 'Al Ula International Airport',
//   city: 'Al Ula',
//   code: 'ULH',
//   address: 'Al Ula',
//   lat: 26.6366,
//   lng: 37.9088,
// ),
// Airport(
//   id: 'eam',
//   name: 'Najran Regional Airport',
//   city: 'Najran',
//   code: 'EAM',
//   address: 'Najran',
//   lat: 17.6114,
//   lng: 44.4194,
// ),
// Airport(
//   id: 'has',
//   name: 'Al Ahsa International Airport',
//   city: 'Al Ahsa',
//   code: 'HAS',
//   address: 'Al Ahsa',
//   lat: 25.2853,
//   lng: 49.4854,
// ),
// Airport(
//   id: 'giz',
//   name: 'Gizan Regional Airport',
//   city: 'Jizan',
//   code: 'GIZ',
//   address: 'Jizan',
//   lat: 16.9011,
//   lng: 42.5858,
// ),
// Airport(
//   id: 'num',
//   name: 'Neom Bay Airport',
//   city: 'Neom',
//   code: 'NUM',
//   address: 'Neom',
//   lat: 28.0229,
//   lng: 35.4527,
// ),
// Airport(
//   id: 'rta',
//   name: 'Rafha Domestic Airport',
//   city: 'Rafha',
//   code: 'RAH',
//   address: 'Rafha',
//   lat: 29.6264,
//   lng: 43.4906,
// ),
// Airport(
//   id: 'tui',
//   name: 'Turaif Domestic Airport',
//   city: 'Turaif',
//   code: 'TUI',
//   address: 'Turaif',
//   lat: 31.6927,
//   lng: 38.7310,
// ),
// Airport(
//   id: 'wae',
//   name: 'Wadi Al Dawasir Domestic Airport',
//   city: 'Wadi Al Dawasir',
//   code: 'WAE',
//   address: 'Wadi Al Dawasir',
//   lat: 20.5043,
//   lng: 45.1996,
// ),
// Airport(
//   id: 'yxi',
//   name: 'Yanbu International Airport',
//   city: 'Yanbu',
//   code: 'YNB',
//   address: 'Yanbu',
//   lat: 24.1442,
//   lng: 38.0634,
// ),
