import 'package:provider/provider.dart';
import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/bottomsheets/extra_assistance_bottomsheet.dart';
import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/models/bookings/booking_request.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/models/bookings/create_booking_models.dart';
import 'package:customerapp/models/bookings/payment_confirmation_response.dart';
import 'package:customerapp/models/bookings/fare.dart';
import 'package:customerapp/screens/payment/payment_success_screen.dart';
import 'package:customerapp/screens/payment/paytabs_webview_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/fare_row_widget.dart';
import 'package:customerapp/widgets/location_pickup_dropoff.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:paymob/paymob.dart';
import 'package:shimmer/shimmer.dart';

class SummaryScreen extends StatefulWidget {
  final BookingRequest bookingRequest;

  const SummaryScreen({super.key, required this.bookingRequest});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final BookingService _bookingService = BookingService();

  bool _isLoadingFare = true;
  String? _fareError;
  FareResponse? _fareResponse;

  bool _isProcessingPayment = false;
  // True while Paymob's native sheet is on screen; it shows its own loader,
  // so our overlay is hidden to avoid two spinners.
  bool _isPaymobSheetOpen = false;
  String _paymentStatusMessage = '';
  String? _paymentError;
  String? _bookingId;
  String? checkoutId;

  /// Set once the backend confirms the booking is paid. After this the
  /// pay button is never shown again.
  bool _paymentCompleted = false;

  /// Payment outcome not known yet (gateway pending / webhook not received).
  /// Primary action becomes "Check payment status" instead of "Pay".
  bool _paymentPending = false;

  @override
  void initState() {
    _printBookingData(widget.bookingRequest);
    _calculateFare();
    super.initState();
  }

  Future<void> _calculateFare() async {
    final request = widget.bookingRequest;

    if (request.selectedVehicleClass == null ||
        request.pickupLocation.location == null ||
        request.destinationLocation?.location == null) {
      setState(() {
        _isLoadingFare = false;
        _fareError = 'error_missing_location_vehicle'.tr();
      });
      return;
    }

    try {
      final response = await _bookingService.calculateFare(
        vehicleId: request.selectedVehicle!.id,
        vehicleClassId: request.selectedVehicleClass!.id,
        serviceType:
            (request.bookingType == BookingType.dayService
                ? request.dayServiceType?.apiValue
                : request.bookingType.apiValue) ??
            "",
        pickupLat: request.pickupLocation.location.latitude,
        pickupLng: request.pickupLocation.location.longitude,
        dropoffLat: request.destinationLocation!.location.latitude,
        dropoffLng: request.destinationLocation!.location.longitude,
        durationHours: request.durationHours,
      );

      if (mounted) {
        setState(() {
          _fareResponse = response;
          _isLoadingFare = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingFare = false;
          _fareError = _handleError(e);
        });
      }
    }
  }

