import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/dio_exception_extensions.dart';
import 'package:dio/dio.dart';
import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/screens/trip/cancel_ride/cancel_success.dart';
import 'package:customerapp/screens/trip/cancel_ride/cancellation_policy_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_button.dart';
import '../../../utils/app_theme.dart';
import '../../../widgets/cancel_button.dart';

class ConfirmCancellationSheet extends StatefulWidget {
  final String bookingId;
  final VoidCallback? onCancelled;

  const ConfirmCancellationSheet({
    super.key,
    required this.bookingId,
    this.onCancelled,
  });

  @override
  State<ConfirmCancellationSheet> createState() =>
      _ConfirmCancellationSheetState();
}

class _ConfirmCancellationSheetState extends State<ConfirmCancellationSheet> {
  final BookingService _bookingService = BookingService();
  bool _isCancelling = false;
  String? _errorMessage;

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
                margin: const EdgeInsets.only(bottom: 24),
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF868787).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber,
                  color: AppTheme.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'confirm_cancellation'.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 12),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: AppTheme.red, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.red,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.greyStart,
                  ),
                  children: [
                    TextSpan(text: '${'cancel_confirm_question'.tr()}\n'),
                    TextSpan(text: '${'cancel_charges_according_to'.tr()} '),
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
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              AppButton(
                text: 'keep_ride'.tr(),
                onPressed: _isCancelling ? null : () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),

              CancelButton(
                title: _isCancelling ? 'cancelling'.tr() : 'yes_cancel'.tr(),
                onPressed: () {
                  _isCancelling ? null : _cancelRide();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelRide() async {
    setState(() {
      _errorMessage = null;
      _isCancelling = true;
    });

    try {
      await _bookingService.cancelBooking(bookingId: widget.bookingId);

      if (!mounted) return;

      Navigator.pop(context);
      _showRideCancelledSuccess(context);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      final errorMessage = _parseErrorMessage(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
      setState(() {
        _isCancelling = false;
        _errorMessage = errorMessage;
      });
    }
  }

  /// The backend decides whether a booking can be cancelled (cutoff,
  /// status, …). Show its message as-is instead of rewriting it locally.
  String _parseErrorMessage(dynamic error) {
    if (error is DioException) return error.getErrorMessage();
    if (error is ApiMessageException) return error.message;
    if (error is String) {
      final message = _parseJson(error)['message'];
      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }
    return 'error_unable_cancel_ride'.tr();
  }

  Map<String, dynamic> _parseJson(String jsonString) {
    try {
      final startIndex = jsonString.indexOf('{');
      final endIndex = jsonString.lastIndexOf('}') + 1;

      if (startIndex != -1 && endIndex != -1) {
        final jsonPart = jsonString.substring(startIndex, endIndex);
        final Map<String, dynamic> result = {};

        final messageMatch = RegExp(
          r'"message"\s*:\s*"([^"]*)"',
        ).firstMatch(jsonPart);
        if (messageMatch != null && messageMatch.groupCount >= 1) {
          result['message'] = messageMatch.group(1);
        }
        return result;
      }
    } catch (e) {
      // fall through
    }
    return {};
  }

  void _showRideCancelledSuccess(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => RideCancelledSuccessSheet(
        onGoBack: () {
          Navigator.pop(context);
          Navigator.pop(context);
          if (widget.onCancelled != null) {
            widget.onCancelled!();
          }
        },
      ),
    );
  }
}
