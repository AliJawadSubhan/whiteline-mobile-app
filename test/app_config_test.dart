import 'package:customerapp/models/app_config.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Shape of GET /api/v1/home/config `data` (trimmed), as returned on 2026-11-14.
  final json = <String, dynamic>{
    'service_types': [
      {'key': 'airport', 'label': 'Airport Transfer'},
      {'key': 'hourly', 'label': 'Hourly'},
      {'key': 'half_day', 'label': 'Half Day'},
      {'key': 'full_day', 'label': 'Full Day'},
      {'key': 'day_service', 'label': 'Day Service'},
      {'key': 'city_to_city', 'label': 'City to City'},
    ],
    'durations': {'half_day_hours': 5, 'full_day_hours': 10},
    'cancellation_cutoff_hours': 3,
    'cancellation_policy': 'Free cancellation up to 3 hours before pickup.',
  };

  test('parses durations and cancellation cutoff', () {
    final c = AppConfig.fromJson(json);
    expect(c.halfDayHours, 5);
    expect(c.fullDayHours, 10);
    expect(c.cancellationCutoffHours, 3);
  });

  test('service missing from service_types is unavailable', () {
    final c = AppConfig.fromJson(json);
    expect(c.isBookingTypeAvailable(BookingType.cityToCity), isTrue);
    expect(c.isBookingTypeAvailable(BookingType.cityTrip), isFalse);
  });

  test('day service needs day_service plus at least one of half/full', () {
    final c = AppConfig.fromJson({
      ...json,
      'service_types': [
        {'key': 'day_service'},
      ],
    });
    expect(c.isBookingTypeAvailable(BookingType.dayService), isFalse);
  });

  test('falls back to defaults when fields are missing', () {
    final c = AppConfig.fromJson({});
    expect(c.halfDayHours, AppConfig.defaultHalfDayHours);
    expect(c.cancellationCutoffHours, AppConfig.defaultCancellationCutoffHours);
  });
}
