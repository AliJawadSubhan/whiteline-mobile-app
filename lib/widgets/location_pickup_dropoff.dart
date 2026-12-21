import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LocationPickupDropoff extends StatelessWidget {
  final String pickupAddress;
  final String dropoffAddress;
  final String? pickupLabel;
  final String? dropoffLabel;
  final double? pickupIconSize;
  final double? dropoffIconSize;
  final Color? lineColor;
  final double? lineWidth;
  final double? spacing;

  const LocationPickupDropoff({
    super.key,
    required this.pickupAddress,
    required this.dropoffAddress,
    this.pickupLabel,
    this.dropoffLabel,
    this.pickupIconSize,
    this.dropoffIconSize,
    this.lineColor,
    this.lineWidth = 1,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedPickupLabel = pickupLabel ?? 'pickup'.tr();
    final resolvedDropoffLabel = dropoffLabel ?? 'drop_off'.tr();

    final color = lineColor ?? Colors.grey.shade500;
    final pickupSize = pickupIconSize ?? 10.0;
    final dropoffSize = dropoffIconSize ?? 20.0;
    final itemSpacing = spacing ?? 12.0;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: dropoffSize,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: pickupSize,
                  height: pickupSize,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11A0B3).withOpacity(0.3),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.gradientGreenStart,
                      width: 3,
                    ),
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    painter: DottedLinePainter(
                      color: color,
                      width: lineWidth ?? 1,
                      dotHeight: 4,
                      dotSpacing: 2,
                    ),
                  ),
                ),
                const Icon(
                  Icons.location_on,
                  color: AppTheme.gradientGreenStart,
                  size: 20,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SizedBox(width: itemSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLocationItem(
                  label: resolvedPickupLabel,
                  location: pickupAddress,
                ),
                SizedBox(height: itemSpacing),
                _buildLocationItem(
                  label: resolvedDropoffLabel,
                  location: dropoffAddress,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationItem({required String label, required String location}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          location,
          style: const TextStyle(
            color: Color(0xFF20272A),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class DottedLinePainter extends CustomPainter {
  final Color color;
  final double width;
  final double dotHeight;
  final double dotSpacing;

  DottedLinePainter({
    required this.color,
    required this.width,
    this.dotHeight = 3,
    this.dotSpacing = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    double y = 0;
    while (y < size.height) {
      final endY = (y + dotHeight).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, endY), paint);
      y += dotHeight + dotSpacing;
    }
  }

  @override
  bool shouldRepaint(covariant DottedLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.width != width ||
        oldDelegate.dotHeight != dotHeight ||
        oldDelegate.dotSpacing != dotSpacing;
  }
}
