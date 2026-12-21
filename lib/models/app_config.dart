// lib/models/app_config.dart
import 'package:customerapp/models/bookings/booking_type.dart';

/// Parsed from `GET /api/v1/home/config`.
///
/// `service_types` only lists the service types the admin has enabled, so a
/// key missing from that list means the service is currently unavailable.
class AppConfig {
  final Set<String> enabledServiceTypes;
  final int halfDayHours;
  final int fullDayHours;
  final int cancellationCutoffHours;
  final String? cancellationPolicy;

  const AppConfig({
    required this.enabledServiceTypes,
    this.halfDayHours = defaultHalfDayHours,
    this.fullDayHours = defaultFullDayHours,
    this.cancellationCutoffHours = defaultCancellationCutoffHours,
    this.cancellationPolicy,
  });

  static const int defaultHalfDayHours = 4;
  static const int defaultFullDayHours = 10;
  static const int defaultCancellationCutoffHours = 2;

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    final types = (json['service_types'] as List? ?? const [])
        .map((e) => e is Map ? e['key']?.toString() : e?.toString())
        .whereType<String>()
        .toSet();
    final durations = json['durations'] as Map<String, dynamic>? ?? const {};

    return AppConfig(
      enabledServiceTypes: types,
      halfDayHours: _toInt(durations['half_day_hours']) ?? defaultHalfDayHours,
      fullDayHours: _toInt(durations['full_day_hours']) ?? defaultFullDayHours,
      cancellationCutoffHours:
          _toInt(json['cancellation_cutoff_hours']) ??
          defaultCancellationCutoffHours,
      cancellationPolicy: json['cancellation_policy']?.toString(),
    );
  }

  static int? _toInt(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '');

  bool isEnabled(String key) => enabledServiceTypes.contains(key);

  bool get isHalfDayEnabled => isEnabled(DayServiceType.halfDay.apiValue);
  bool get isFullDayEnabled => isEnabled(DayServiceType.fullDay.apiValue);

  bool isBookingTypeAvailable(BookingType type) {
    if (type == BookingType.dayService) {
      return isEnabled(type.apiValue) && (isHalfDayEnabled || isFullDayEnabled);
    }
    return isEnabled(type.apiValue);
  }
}
