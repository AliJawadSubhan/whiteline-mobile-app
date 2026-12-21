import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class VehicleSkeletonCard extends StatelessWidget {
  const VehicleSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xffF4F3F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        period: const Duration(milliseconds: 1400),
        child: Row(
          children: [
            // Vehicle image skeleton
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(width: 165, height: 100, color: Colors.white),
            ),

            const SizedBox(width: 16),

            // Vehicle info skeleton
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Vehicle name
                  Container(
                    width: 120,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Passenger row
                  _buildInfoSkeleton(textWidth: 70),

                  const SizedBox(height: 6),

                  // Luggage row
                  _buildInfoSkeleton(textWidth: 65),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSkeleton({required double textWidth}) {
    return Row(
      children: [
        // Icon circle
        Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 8),

        // Text
        Container(
          width: textWidth,
          height: 13,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
