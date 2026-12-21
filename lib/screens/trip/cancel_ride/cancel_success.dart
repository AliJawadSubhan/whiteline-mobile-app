import 'package:customerapp/screens/trip/cancel_ride/cancellation_policy_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_theme.dart';

class RideCancelledSuccessSheet extends StatelessWidget {
  final VoidCallback onGoBack;

  const RideCancelledSuccessSheet({super.key, required this.onGoBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 30),
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF868787).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              SizedBox(
                width: 80,
                height: 80,
                child: Image.asset(
                  "assets/icons/success.png",
                  color: Colors.red.shade400,
                  width: 40,
                ),
              ),
              const SizedBox(height: 28),

              Text(
                'ride_cancelled_success'.tr(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppTheme.greyStart,
                    ),
                    children: [
                      TextSpan(text: '${'cancel_within_policy'.tr()} '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) =>
                                    const CancellationPolicyScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'refund_policy'.tr(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.gradientGreenStart,
                              decoration: TextDecoration.underline,
                              decorationColor: AppTheme.gradientGreenStart,
                            ),
                          ),
                        ),
                      ),
                      TextSpan(text: ' ${'cancel_review_24h'.tr()}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              AppButton(text: 'go_back'.tr(), onPressed: onGoBack),
            ],
          ),
        ),
      ),
    );
  }
}
