// payment_success_screen.dart
import 'package:customerapp/models/bookings/fare.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/trip/booking_received_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/fare_row_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String bookingId;
  final FareResponse fare;
  final String amount;

  const PaymentSuccessScreen({
    super.key,
    required this.bookingId,
    required this.fare,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: Text('payment'.tr()),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 23),
            child: Image.asset(
              'assets/icons/lock.png',
              width: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Image.asset(
                        'assets/icons/success.png',
                        color: const Color(0xFF2ECC71),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'payment_successful'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'thank_you_for_booking'.tr(),
                      style: TextStyle(
                        color: Colors.grey.shade800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'payment_success_note'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildFareCard(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                text: 'track_ride'.tr(),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RequestReceivedScreen(bookingId: bookingId),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFareCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
                  color: const Color(0xFFE4F6FA),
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
            value: '${'sar'.tr()} ${fare.baseFare.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 12),
          FareRow(
            label: 'vat'.tr(),
            value: '${'sar'.tr()} ${fare.vatAmount.toStringAsFixed(2)}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(thickness: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total_amount'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${'sar'.tr()} ${fare.totalFare.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppTheme.gradientGreenStart,
                  fontSize: 16,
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
