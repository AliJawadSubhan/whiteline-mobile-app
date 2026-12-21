// lib/models/booking/booking_type.dart
enum BookingType { airport, hourly, cityTrip, cityToCity, dayService }

enum DayServiceType { halfDay, fullDay }

extension DayServiceTypeExtension on DayServiceType {
  // Get API-friendly string (snake_case)
  String get apiValue {
    switch (this) {
      case DayServiceType.halfDay:
        return 'half_day';
      case DayServiceType.fullDay:
        return 'full_day';
    }
  }
}

extension BookingTypeExtension on BookingType {
  // Get API-friendly string (snake_case)
  String get apiValue {
    switch (this) {
      case BookingType.airport:
        return 'airport';
      case BookingType.hourly:
        return 'hourly';
      case BookingType.cityTrip:
        return 'city_trip';
      case BookingType.cityToCity:
        return 'city_to_city';
      case BookingType.dayService:
        return 'day_service';
    }
  }

  String get displayName {
    switch (this) {
      case BookingType.airport:
        return 'Airport Transfer';
      case BookingType.hourly:
        return 'Hourly Booking';
      case BookingType.cityTrip:
        return 'One Way';
      case BookingType.cityToCity:
        return 'City to City';
      case BookingType.dayService:
        return 'Day Service';
    }
  }

  bool get requiresFlightNumber => this == BookingType.airport;
  bool get requiresTerminal => this == BookingType.airport;
  bool get requiresReturnTrip => this == BookingType.airport;
  bool get requiresBookingDuration =>
      this == BookingType.hourly || this == BookingType.dayService;
  bool get requiresDestination => this != BookingType.hourly;
}
