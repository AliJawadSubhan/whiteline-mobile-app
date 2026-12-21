// lib/core/providers/app_config_provider.dart
import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/models/app_config.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:flutter/foundation.dart';

/// Holds the server-driven app configuration (service availability,
/// half/full day hours, cancellation cutoff).
///
/// Until the config has loaded (or if it fails to load) every service is
/// treated as available and the defaults in [AppConfig] are used, so the home
/// screen never flashes "Unavailable" and the backend stays the final check.
class AppConfigProvider extends ChangeNotifier {
  AppConfigProvider({ApiService? service}) : _service = service ?? ApiService();

  final ApiService _service;

  AppConfig? _config;
  AppConfig? get config => _config;

  bool _loading = false;

  int get halfDayHours =>
      _config?.halfDayHours ?? AppConfig.defaultHalfDayHours;
  int get fullDayHours =>
      _config?.fullDayHours ?? AppConfig.defaultFullDayHours;
  int get cancellationCutoffHours =>
      _config?.cancellationCutoffHours ??
      AppConfig.defaultCancellationCutoffHours;

  bool get isHalfDayEnabled => _config?.isHalfDayEnabled ?? true;
  bool get isFullDayEnabled => _config?.isFullDayEnabled ?? true;

  bool isServiceAvailable(BookingType type) =>
      _config?.isBookingTypeAvailable(type) ?? true;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    try {
      _config = await _service.getAppConfig();
      notifyListeners();
    } catch (e) {
      debugPrint('AppConfigProvider.load failed: $e');
    } finally {
      _loading = false;
    }
  }
}
