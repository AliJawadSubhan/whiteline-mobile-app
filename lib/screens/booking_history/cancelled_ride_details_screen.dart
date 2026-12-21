import 'package:customerapp/screens/AppScaffold.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_button.dart';
import '../../utils/app_theme.dart';

class CancelledRideScreen extends StatelessWidget {
  final String bookingId;
  final String pickupLocation;
  final String dropoffLocation;
  final String vehicleType;
  final String vehicleImageUrl;
  final String scheduledDate;
  final String scheduledTime;
  final String cancellationDate;
  final String cancellationTime;

  /// Booking payment status from the API (e.g. `paid`, `refunded`,
  /// `refund_pending`, `pending`). Drives refund vs "no charges" messaging.
  final String paymentStatus;
  final String totalFare;

  const CancelledRideScreen({
    super.key,
    required this.bookingId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.vehicleType,
    this.vehicleImageUrl = '',
    required this.scheduledDate,
    required this.scheduledTime,
    required this.cancellationDate,
    required this.cancellationTime,
    this.paymentStatus = '',
    this.totalFare = '',
  });

  String get _status => paymentStatus.toLowerCase();

  /// Customer was charged for this booking, so a refund applies
  /// (cancellation is only allowed before the cutoff → full refund).
  bool get _wasCharged =>
      _status == 'paid' ||
      _status == 'captured' ||
      _status.startsWith('refund') ||
      _status == 'refunded';

  bool get _isRefunded => _status == 'refunded';

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('cancelled_ride_title'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildStatusRow(),
              const SizedBox(height: 20),
              _buildBookingCard(),
              const SizedBox(height: 20),
              _buildCancelledBanner(),
              const SizedBox(height: 24),
              _buildCancellationSummary(),
              const SizedBox(height: 24),
              _buildPolicyBanner(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECEC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeroIcon(HeroIcons.xCircle, color: AppTheme.red, size: 14),
              const SizedBox(width: 6),
              Text(
                'status_cancelled'.tr(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB85450),
                ),
              ),
            ],
          ),
        ),
        Text(
          tr('cancelled_on_with_date', namedArgs: {'date': cancellationDate}),
          style: TextStyle(fontSize: 12, color: AppTheme.greyStart),
        ),
      ],
    );
  }

  Widget _buildBookingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 100,
                  color: Colors.white,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.grey.shade400,
                      ),
                      const Icon(
                        Icons.location_on,
                        color: AppTheme.gradientGreenStart,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'pickup'.tr(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.greyStart,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              pickupLocation,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'drop_off'.tr(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.greyStart,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dropoffLocation,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(color: Colors.white),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                child: Image.network(
                  vehicleImageUrl,
                  width: 64,
                  height: 40,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    vehicleType,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'booking_id'.tr(),
                    style: TextStyle(fontSize: 10, color: AppTheme.greyStart),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bookingId,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC).withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 19, color: Color(0xFFB85450)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ride_cancelled'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _wasCharged
                      ? 'ride_cancelled_refund_n'.tr(args: [totalFare])
                      : 'ride_cancelled_no_charges'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancellationSummary() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.greyStart.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'cancellation_summary'.tr(),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
            ),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'scheduled_date_time'.tr(),
            '$scheduledDate, $scheduledTime',
          ),
          const SizedBox(height: 12),
          _buildSummaryRow('cancelled_on'.tr(), cancellationDate),
          const SizedBox(height: 12),
          _buildSummaryRow('cancelled_by'.tr(), 'you'.tr()),
          if (_wasCharged) ...[
            const SizedBox(height: 12),
            _buildSummaryRow('refund_amount'.tr(), '${'sar'.tr()} $totalFare'),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'refund_status'.tr(),
              _isRefunded
                  ? 'refund_status_refunded'.tr()
                  : 'refund_status_processing'.tr(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: AppTheme.greyStart)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCancellationPolicySheet(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE4F6FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.gradientGreenStart.withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info,
              size: 22,
              color: AppTheme.gradientGreenStart,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'cancel_charges_note'.tr(),
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppTheme.greyStart,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'view_cancellation_policy'.tr(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.gradientGreenStart,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: AppTheme.gradientGreenStart,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancellationPolicySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const CancellationPolicySheet(),
    );
  }
}

// ─── Cancellation Policy Bottom Sheet ───────────────────────────────────────────

class CancellationPolicySheet extends StatelessWidget {
  const CancellationPolicySheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.greyStart,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'cancellation_policy'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'cancel_policy_tiered_intro'.tr(),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppTheme.greyStart.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 24),
              _buildPolicyItem(
                icon: Icons.access_time,
                title: 'cancel_more_than_4h'.tr(),
                subtitle: 'cancel_refund_100'.tr(),
              ),
              const SizedBox(height: 16),
              _buildPolicyItem(
                icon: Icons.access_time,
                title: 'cancel_between_2_and_4h'.tr(),
                subtitle: 'cancel_refund_50'.tr(),
              ),
              const SizedBox(height: 16),
              _buildPolicyItem(
                icon: Icons.access_time,
                title: 'cancel_less_than_2h'.tr(),
                subtitle: 'cancel_non_refundable'.tr(),
              ),
              const SizedBox(height: 16),
              _buildPolicyItem(
                icon: Icons.access_time,
                title: 'cancel_no_show'.tr(),
                subtitle: 'cancel_full_fare_charged'.tr(),
              ),
              const SizedBox(height: 28),
              AppButton(
                text: 'got_it'.tr(),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFFE4F6FA),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: AppTheme.gradientGreenStart),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppTheme.greyStart.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
