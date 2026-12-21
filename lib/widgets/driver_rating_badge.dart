import 'package:flutter/material.dart';

/// Star colour used everywhere a driver rating is shown.
const Color kRatingStarColor = Color(0xFFFFB800);

/// "⭐ 4.8" under the driver's name. Renders nothing when the driver has no
/// rating yet (null or 0), so new drivers don't show "0.0".
class DriverRatingBadge extends StatelessWidget {
  final double? rating;
  final double fontSize;

  const DriverRatingBadge({
    super.key,
    required this.rating,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final value = rating;
    if (value == null || value <= 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: kRatingStarColor, size: fontSize + 4),
          const SizedBox(width: 3),
          Text(
            value.toStringAsFixed(1),
            style: TextStyle(
              color: const Color(0xFF20272A),
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
