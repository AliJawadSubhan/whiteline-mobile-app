import 'dart:convert';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/models/bookings/booking_history.dart';
import 'package:customerapp/models/bookings/booking_request.dart';
import 'package:customerapp/models/bookings/create_booking_models.dart';
import 'package:customerapp/models/bookings/fare.dart';
import 'package:customerapp/models/bookings/payment_confirmation_response.dart';
import 'package:customerapp/models/bookings/recent_trip.dart';
import 'package:customerapp/widgets/date_range_dropdown.dart';
import 'dart:developer';

class BookingService {
  final ApiClient _apiClient = ApiClient();
  final PrefsManager _prefs = PrefsManager();

  // Calculate Fare
  Future<FareResponse> calculateFare({
    required String vehicleId,
    required String vehicleClassId,
    required String serviceType,
    required double pickupLat,
    required double pickupLng,
    required double dropoffLat,
    required double dropoffLng,
    int? durationHours,
  }) async {
    try {
      final request = CalculateFareRequest(
        vehicleId: vehicleId,
        vehicleClassId: vehicleClassId,
        serviceType: serviceType,
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        dropoffLat: dropoffLat,
        dropoffLng: dropoffLng,
        durationHours: durationHours,
      );

      final response = await _apiClient.post(
        '/api/v1/bookings/calculate-fare',
        data: request.toJson(),
      );

      return FareResponse.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Create Booking
  Future<BookingResponse> createBooking({
    required String serviceType,
    required String vehicleClassId,
    required String vehicleId,
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String dropoffAddress,
    required double dropoffLat,
    required double dropoffLng,
    required DateTime scheduledDatetime,
    String? flightNumber,
    String? terminal,
    int? durationHours,
    required bool isGuestBooking,
    Map<String, dynamic>? guestPassenger,
  }) async {
    try {
      final requestData = {
        'service_type': serviceType,
        'vehicle_class_id': vehicleClassId,
        'vehicle_id': vehicleId,
        'pickup_address': pickupAddress,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'dropoff_address': dropoffAddress,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        'scheduled_datetime': scheduledDatetime.toIso8601String(),
        'is_guest_booking': isGuestBooking,
      };

      if (flightNumber != null && flightNumber.isNotEmpty) {
        requestData['flight_number'] = flightNumber;
      }

      if (terminal != null && terminal.isNotEmpty) {
        requestData['terminal'] = terminal;
      }
      if (durationHours != null) {
        requestData['duration_hours'] = durationHours;
      }

      if (isGuestBooking && guestPassenger != null) {
        requestData['guest_passenger'] = guestPassenger;
      }

      final response = await _apiClient.post(
        '/api/v1/bookings',
        data: requestData,
      );

      return BookingResponse.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  // Initiate Payment
  Future<PaymentIntentionResponse> initiatePayment({
    required String bookingId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/v1/payments/paymob/intention',
        data: {'booking_id': bookingId},
      );

      return PaymentIntentionResponse.fromJson(response.data['data']);
    } catch (e) {
      rethrow;
    }
  }

  /// Confirm PayTabs payment synchronously after WebView redirect.
  Future<PaymentConfirmationResponse> confirmPaytabsPayment({
    required String bookingId,
    required String checkoutId,
  }) async {
    try {
      final response = await _apiClient.post(
        '/api/v1/payments/paytabs/confirm-payment',
        data: {'booking_id': bookingId, 'checkout_id': checkoutId},
      );

      return PaymentConfirmationResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Check Payment Status
  Future<PaymentStatusResponse> checkPaymentStatus({
    required String bookingId,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/payments/bookings/$bookingId/transaction',
      );

      return PaymentStatusResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<BookingDetailsResponse> getBookingDetails({
    required String bookingId,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/bookings/$bookingId',
      );
      log("getBookingDetails ${json.encode(response.data)}");
      return BookingDetailsResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<BookingHistoryResponse> getBookingHistory({
    int page = 1,
    int limit = 10,
    List<String>? statuses,
    DateRangeFilter? dateRange,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page, 'limit': limit};

      // Add status filters if provided
      if (statuses != null && statuses.isNotEmpty) {
        queryParams['status'] = statuses.first;
      }
      queryParams['date_filter'] = dateRange?.name;

      final response = await _apiClient.get(
        '/api/v1/customers/bookings',
        queryParams: queryParams,
      );
      log("getBookingHistory ${response.data}");

      return BookingHistoryResponse.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  // Cancel Booking with better error handling
  /// Rate the driver of a completed booking (`POST /bookings/{id}/rate`).
  /// Allowed once per booking; the backend answers 409 if already rated.
  Future<void> rateBooking({
    required String bookingId,
    required int rating,
    String? feedback,
  }) async {
    await _apiClient.post(
      '/api/v1/bookings/$bookingId/rate',
      data: {
        'rating': rating,
        if (feedback != null && feedback.trim().isNotEmpty)
          'feedback': feedback.trim(),
      },
    );
  }

  Future<void> cancelBooking({required String bookingId}) async {
    try {
      final response = await _apiClient.delete(
        '/api/v1/bookings/$bookingId/cancel',
      );

      // Check if cancellation was successful
      if (response.statusCode != 200 && response.statusCode != 204) {
        // Try to extract error message from response
        String errorMessage = 'Failed to cancel booking';
        try {
          final data = response.data;
          if (data is Map<String, dynamic> && data.containsKey('message')) {
            errorMessage = data['message'].toString();
          }
        } catch (e) {
          // If parsing fails, use status code
          errorMessage =
              'Failed to cancel booking (Status: ${response.statusCode})';
        }
        throw ApiMessageException(errorMessage);
      }
    } catch (e) {
      // If it's already an Exception, rethrow it
      if (e is Exception) {
        rethrow;
      }
      // Otherwise wrap it
      throw ApiMessageException('Failed to cancel booking: $e');
    }
  }

  /// Fetch recent bookings to use as recent pickup/dropoff locations.
  Future<List<RecentTrip>> getRecentLocations({int limit = 10}) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/bookings/recent',
        queryParams: {'limit': limit},
      );

      final data = response.data['data'];
      if (data is List) {
        return data
            .map((e) => RecentTrip.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
