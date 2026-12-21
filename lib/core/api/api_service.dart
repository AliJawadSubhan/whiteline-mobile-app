import 'dart:convert';
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/models/app_config.dart';
import 'package:customerapp/models/fleet_vehicle.dart';
import 'package:customerapp/models/auth/api_response_wrapper.dart';
import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'dart:convert';

import 'package:customerapp/models/bookings/vehicle_model.dart';

class ApiService {
  final ApiClient _apiClient = ApiClient();

  // Get vehicle classes
  Future<List<VehicleClass>> getVehicleClasses(String bookingType) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/vehicle-classes',
        queryParams: {'service_type': bookingType},
      );

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      // Manually parse the response
      if (jsonResponse['success'] == true) {
        final dataList = jsonResponse['data'] as List;
        final classes = dataList
            .map((item) => VehicleClass.fromJson(item))
            .toList();
        print('Loaded ${classes.length} vehicle classes');
        return classes;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load vehicle classes',
        );
      }
    } catch (e) {
      print('Error in getVehicleClasses: $e');
      rethrow;
    }
  }

  /// Pass the trip details so each vehicle's `total_price` is a full quote
  /// (same as `POST /bookings/calculate-fare`).
  Future<List<Vehicle>> getVehiclesByClassId(
    String classId,
    String bookingType, {
    double? pickupLat,
    double? pickupLng,
    double? dropoffLat,
    double? dropoffLng,
    int? durationHours,
    int? fullDayHours,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/vehicle-classes/$classId/vehicles',
        queryParams: {
          'service_type': bookingType,
          if (pickupLat != null) 'pickup_lat': '$pickupLat',
          if (pickupLng != null) 'pickup_lng': '$pickupLng',
          if (dropoffLat != null) 'dropoff_lat': '$dropoffLat',
          if (dropoffLng != null) 'dropoff_lng': '$dropoffLng',
          if (durationHours != null) 'duration_hours': '$durationHours',
          if (fullDayHours != null) 'full_day_hours': '$fullDayHours',
        },
      );

      print('Response Status: ${response.statusCode}');
      print('Response Data: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] == true) {
        final dataList = jsonResponse['data'] as List;
        final vehicles = dataList
            .map((item) => Vehicle.fromJson(item))
            .toList();
        print('Loaded ${vehicles.length} vehicles');
        return vehicles;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load vehicles',
        );
      }
    } catch (e) {
      print('Error in getVehiclesByClassId: $e');
      rethrow;
    }
  }

  // ─── App Config (service availability, durations, cancellation) ──────────

  Future<AppConfig> getAppConfig() async {
    final response = await _apiClient.get('/api/v1/home/config');
    final jsonResponse = response.data as Map<String, dynamic>;
    if (jsonResponse['success'] == true) {
      return AppConfig.fromJson(jsonResponse['data'] as Map<String, dynamic>);
    }
    throw ApiMessageException(
      jsonResponse['message'] ?? 'Failed to load app config',
    );
  }

  // ─── Premium Fleet (home screen) ─────────────────────────────────────────

  Future<List<FleetVehicle>> getFleetVehicles() async {
    final response = await _apiClient.get('/api/v1/public/pricing/vehicles');
    print("response api/v1/public/pricing/vehicles ${response.data}");
    final jsonResponse = response.data as Map<String, dynamic>;
    if (jsonResponse['success'] != true) {
      throw ApiMessageException(
        jsonResponse['message'] ?? 'Failed to load fleet',
      );
    }
    final data = jsonResponse['data'];
    final items = data is Map ? data['items'] : data;
    return (items as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(FleetVehicle.fromJson)
        .toList();
  }

  // ─── Contact Us ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getContactInfo() async {
    try {
      final response = await _apiClient.get('/api/v1/support/contact');

      print('Contact Info Response: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] == true) {
        return jsonResponse['data'] as Map<String, dynamic>;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load contact information',
        );
      }
    } catch (e) {
      print('Error in getContactInfo: $e');
      rethrow;
    }
  }

  // ─── Business Hours ──────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getBusinessHours() async {
    try {
      final response = await _apiClient.get('/api/v1/support/business-hours');

      print('Business Hours Response: ${response.data}');

      final jsonResponse = response.data as Map<String, dynamic>;

      if (jsonResponse['success'] == true) {
        return jsonResponse['data'] as Map<String, dynamic>;
      } else {
        throw ApiMessageException(
          jsonResponse['message'] ?? 'Failed to load business hours',
        );
      }
    } catch (e) {
      print('Error in getBusinessHours: $e');
      rethrow;
    }
  }
}
