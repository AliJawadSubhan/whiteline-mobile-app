import 'dart:developer';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/booking_history/cancelled_ride_details_screen.dart';
import 'package:customerapp/screens/trip/booking_received_screen.dart';
import 'package:customerapp/screens/trip/trip_completed_screen.dart';
import 'package:customerapp/screens/trip/trip_inprogress_screen.dart';
import 'package:customerapp/screens/trip/trip_started_screen.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The screen that shows a booking in the given API [status].
///
/// Single source of truth for Booking History and notifications.
Widget bookingScreenForStatus({
  required String status,
  required String bookingId,
  required Widget Function() cancelledScreen,
  bool showRatingPrompt = false,
}) {
  switch (status) {
    case 'en_route':
    case 'arrived':
      return TripStartedScreen(bookingId: bookingId);
    case 'driver_assigned':
    case 'trip_started':
    case 'started':
    case 'in_progress':
      return TripInProgressScreen(bookingId: bookingId);
    case 'completed':
      return TripCompletedScreen(
        bookingId: bookingId,
        showRatingPrompt: showRatingPrompt,
      );
    case 'cancelled':
      return cancelledScreen();
    default: // pending, confirmed
      return RequestReceivedScreen(
        bookingId: bookingId,
        isFromBookingHistory: true,
      );
  }
}

/// Opens a booking when only its id is known, i.e. from a notification.
///
/// A notification can be old, so the booking's current status is fetched first
/// and decides which screen opens.
class BookingNavigation {
  BookingNavigation._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isOpening = false;
  static bool _startupDone = false;
  static String? _pendingBookingId;

  /// The booking id in a push notification's data, if it has one.
  static String? bookingIdFromPush(Map<String, dynamic> data) {
    final id = (data['booking_id'] ?? data['bookingId'])?.toString().trim();
    return id == null || id.isEmpty ? null : id;
  }

  /// A phone notification was tapped. When that tap launched the app, the
  /// booking waits until Home is open, so Back leads to Home.
  static void openFromPush(Map<String, dynamic> data) {
    final id = bookingIdFromPush(data);
    if (id == null) {
      log('Push tapped without a booking_id: $data');
      return;
    }
    if (!_startupDone) {
      _pendingBookingId = id;
      return;
    }
    final navigator = navigatorKey.currentState;
    final loggedIn = PrefsManager()
        .getString(PrefsManager.accessTokenKey)
        .isNotEmpty;
    if (navigator != null && loggedIn) open(navigator, id);
  }

  /// The splash screen is about to leave. A booking waiting to be opened is
  /// dropped when it doesn't lead to Home (not logged in).
  static void startupFinished({required bool goingHome}) {
    _startupDone = true;
    if (!goingHome) _pendingBookingId = null;
  }

  /// Called once Home is on screen.
  static void openPending(NavigatorState navigator) {
    final id = _pendingBookingId;
    _pendingBookingId = null;
    if (id != null) open(navigator, id);
  }

  static Future<void> open(
    NavigatorState navigator,
    String bookingId, {
    BookingService? service,
  }) async {
    if (_isOpening) return;
    _isOpening = true;

    final loader = DialogRoute<void>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    navigator.push(loader);

    BookingData? booking;
    String? error;
    try {
      final response = await (service ?? BookingService()).getBookingDetails(
        bookingId: bookingId,
      );
      booking = response.data;
    } catch (e) {
      log('Could not open booking $bookingId: $e');
      error = e is ApiMessageException
          ? e.message
          : 'error_something_wrong'.tr();
    } finally {
      _isOpening = false;
    }

    if (!navigator.mounted) return;
    // Remove this exact route: a "session expired" dialog may be on top.
    if (loader.isActive) navigator.removeRoute(loader);

    if (booking == null) {
      ScaffoldMessenger.of(
        navigator.context,
      ).showSnackBar(SnackBar(content: Text(error!)));
      return;
    }

    final data = booking;
    navigator.push(
      MaterialPageRoute(
        builder: (_) => bookingScreenForStatus(
          status: data.status,
          bookingId: data.id,
          showRatingPrompt: true,
          cancelledScreen: () => _cancelledScreen(data),
        ),
      ),
    );
  }

  static Widget _cancelledScreen(BookingData booking) {
    final scheduled = booking.scheduledDatetime.toLocal();
    return CancelledRideScreen(
      bookingId: booking.bookingNumber,
      pickupLocation: booking.pickupAddress,
      dropoffLocation: booking.dropoffAddress,
      vehicleType: booking.vehicleClass.className,
      scheduledDate: DateTimeFormatter.formatDate(scheduled),
      scheduledTime: DateTimeFormatter.formatTime(scheduled),
      cancellationDate: DateTimeFormatter.formatDateTime(booking.updatedAt),
      cancellationTime: '',
      paymentStatus: booking.paymentStatus,
      totalFare: booking.totalFare,
    );
  }
}
