import 'dart:async';

import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/trip/cancel_ride/confirm_cancellation.dart';
import 'package:customerapp/screens/trip/trip_completed_screen.dart';
import 'package:customerapp/screens/trip/trip_inprogress_screen.dart';
import 'package:customerapp/screens/trip/trip_started_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/cancel_button.dart';
import 'package:customerapp/widgets/location_pickup_dropoff.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:customerapp/widgets/driver_rating_badge.dart';
import 'package:flutter/material.dart';

enum BookingStep {
  requestReceived,
  bookingConfirmed,
  chauffeurAssigned,
  tripReminder,
}

class RequestReceivedScreen extends StatefulWidget {
  final String bookingId;
  final bool isFromBookingHistory;
  const RequestReceivedScreen({
    super.key,
    this.isFromBookingHistory = false,
    required this.bookingId,
  });

  @override
  State<RequestReceivedScreen> createState() => _RequestReceivedScreenState();
}

class _RequestReceivedScreenState extends State<RequestReceivedScreen> {
  final BookingService _bookingService = BookingService();
  BookingStep _currentStep = BookingStep.requestReceived;
  BookingData? _bookingDetails;
  bool _isLoading = true;
  String? _errorMessage;

  Timer? _pollingTimer;
  static const Duration _pollingInterval = Duration(seconds: 10);
  String? _lastKnownStatus;

  bool get _isDriverAccepted {
    final b = _bookingDetails;
    if (b == null) return false;
    return b.driver != null && b.driverAcceptedAt != null;
  }

  void _updateStepBasedOnStatus(BookingData booking) {
    switch (booking.status) {
      case 'pending':
        _currentStep = booking.driver != null
            ? BookingStep.chauffeurAssigned
            : BookingStep.requestReceived;
        break;

      case 'confirmed':
      case 'accepted':
      case 'driver_assigned':
      case 'assigned':
        if (booking.driver != null) {
          _currentStep = booking.driverAcceptedAt != null
              ? BookingStep.tripReminder
              : BookingStep.chauffeurAssigned;
        } else {
          _currentStep = BookingStep.bookingConfirmed;
        }
        break;

      case 'en_route':
      case 'driver_arrived':
      case 'arrived':
      case 'trip_started':
      case 'in_progress':
        _currentStep = BookingStep.tripReminder;
        break;

      default:
        _currentStep = BookingStep.requestReceived;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBookingDetails();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchBookingDetails({bool isPolling = false}) async {
    if (!isPolling) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await _bookingService.getBookingDetails(
        bookingId: widget.bookingId,
      );

      if (!mounted) return;

      final newBooking = response.data;
      final previousStatus = _lastKnownStatus;

      setState(() {
        _bookingDetails = newBooking;
        _isLoading = false;
        _errorMessage = null;
        _updateStepBasedOnStatus(newBooking);
        _lastKnownStatus = newBooking.status;
      });

      if (!isPolling) {
        _startPolling();
      }

      if (isPolling &&
          previousStatus != null &&
          previousStatus != newBooking.status) {
        _handleStatusChange(newBooking.status);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '${'error_failed_load_booking_details'.tr()}$e';
        _isLoading = false;
      });
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      _fetchBookingDetails(isPolling: true);
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void _handleStatusChange(String newStatus) {
    switch (newStatus) {
      case 'en_route':
        _stopPolling();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripStartedScreen(bookingId: widget.bookingId),
          ),
        );
        break;

      case 'arrived':
      case 'in_progress':
      case 'trip_started':
        _stopPolling();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripInProgressScreen(bookingId: widget.bookingId),
          ),
        );
        break;

