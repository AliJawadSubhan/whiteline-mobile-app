import 'package:customerapp/utils/app_theme.dart';
import 'package:flutter/material.dart';

class VerticalDottedLineWithCenterDot extends StatelessWidget {
  final double height;
  final Color color;

  const VerticalDottedLineWithCenterDot({
    super.key,
    this.height = 30,
    this.color = const Color(0xFFE4F6FA),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: 20,
      child: CustomPaint(painter: _VerticalDottedPainter(color)),
    );
  }
}

class _VerticalDottedPainter extends CustomPainter {
  final Color color;

  _VerticalDottedPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashHeight = 3.0;
    const dashSpace = 3.0;

    final centerY = size.height / 2;
    final centerX = size.width / 2;

    double startY = 0;

    // Draw vertical dotted line
    while (startY < size.height) {
      canvas.drawLine(
        Offset(centerX, startY),
        Offset(centerX, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }

    // Center circle
    canvas.drawCircle(
      Offset(centerX, centerY),
      3.5,
      Paint()..color = AppTheme.gradientGreenStart,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
