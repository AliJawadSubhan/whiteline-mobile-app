import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/contact_us_screen.dart';
import 'package:customerapp/screens/trip/rate_driver_sheet.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/fare_row_widget.dart';
import 'package:customerapp/widgets/help_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:customerapp/widgets/driver_rating_badge.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TripCompletedScreen extends StatefulWidget {
  final String bookingId;

  /// True when opened right after the trip ends: asks for a rating once.
  /// False when opened from Booking History.
  final bool showRatingPrompt;

  const TripCompletedScreen({
    super.key,
    required this.bookingId,
    this.showRatingPrompt = false,
  });

  @override
  State<TripCompletedScreen> createState() => _TripCompletedScreenState();
}

class _TripCompletedScreenState extends State<TripCompletedScreen> {
  final BookingService _bookingService = BookingService();

  BookingData? _booking;
  bool _isLoading = true;
  String? _errorMessage;
  bool _ratingPromptShown = false;

  @override
  void initState() {
    super.initState();
    _fetchBookingDetails();
  }

  Future<void> _fetchBookingDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _bookingService.getBookingDetails(
        bookingId: widget.bookingId,
      );
      if (!mounted) return;
      setState(() {
        _booking = response.data;
        _isLoading = false;
      });
      _maybePromptRating();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '${'error_failed_load_booking_details'.tr()}$e';
        _isLoading = false;
      });
    }
  }

  bool _canRate(BookingData booking) =>
      booking.driver != null &&
      booking.customerRating == null &&
      booking.status.toLowerCase() == 'completed';

  void _maybePromptRating() {
    final booking = _booking;
    if (!widget.showRatingPrompt || _ratingPromptShown || booking == null) {
      return;
    }
    if (!_canRate(booking)) return;
    _ratingPromptShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openRatingSheet();
    });
  }

  Future<void> _openRatingSheet({int initialRating = 0}) async {
    final booking = _booking;
    final driver = booking?.driver;
    if (booking == null || driver == null) return;
    final saved = await showRateDriverSheet(
      context,
      bookingId: booking.id,
      driverName: '${driver.firstName} ${driver.lastName}'.trim(),
      driverPhotoUrl: driver.profileImage,
      initialRating: initialRating,
    );
    if (saved && mounted) _fetchBookingDetails();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: Text('trip_completed'.tr()),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) => const ContactUsScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 23),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "assets/icons/support.png",
                    width: 16,
                    color: AppTheme.gradientGreenStart,
                  ),
                  Text(
                    'support'.tr(),
                    style: const TextStyle(
                      color: AppTheme.gradientGreenStart,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? _buildErrorWidget()
            : _buildContent(),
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
            ElevatedButton(
              onPressed: _fetchBookingDetails,
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final booking = _booking!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _buildSuccessBanner(),
                const SizedBox(height: 12),
                _buildTripSummary(booking),
                const SizedBox(height: 12),
                if (booking.driver != null) _buildDriverCard(booking.driver!),
                const SizedBox(height: 12),
                if (booking.driver != null &&
                    booking.status.toLowerCase() == 'completed') ...[
                  _buildRatingCard(booking),
                  const SizedBox(height: 12),
                ],
                _buildFareSummary(booking),
                const SizedBox(height: 12),
                HelpCard(onPressed: () {}, booking: booking),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFF2ECC71),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'thank_you_for_riding'.tr(),
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'comfortable_journey_wish'.tr(),
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripSummary(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF11A0B3).withOpacity(0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.gradientGreenStart,
                        width: 3,
                      ),
                    ),
                  ),
                  Container(width: 1, height: 30, color: Colors.grey.shade400),
                  const Icon(
                    Icons.location_on,
                    color: AppTheme.gradientGreenStart,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'pickup'.tr(),
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          booking.pickupAddress,
                          style: const TextStyle(
                            color: Color(0xFF20272A),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'drop_off'.tr(),
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          booking.dropoffAddress,
                          style: const TextStyle(
                            color: Color(0xFF20272A),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (booking.vehicle?.vehicleFrontPhotoUrl != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      booking.vehicleClass.name ?? '',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 10,
                      ),
                    ),
                    Image.network(
                      booking.vehicle?.vehicleFrontPhotoUrl ?? "",
                      width: 80,
                      height: 50,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE4F6FA), thickness: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.route, color: Color(0xFF868787), size: 16),
              const SizedBox(width: 6),
              Text(
                '${'trip_distance'.tr()} ${booking.distanceKm}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
              const Spacer(),
              const Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF868787),
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                DateTimeFormatter.formatDate(booking.scheduledDatetime),
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.access_time, color: Color(0xFF868787), size: 14),
              const SizedBox(width: 4),
              Text(
                DateTimeFormatter.formatTime(booking.scheduledDatetime),
                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard(Driver driver) {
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE4F6FA),
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(driver.profileImage ?? ""),
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.4),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${driver.firstName} ${driver.lastName}',
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                DriverRatingBadge(rating: driver.rating),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _callDriver(driver.phoneNumber ?? ''),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFE4F6FA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone,
                color: AppTheme.gradientGreenStart,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingCard(BookingData booking) {
    final rated = booking.customerRating != null;
    final rating = booking.customerRating?.round() ?? 0;
    final feedback = booking.customerFeedback?.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                rated ? 'your_rating'.tr() : 'rate_your_driver'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (rated)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD3F1F1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'rated'.tr(),
                    style: const TextStyle(
                      color: AppTheme.gradientGreenStart,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rated ? 'rating_thanks_note'.tr() : 'rate_driver_card_note'.tr(),
            style: const TextStyle(color: Color(0xFF868787), fontSize: 12),
          ),
          const SizedBox(height: 12),
          // Tapping a star opens the sheet with that star pre-selected.
          Center(
            child: RatingStars(
              rating: rating,
              size: 32,
              onChanged: rated
                  ? null
                  : (value) => _openRatingSheet(initialRating: value),
            ),
          ),
          if (rated && feedback != null && feedback.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '"$feedback"',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _callDriver(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error_open_phone_dialer'.tr())));
    }
  }

  Widget _buildFareSummary(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'fare_summary'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD3F1F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'paid'.tr(),
                  style: const TextStyle(
                    color: AppTheme.gradientGreenStart,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FareRow(
            label: 'base_fare'.tr(),
            value: '${'sar'.tr()} ${booking.baseFare}',
          ),
          const SizedBox(height: 12),
          FareRow(
            label: 'vat'.tr(),
            value: '${'sar'.tr()} ${booking.vatAmount}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Color(0xFFE4F6FA), thickness: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total_amount'.tr(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${'sar'.tr()} ${booking.totalFare}',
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
}
