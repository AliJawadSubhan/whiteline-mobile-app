// lib/core/providers/fleet_provider.dart
import 'dart:convert';

import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/models/fleet_vehicle.dart';
import 'package:flutter/foundation.dart';

/// Vehicles for the home screen's "Our Premium Fleet" section.
///
/// Stale-while-revalidate: the last list saved on the device is shown
/// straight away (so the section is never empty after the first launch),
/// then [load] refreshes it from the API in the background and saves the
/// new list. If the API fails, the saved list stays on screen.
class FleetProvider extends ChangeNotifier {
  FleetProvider({ApiService? service}) : _service = service ?? ApiService() {
    _vehicles = _readCache();
  }

  static const String _cacheKey = 'fleet_vehicles_cache';

  final ApiService _service;

  List<FleetVehicle> _vehicles = const [];
  List<FleetVehicle> get vehicles => _vehicles;

  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    try {
      final fresh = await _service.getFleetVehicles();
      _vehicles = fresh;
      await PrefsManager().saveString(
        _cacheKey,
        jsonEncode(fresh.map((v) => v.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('FleetProvider.load failed (keeping cached list): $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  List<FleetVehicle> _readCache() {
    try {
      final raw = PrefsManager().getString(_cacheKey);
      if (raw.isEmpty) return const [];
      return (jsonDecode(raw) as List)
          .whereType<Map<String, dynamic>>()
          .map(FleetVehicle.fromJson)
          .toList();
    } catch (e) {
      debugPrint('FleetProvider: ignoring bad cache: $e');
      return const [];
    }
  }
}