      case 'completed':
        _stopPolling();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripCompletedScreen(
              bookingId: widget.bookingId,
              showRatingPrompt: true,
            ),
          ),
        );
        break;

      case 'cancelled':
        _stopPolling();
        Navigator.pop(context);
        break;

      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.isFromBookingHistory,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('request_received'.tr()),
          leading: IconButton(
            onPressed: () {
              widget.isFromBookingHistory
                  ? Navigator.pop(context)
                  : Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (builder) => const HomeScreen(),
                      ),
                      (route) => false,
                    );
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? _buildErrorWidget()
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 24),
            AppButton(text: 'retry'.tr(), onPressed: _fetchBookingDetails),
            const SizedBox(height: 12),
            AppButton(
              text: 'back_to_home'.tr(),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (builder) => const HomeScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final booking = _bookingDetails!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(onTap: () {}, child: _buildHeroImage()),
                const SizedBox(height: 24),
                _buildStatus(),
                const SizedBox(height: 24),
                _buildBookingSummary(booking),
                const SizedBox(height: 24),
                _buildTimeline(),
                const SizedBox(height: 24),
                _buildSecureTrip(),
                const SizedBox(height: 24),
                _buildBottomButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/req_received_banner.png'),
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildStatus() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppTheme.gradientGreenStart,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 6),
            Text(
              _getStatusTitle(),
              style: const TextStyle(
                color: Color(0xFF20272A),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _getStatusSubtitle(),
          style: const TextStyle(color: Color(0xFF868787), fontSize: 13),
        ),
      ],
    );
  }

  String _getStatusTitle() {
    switch (_currentStep) {
      case BookingStep.requestReceived:
        return 'booking_request_received'.tr();
      case BookingStep.bookingConfirmed:
        return 'booking_confirmed'.tr();
      case BookingStep.chauffeurAssigned:
        return 'chauffeur_assigned_title'.tr();
      case BookingStep.tripReminder:
        return 'trip_reminder_set'.tr();
    }
  }

  String _getStatusSubtitle() {
    switch (_currentStep) {
      case BookingStep.requestReceived:
        return 'finding_best_chauffeur'.tr();
      case BookingStep.bookingConfirmed:
        return 'booking_received_message'.tr();
      case BookingStep.chauffeurAssigned:
        return 'chauffeur_assigned_to_ride'.tr();
      case BookingStep.tripReminder:
        return 'reminder_30min_before_pickup'.tr();
    }
  }

  Widget _buildBookingSummary(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'booking_summary'.tr(),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "#${booking.bookingNumber}",
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: LocationPickupDropoff(
                  pickupAddress: booking.pickupAddress,
                  dropoffAddress: booking.dropoffAddress,
                  pickupLabel: 'pickup'.tr(),
                  dropoffLabel: 'drop_off'.tr(),
                ),
              ),
              Image.network(
                booking.vehicle?.vehicleFrontPhotoUrl ?? "",
                width: 110,
                height: 75,
                fit: BoxFit.fitWidth,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(thickness: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (booking.bookingType == 'airport')
                    Text(
                      'airport_transfer'.tr(),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                      ),
                    ),
                  Text(
                    booking.vehicleClass.name ?? 'first_class_suv'.tr(),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                DateTimeFormatter.formatDateTime(booking.scheduledDatetime),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _TimelineItem(
            step: 1,
            title: 'booking_confirmed'.tr(),
            subtitle: 'booking_received_message'.tr(),
            time:
                '${DateTimeFormatter.formatShortDate(_bookingDetails!.createdAt!)} ${DateTimeFormatter.formatTime(_bookingDetails!.createdAt!)}',
            isActive: _currentStep.index >= BookingStep.bookingConfirmed.index,
            isCompleted: true,
            bookingDetails: _bookingDetails!,
          ),
          _TimelineItem(
            step: 2,
            title: _currentStep.index >= BookingStep.chauffeurAssigned.index
                ? 'chauffeur_assigned_title'.tr()
                : 'searching_chauffeur'.tr(),
            subtitle: _currentStep.index >= BookingStep.chauffeurAssigned.index
                ? (_isDriverAccepted
                      ? 'chauffeur_assigned_to_ride'.tr()
                      : 'chauffeur_assigned'.tr())
                : 'chauffeur_assigned_shortly'.tr(),
            time: _currentStep.index >= BookingStep.chauffeurAssigned.index
                ? (_isDriverAccepted
                      ? "${DateTimeFormatter.formatShortDate(_bookingDetails!.driverAcceptedAt!)} ${DateTimeFormatter.formatTime(_bookingDetails!.driverAcceptedAt!)}"
                      : '')
                : '',
            isActive: _currentStep.index >= BookingStep.chauffeurAssigned.index,
            isCompleted:
                _currentStep.index >= BookingStep.chauffeurAssigned.index &&
                _isDriverAccepted,
            showDriver:
                _currentStep.index >= BookingStep.chauffeurAssigned.index &&
                _isDriverAccepted,
            bookingDetails: _bookingDetails!,
          ),
          _TimelineItem(
            step: 3,
            title: 'trip_reminder'.tr(),
            subtitle: 'reminder_30min_before_pickup'.tr(),
            time: 'mins_30_before'.tr(),
            isActive: _currentStep.index >= BookingStep.tripReminder.index,
            isCompleted: _currentStep.index >= BookingStep.tripReminder.index,
            isLast: true,
            bookingDetails: _bookingDetails!,
          ),
        ],
      ),
    );
  }

  Widget _buildSecureTrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F6FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFBFE0E6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified_user,
              color: Color(0xFF11A0B3),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'secure_trip'.tr(),
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'whiteline_drivers_trusted'.tr(),
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Column(
      children: [
        if (!widget.isFromBookingHistory) ...[
          AppButton(
            text: 'back_to_home'.tr(),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (builder) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        CancelButton(
          title: 'cancel_request'.tr(),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => ConfirmCancellationSheet(
                bookingId: widget.bookingId,
                onCancelled: () {
                  Navigator.pop(context);
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final int step;
  final String title;
  final String subtitle;
  final String time;
  final bool isActive;
  final bool isCompleted;
  final bool isLast;
  final bool showDriver;
  final BookingData bookingDetails;

  const _TimelineItem({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isActive = false,
    this.isCompleted = false,
    this.isLast = false,
    this.showDriver = false,
    required this.bookingDetails,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted || isActive
                      ? AppTheme.gradientGreenStart
                      : const Color(0xFFE4F6FA),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted || isActive
                      ? Text(
                          "$step",
                          style: const TextStyle(color: Colors.white),
                        )
                      : Text(
                          '$step',
                          style: const TextStyle(
                            color: Color(0xFF868787),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted
                        ? const Color(0xFF11A0B3)
                        : const Color(0xFFE4F6FA),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isActive || isCompleted
                            ? const Color(0xFF20272A)
                            : const Color(0xFF868787),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (time.isNotEmpty)
                      Text(
                        time,
                        style: TextStyle(
                          color: isActive || isCompleted
                              ? AppTheme.gradientGreenStart
                              : const Color(0xFF868787),
                          fontSize: 12,
                          fontWeight: isActive || isCompleted
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                if (showDriver) ...[
                  const SizedBox(height: 12),
                  _buildDriverCard(),
                ],
                if (!isLast) const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F6FA),
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(
                      bookingDetails.driver?.profileImage ?? "",
                    ),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bookingDetails.driver?.firstName ?? ""} ${bookingDetails.driver?.lastName ?? ""}',
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    DriverRatingBadge(
                      rating: bookingDetails.driver?.rating,
                      fontSize: 11,
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFE4F6FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone,
                  color: Color(0xFF11A0B3),
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Divider(),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                'car_details'.tr(),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "${bookingDetails.vehicle?.make ?? ""} ${bookingDetails.vehicle?.model ?? ""}, ${'plate'.tr()} ${bookingDetails.vehicle?.plateNumber}",
                  style: const TextStyle(color: Colors.black54, fontSize: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
