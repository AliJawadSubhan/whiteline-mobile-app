import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:customerapp/widgets/driver_rating_badge.dart';
import 'package:flutter/material.dart';

/// Opens the rate-driver sheet. Resolves to `true` when the rating was saved
/// (or the booking turned out to be rated already), so callers can refresh.
Future<bool> showRateDriverSheet(
  BuildContext context, {
  required String bookingId,
  required String driverName,
  String? driverPhotoUrl,
  int initialRating = 0,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => RateDriverSheet(
      bookingId: bookingId,
      driverName: driverName,
      driverPhotoUrl: driverPhotoUrl,
      initialRating: initialRating,
    ),
  );
  return saved ?? false;
}

class RateDriverSheet extends StatefulWidget {
  final String bookingId;
  final String driverName;
  final String? driverPhotoUrl;
  final int initialRating;

  const RateDriverSheet({
    super.key,
    required this.bookingId,
    required this.driverName,
    this.driverPhotoUrl,
    this.initialRating = 0,
  });

  @override
  State<RateDriverSheet> createState() => _RateDriverSheetState();
}

class _RateDriverSheetState extends State<RateDriverSheet> {
  static const int _maxFeedbackChars = 1000;

  final BookingService _bookingService = BookingService();
  final TextEditingController _feedbackController = TextEditingController();

  late int _rating = widget.initialRating.clamp(0, 5);
  bool _isSubmitting = false;
  String? _errorMessage;

  static const _ratingLabels = [
    'rating_label_1',
    'rating_label_2',
    'rating_label_3',
    'rating_label_4',
    'rating_label_5',
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0 || _isSubmitting) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _bookingService.rateBooking(
        bookingId: widget.bookingId,
        rating: _rating,
        feedback: _feedbackController.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('rating_submitted_thanks'.tr())));
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      // 409: rated earlier (e.g. from another device) – nothing left to do.
      if (message.toLowerCase().contains('already been rated')) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('rating_already_submitted'.tr())),
        );
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = message.isNotEmpty
            ? message
            : 'error_rating_failed'.tr();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keep the sheet above the keyboard while typing feedback.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.greyStart.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _buildDriverAvatar(),
                const SizedBox(height: 16),
                Text(
                  'rate_your_driver'.tr(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'rate_driver_question'.tr(
                    namedArgs: {'name': widget.driverName},
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.greyStart,
                  ),
                ),
                const SizedBox(height: 20),
                RatingStars(
                  rating: _rating,
                  size: 40,
                  onChanged: _isSubmitting
                      ? null
                      : (value) => setState(() {
                          _rating = value;
                          _errorMessage = null;
                        }),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 20,
                  child: Text(
                    _rating == 0 ? '' : _ratingLabels[_rating - 1].tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.gradientGreenStart,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _feedbackController,
                  enabled: !_isSubmitting,
                  maxLines: 4,
                  maxLength: _maxFeedbackChars,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    hintText: 'rating_feedback_hint'.tr(),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.black,
                    height: 1.5,
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  _buildError(_errorMessage!),
                ],
                const SizedBox(height: 20),
                AppButton(
                  text: 'submit_rating'.tr(),
                  isLoading: _isSubmitting,
                  onPressed: _rating == 0 ? null : _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.pop(context, false),
                  child: Text(
                    'not_now'.tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.greyStart,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDriverAvatar() {
    final url = widget.driverPhotoUrl;
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        color: AppTheme.lightCyan,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null || url.isEmpty
          ? const Icon(
              Icons.person_outline,
              color: AppTheme.gradientGreenStart,
              size: 32,
            )
          : Image.network(
              url,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.4),
              errorBuilder: (_, __, ___) => const Icon(
                Icons.person_outline,
                color: AppTheme.gradientGreenStart,
                size: 32,
              ),
            ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.red, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.red,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of 5 stars. Interactive when [onChanged] is set, read-only otherwise.
class RatingStars extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 24,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating;
        final star = Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled
              ? kRatingStarColor
              : AppTheme.greyStart.withOpacity(0.4),
        );
        if (onChanged == null) return star;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged!(i + 1),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.08),
            child: star,
          ),
        );
      }),
    );
  }
}
