import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonCard extends StatelessWidget {
  final bool isDark;

  const SkeletonCard({super.key, required this.isDark});

  Color get _bgColor => const Color(0xFFF1F4F8);

  Color get _circleColor => const Color(0xFFDFE3E9);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 85,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            // Decorative circle - EXACTLY like actual card
            Positioned(
              right: -70,
              top: 10,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _circleColor,
                ),
              ),
            ),

            // Shimmer only over the skeleton content
            Positioned.fill(
              child: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                period: const Duration(milliseconds: 1400),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text area
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title
                                Container(
                                  width: 120,
                                  height: 21,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Description line 1
                                Container(
                                  width: double.infinity,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                // Description line 2
                                Container(
                                  width: 100,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          // Car image skeleton
                          // Container(
                          //   width: 145,
                          //   height: 90,
                          //   decoration: BoxDecoration(
                          //     color: Colors.white.withOpacity(0.8),
                          //     borderRadius: BorderRadius.circular(8),
                          //   ),
                          // ),
                        ],
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
