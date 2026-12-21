import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/tickets/need_help_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class HelpCard extends StatelessWidget {
  final BookingData booking;
  final String? title;
  final String? subtitle;
  final String? buttonText;
  final VoidCallback onPressed;

  const HelpCard({
    super.key,
    this.title,
    this.subtitle,
    this.buttonText,
    required this.onPressed,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedTitle = title ?? 'need_help'.tr();
    final resolvedSubtitle = subtitle ?? 'help_with_trip_question'.tr();
    final resolvedButtonText = buttonText ?? 'get_help'.tr();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F6FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(9),
            decoration: const BoxDecoration(
              color: Color(0xFFBFE0E6),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              "assets/icons/help.png",
              color: AppTheme.gradientGreenStart,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resolvedTitle,
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  resolvedSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NeedHelpScreen(booking: booking),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    resolvedButtonText,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    color: Color(0xFF20272A),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