  Future<void> _handlePayment() async {
    // Re-entry guard: a double tap, or a tap after the payment already went
    // through, must never create another booking or charge again.
    if (_fareResponse == null || _isProcessingPayment || _paymentCompleted) {
      return;
    }

    setState(() {
      _isProcessingPayment = true;
      _paymentError = null;
      _paymentStatusMessage = _bookingId == null
          ? 'creating_booking'.tr()
          : 'initiating_payment'.tr();
    });

    try {
      // Create the booking only once per summary screen. Retries (after a
      // failed/cancelled/pending payment) reuse the same booking.
      var bookingId = _bookingId;
      if (bookingId == null) {
        final bookingResponse = await _createBooking();
        if (bookingResponse == null) return;
        bookingId = bookingResponse.id;
        _bookingId = bookingId;
      } else if (await _isBookingPaid(bookingId)) {
        // The earlier attempt actually succeeded (e.g. webhook arrived late).
        _goToSuccess(bookingId);
        return;
      }

      setState(() => _paymentStatusMessage = 'initiating_payment'.tr());
      final paymentIntention = await _bookingService.initiatePayment(
        bookingId: bookingId,
      );
      // Paymob: backend returned SDK credentials → open the native sheet.
      if (paymentIntention.isPaymob) {
        setState(() => _paymentStatusMessage = 'opening_payment_gateway'.tr());
        await _launchPaymobSDK(paymentIntention);
        return;
      }

      // Any other gateway (e.g. PayTabs) → hosted checkout in a WebView.
      if (paymentIntention.checkoutUrl.isEmpty) {
        throw Exception('Payment gateway did not return a checkout URL.');
      }

      setState(() {
        _isProcessingPayment = false;
        _paymentStatusMessage = '';
      });
      checkoutId = paymentIntention.checkoutId;
      await _openPaytabsCheckout(
        checkoutUrl: paymentIntention.checkoutUrl,
        checkoutIdFromIntention: paymentIntention.transactionId,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
          _paymentError = _handleError(e);
        });
      }
    }
  }

  Future<BookingResponse?> _createBooking() async {
    try {
      final data = widget.bookingRequest;

      final response = await _bookingService.createBooking(
        serviceType: data.bookingType == BookingType.dayService
            ? data.dayServiceType?.apiValue ?? "day_service"
            : data.bookingType.apiValue,
        vehicleClassId: data.selectedVehicleClass?.id ?? "",
        vehicleId: data.selectedVehicle?.id ?? "",
        pickupAddress: data.pickupLocation.address,
        pickupLat: data.pickupLocation.location.latitude,
        pickupLng: data.pickupLocation.location.longitude,
        dropoffAddress: data.destinationLocation?.address ?? "",
        dropoffLat: data.destinationLocation?.location.latitude ?? 0,
        dropoffLng: data.destinationLocation?.location.longitude ?? 0,
        scheduledDatetime: data.pickupDateTime ?? DateTime.now(),
        flightNumber: data.flightNumber,
        terminal: data.terminal,
        durationHours: data.durationHours,
        isGuestBooking: data.isForGuest,
        guestPassenger: data.isForGuest
            ? {
                'name': data.guestInfo!.name,
                'phone': data.guestInfo!.phoneNumber,
                'email': data.guestInfo!.email,
              }
            : null,
      );

      return response;
    } catch (e) {
      if (mounted) {
        setState(() {
          _paymentError = _handleError(e);
          _isProcessingPayment = false;
        });
      }
      return null;
    }
  }

  Future<void> _launchPaymobSDK(PaymentIntentionResponse payment) async {
    setState(() => _isPaymobSheetOpen = true);
    try {
      final result = await Paymob.pay(
        publicKey: payment.publicKey,
        clientSecret: payment.clientSecret,
        appName: 'Whiteline',
        buttonBackgroundColor: AppTheme.gradientGreenEnd,
        buttonTextColor: Colors.white,
        saveCardDefault: false,
        showSaveCard: true,
      );

      if (!mounted) return;
      setState(() => _isPaymobSheetOpen = false);

      if (result.isSuccessful) {
        await _verifyPaymobPayment();
      } else if (result.status == PaymobTransactionStatus.rejected) {
        setState(() {
          _isProcessingPayment = false;
          _paymentError = 'payment_rejected'.tr();
        });
      } else if (result.status == PaymobTransactionStatus.pending) {
        // The charge may still go through: don't offer "Pay" again.
        setState(() {
          _isProcessingPayment = false;
          _paymentPending = true;
          _paymentError = 'payment_pending_check_later'.tr();
        });
      } else {
        setState(() {
          _isProcessingPayment = false;
          _paymentError = result.errorMessage ?? 'error_payment_failed'.tr();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPaymobSheetOpen = false;
          _isProcessingPayment = false;
          _paymentError = '${'error_payment_failed'.tr()} ${_handleError(e)}';
        });
      }
    }
  }

  /// After the Paymob sheet reports success, confirm with the backend.
  /// Paymob marks the booking paid via webhook, which can lag a few seconds,
  /// so poll the transaction a few times before giving up.
  Future<void> _verifyPaymobPayment() async {
    final bookingId = _bookingId;
    if (bookingId == null) return;
    await _pollPaymentStatus(bookingId);
  }

  /// Polls the backend for the booking's transaction until it is paid,
  /// failed, or still pending after [attempts] tries. Gateways mark the
  /// booking paid via webhook, which can lag a few seconds behind the UI.
  ///
  /// - paid    → success screen (button never shown again)
  /// - pending → "Check payment status" button, NOT "Pay" (avoids double charge)
  /// - failed  → "Pay" again, reusing the same booking
  Future<void> _pollPaymentStatus(
    String bookingId, {
    int attempts = 6,
    Duration delay = const Duration(seconds: 2),
  }) async {
    if (!mounted || _paymentCompleted) return;

    setState(() {
      _isProcessingPayment = true;
      _paymentStatusMessage = 'payment_status'.tr();
      _paymentError = null;
    });

    try {
      for (var i = 0; i < attempts; i++) {
        final status = await _bookingService.checkPaymentStatus(
          bookingId: bookingId,
        );
        if (!mounted) return;

        if (status.isSuccessful) {
          _goToSuccess(bookingId);
          return;
        }
        if (!status.isPending) {
          setState(() {
            _isProcessingPayment = false;
            _paymentPending = false;
            _paymentError = 'error_payment_failed'.tr();
          });
          return;
        }
        if (i < attempts - 1) {
          await Future.delayed(delay);
          if (!mounted) return;
        }
      }

      setState(() {
        _isProcessingPayment = false;
        _paymentPending = true;
        _paymentError = 'payment_pending_check_later'.tr();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
          // Unknown outcome: keep the user on "check status" rather than
          // letting them pay a second time.
          _paymentPending = true;
          _paymentError =
              '${'error_failed_check_payment_status'.tr()} ${_handleError(e)}';
        });
      }
    }
  }

  /// Best-effort check used before retrying payment on an existing booking.
  Future<bool> _isBookingPaid(String bookingId) async {
    try {
      final status = await _bookingService.checkPaymentStatus(
        bookingId: bookingId,
      );
      return status.isSuccessful;
    } catch (_) {
      return false;
    }
  }

  void _goToSuccess(String bookingId) {
    if (!mounted || _paymentCompleted) return;
    setState(() {
      _paymentCompleted = true;
      _paymentPending = false;
      _isProcessingPayment = false;
      _paymentError = null;
    });
    final fare = _fareResponse!;
    context.read<BookingProvider>().clearBooking();
    // Drop the booking-flow screens (summary, vehicle selection, …) so the
    // back gesture can't return to "Confirm & Pay" for a paid booking.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => PaymentSuccessScreen(
          bookingId: bookingId,
          fare: fare,
          amount: '${fare.totalFare.toStringAsFixed(2)} ${'sar'.tr()}',
        ),
      ),
      (route) => route.isFirst,
    );
  }

  Future<void> _openPaytabsCheckout({
    required String checkoutUrl,
    required String checkoutIdFromIntention,
  }) async {
    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaytabsWebViewScreen(
          checkoutUrl: checkoutUrl,
          bookingId: _bookingId!,
          onRedirectDetected: (bookingId) async {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _confirmPaytabsPayment(
                bookingId: bookingId,
                checkoutId: checkoutId ?? "",
              );
            });
          },
        ),
      ),
    );
  }

  Future<void> _confirmPaytabsPayment({
    required String bookingId,
    required String checkoutId,
  }) async {
    if (!mounted || _paymentCompleted) return;

    setState(() {
      _isProcessingPayment = true;
      _paymentStatusMessage = 'payment_status'.tr();
      _paymentError = null;
    });

    try {
      final confirmation = await _bookingService.confirmPaytabsPayment(
        bookingId: bookingId,
        checkoutId: checkoutId,
      );

      if (!mounted) return;

      if (confirmation.isSuccessful) {
        _goToSuccess(bookingId);
        return;
      }

      final status = confirmation.status?.toLowerCase();
      if (status == null || status == 'pending') {
        // Gateway hasn't settled yet (this is what showed
        // "Payment status: pending"). Poll instead of re-enabling Pay.
        await _pollPaymentStatus(bookingId);
        return;
      }

      setState(() {
        _isProcessingPayment = false;
        _paymentPending = false;
        _paymentError =
            confirmation.message ??
            '${'payment_status'.tr()} ${confirmation.status}';
      });
    } catch (e) {
      if (!mounted) return;
      // Confirm call failed; the payment may still have gone through.
      await _pollPaymentStatus(bookingId, attempts: 3);
    }
  }

  /// "Check payment status" button shown while a payment is pending.
  Future<void> _recheckPendingPayment() async {
    final bookingId = _bookingId;
    if (bookingId == null || _isProcessingPayment) return;
    await _pollPaymentStatus(bookingId, attempts: 3);
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        final message = responseData['message'];
        if (message != null && message.toString().isNotEmpty) {
          return message.toString();
        }
      }
      switch (error.response?.statusCode) {
        case 400:
          return 'error_invalid_request'.tr();
        case 401:
          return 'error_unauthorized'.tr();
        case 429:
          return 'error_too_many_attempts'.tr();
        default:
          if (error.error?.toString().contains('timeout') ?? false) {
            return 'error_connection_timeout'.tr();
          }
          return error.message ?? 'error_something_wrong'.tr();
      }
    }
    return error.toString();
  }

  void _printBookingData(BookingRequest request) {
    print('═══════════════════════════════════════');
    print('📋 BOOKING SUMMARY');
    print('═══════════════════════════════════════');
    print('\n📌 BOOKING TYPE');
    print('  • Type: ${request.bookingType.name}');
    print('\n📍 LOCATIONS');
    print('  • Pickup: ${request.pickupLocation.name}');
    print('  • Address: ${request.pickupLocation.address}');
    if (request.destinationLocation != null) {
      print('  • Destination: ${request.destinationLocation!.name}');
      print('  • Destination Address: ${request.destinationLocation!.address}');
    }
    print('\n⏰ DATE & TIME');
    print('  • Pickup: ${request.pickupDateTime}');

    if (request.bookingType == BookingType.airport) {
      print('\n✈️ AIRPORT DETAILS');
      if (request.flightNumber != null) {
        print('  • Flight Number: ${request.flightNumber}');
      }
      if (request.terminal != null) {
        print('  • Terminal: ${request.terminal}');
      }
    }

    if (request.bookingType == BookingType.dayService) {
      print('\n📅 DAY SERVICE DETAILS');
      if (request.dayServiceType != null) {
        print('  • Service Type: ${request.dayServiceType!.name}');
      }
    }

    print('\n👤 GUEST INFORMATION');
    print('  • Booking For: ${request.isForGuest ? "Guest" : "Myself"}');
    if (request.isForGuest && request.guestInfo != null) {
      print('  • Guest Name: ${request.guestInfo!.name}');
      print('  • Guest Phone: ${request.guestInfo!.phoneNumber}');
      print('  • Guest Email: ${request.guestInfo!.email}');
    }

    if (request.selectedVehicle != null) {
      print('\n🚗 VEHICLE DETAILS');
      print('  • Vehicle: ${request.selectedVehicle!.displayName}');
    }

    if (request.selectedVehicleClass != null) {
      print('  • Class: ${request.selectedVehicleClass!.name}');
      print(
        '  • Passenger Capacity: ${request.selectedVehicleClass!.passengerCapacity}',
      );
      print(
        '  • Luggage Capacity: ${request.selectedVehicleClass!.luggageCapacity}',
      );
    }

    print('\n═══════════════════════════════════════');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('summary'.tr())),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRideSummaryCard(),
                        const SizedBox(height: 16),
                        _buildWhatsIncluded(),
                        const SizedBox(height: 16),
                        _buildFareSummary(),
                        const SizedBox(height: 16),
                        _buildExtraAssistance(context),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (_paymentError != null) _buildPaymentError(),
                if (!_isLoadingFare &&
                    !_isProcessingPayment &&
                    !_paymentCompleted)
                  _paymentPending
                      ? _buildPendingButtons()
                      : _buildNextButton(context),
              ],
            ),
            if (_isProcessingPayment && !_isPaymobSheetOpen)
              _buildPaymentOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOverlay() {
    return Container(
      color: Colors.white.withOpacity(0.5),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppTheme.gradientGreenStart),
            const SizedBox(height: 16),
            if (_paymentStatusMessage.isNotEmpty)
              Text(
                _paymentStatusMessage,
                style: const TextStyle(color: Color(0xFF20272A), fontSize: 13),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentError() {
    return Container(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _paymentError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRideSummaryCard() {
    final bookingRequest = widget.bookingRequest;
    return Container(
      padding: const EdgeInsets.only(top: 16, left: 16, bottom: 16, right: 4),
      decoration: BoxDecoration(
        color: const Color(0xfff1F4F8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LocationPickupDropoff(
                        pickupAddress: bookingRequest.pickupLocation.address,
                        dropoffAddress:
                            bookingRequest.destinationLocation?.address ?? "",
                        pickupLabel: 'pickup'.tr(),
                        dropoffLabel: 'drop_off'.tr(),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        bookingRequest.selectedVehicle?.vehicleFrontPhotoUrl ??
                            "",
                        width: 110,
                        height: 70,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(color: Colors.white),
                const SizedBox(height: 12),
                if (bookingRequest.bookingType == BookingType.airport) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.flight_land,
                        size: 16,
                        color: Color(0xFF11A0B3),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${'flight_number_label'.tr()}: ${bookingRequest.flightNumber}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white),
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bookingRequest.selectedVehicleClass?.name ??
                          'executive_chauffeur'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      DateTimeFormatter.formatDateTime(
                        bookingRequest.pickupDateTime ?? DateTime.now(),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildWhatsIncluded() {
    final request = widget.bookingRequest;
    final isAirport = request.bookingType == BookingType.airport;
    // Meet & Greet happens in the arrivals hall, so it only applies to
    // airport arrivals. Flight tracking only applies to airport bookings.
    final isArrival = isAirport && (request.isAirportArrival ?? true);

    final items = <String>[
      if (isArrival) 'fare_inclusions_meet_greet'.tr(),
      if (isAirport) 'fare_inclusions_flight_tracking'.tr(),
      'fare_inclusions_60_mins_waiting'.tr(),
      'fare_inclusions_free_cancellation_4h'.tr(),
      'fare_inclusions_bottled_water_wifi'.tr(),
      'fare_inclusions_tolls_parking'.tr(),
    ];
    final inclusions = <List<String>>[
      for (var i = 0; i < items.length; i += 2)
        [items[i], if (i + 1 < items.length) items[i + 1]],
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'whats_included'.tr(),
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ...inclusions.map((pair) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _InclusionItem(text: pair[0])),
                  Expanded(
                    child: pair.length > 1
                        ? _InclusionItem(text: pair[1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFareSummary() {
    if (_isLoadingFare) return _buildSkeletonFare();
    if (_fareError != null || _fareResponse == null) return _buildErrorFare();

    final fare = _fareResponse!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'fare_summary'.tr(),
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          FareRow(
            label: 'base_fare'.tr(),
            value: '${'sar'.tr()} ${fare.baseFare.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 10),
          FareRow(
            label: 'vat'.tr(),
            value: '${'sar'.tr()} ${fare.vatAmount.toStringAsFixed(2)}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: Color(0xFFEEEEEE), thickness: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total_amount'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${'sar'.tr()} ${fare.totalFare.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppTheme.gradientGreenStart,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonFare() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        period: const Duration(milliseconds: 1400),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 120,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            _buildSkeletonFareRow(),
            const SizedBox(height: 10),
            _buildSkeletonFareRow(),
            const SizedBox(height: 10),
            _buildSkeletonFareRow(),
            const SizedBox(height: 14),
            Container(height: 1, color: Colors.white.withOpacity(0.5)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 100,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  width: 120,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonFareRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 80,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Container(
          width: 100,
          height: 16,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorFare() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
          const SizedBox(height: 8),
          Text(
            _fareError ?? 'error_failed_calculate_fare'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 14),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _calculateFare,
            child: Text(
              'retry'.tr(),
              style: const TextStyle(
                color: AppTheme.gradientGreenStart,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtraAssistance(BuildContext context) {
    return GestureDetector(
      onTap: () => ExtraAssistanceBottomSheet.show(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: const Icon(Icons.info, color: AppTheme.gradientGreenStart),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 14,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '${'extra_assistance'.tr()} ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: 'read_critical_notes'.tr()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: AppButton(
        text:
            '${'confirm_and_pay'.tr()} ${_fareResponse?.totalFare.toStringAsFixed(2) ?? "0.00"} ${'sar'.tr()}',
        icon: const HeroIcon(
          HeroIcons.creditCard,
          color: Colors.white,
          size: 18,
        ),
        onPressed: _handlePayment,
      ),
    );
  }

  Widget _buildPendingButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            text: 'check_payment_status'.tr(),
            icon: const HeroIcon(
              HeroIcons.arrowPath,
              color: Colors.white,
              size: 18,
            ),
            onPressed: _recheckPendingPayment,
          ),
          // Escape hatch for an abandoned checkout that stays "pending".
          // Reuses the same booking and re-checks paid status first, so it
          // can't create a second booking.
          TextButton(
            onPressed: () {
              setState(() => _paymentPending = false);
              _handlePayment();
            },
            child: Text(
              'retry'.tr(),
              style: const TextStyle(
                color: AppTheme.gradientGreenStart,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InclusionItem extends StatelessWidget {
  final String text;

  const _InclusionItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: Color(0xFF2ECC71),
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF20272A), fontSize: 12),
          ),
        ),
      ],
    );
  }
}
