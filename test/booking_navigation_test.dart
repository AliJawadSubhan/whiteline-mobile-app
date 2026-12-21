import 'dart:async';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/trip/booking_received_screen.dart';
import 'package:customerapp/screens/trip/trip_completed_screen.dart';
import 'package:customerapp/screens/trip/trip_inprogress_screen.dart';
import 'package:customerapp/screens/trip/trip_started_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBookingService extends Fake implements BookingService {
  final result = Completer<BookingDetailsResponse>();
  int calls = 0;

  @override
  Future<BookingDetailsResponse> getBookingDetails({
    required String bookingId,
  }) {
    calls++;
    return result.future;
  }
}

void main() {
  const cancelled = SizedBox(key: Key('cancelled'));
  Widget screenFor(String status, {bool prompt = false}) =>
      bookingScreenForStatus(
        status: status,
        bookingId: 'b1',
        showRatingPrompt: prompt,
        cancelledScreen: () => cancelled,
      );

  test('each status opens its own screen', () {
    for (final s in ['pending', 'confirmed', 'something_new']) {
      expect(screenFor(s), isA<RequestReceivedScreen>(), reason: s);
    }
    for (final s in ['en_route', 'arrived']) {
      expect(screenFor(s), isA<TripStartedScreen>(), reason: s);
    }
    for (final s in [
      'driver_assigned',
      'trip_started',
      'started',
      'in_progress',
    ]) {
      expect(screenFor(s), isA<TripInProgressScreen>(), reason: s);
    }
    expect(screenFor('completed'), isA<TripCompletedScreen>());
    expect(screenFor('cancelled'), same(cancelled));
  });

  test('completed asks for a rating only when told to', () {
    expect(
      (screenFor('completed') as TripCompletedScreen).showRatingPrompt,
      isFalse,
    );
    expect(
      (screenFor('completed', prompt: true) as TripCompletedScreen)
          .showRatingPrompt,
      isTrue,
    );
  });

  test('reads the booking id from push data', () {
    expect(BookingNavigation.bookingIdFromPush({'booking_id': 'b1'}), 'b1');
    expect(BookingNavigation.bookingIdFromPush({'bookingId': 'b1'}), 'b1');
    expect(BookingNavigation.bookingIdFromPush({'booking_id': ''}), isNull);
    expect(BookingNavigation.bookingIdFromPush({}), isNull);
  });

  testWidgets('double tap loads once; failure shows the error', (tester) async {
    final service = _FakeBookingService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                final navigator = Navigator.of(context);
                BookingNavigation.open(navigator, 'b1', service: service);
                BookingNavigation.open(navigator, 'b1', service: service);
              },
              child: const Text('tap'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('tap'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(service.calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.result.completeError(const ApiMessageException('Not found'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Not found'), findsOneWidget);
    expect(find.text('tap'), findsOneWidget);
  });
}
