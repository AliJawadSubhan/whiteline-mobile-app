import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// Fleet Card
class FleetCard extends StatelessWidget {
  /// Local asset; also the fallback when [imageUrl] can't be loaded.
  final String image;

  /// Vehicle photo from the API (`display_image`). Takes priority over [image].
  final String? imageUrl;
  final String title;
  final String subtitle;

  const FleetCard({
    super.key,
    required this.image,
    this.imageUrl,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Card
          Container(
            width: double.maxFinite,
            margin: const EdgeInsets.only(top: 40, bottom: 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              // Image ends at 81px (top 6 + 75); text starts at 90px.
              padding: const EdgeInsets.only(top: 50),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF868787),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating car image
          Positioned(top: 6, left: 0, right: 0, child: _buildImage()),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return Image.asset(image, height: 75, fit: BoxFit.contain);
    }
    return Image.network(
      url,
      height: 75,
      fit: BoxFit.contain,
      // Shimmer in the car's spot while the photo downloads.
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _ImageShimmer(),
      errorBuilder: (_, __, ___) =>
          Image.asset(image, height: 75, fit: BoxFit.contain),
    );
  }
}

Widget _shimmer({required Widget child}) => Shimmer.fromColors(
  baseColor: Colors.grey.shade300,
  highlightColor: Colors.grey.shade100,
  period: const Duration(milliseconds: 1400),
  child: child,
);

Widget _bar({required double width, required double height}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(6),
  ),
);

/// Shimmer block shown in the car's spot while its photo is downloading.
class _ImageShimmer extends StatelessWidget {
  const _ImageShimmer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 75,
      child: Center(child: _shimmer(child: _bar(width: 100, height: 55))),
    );
  }
}

/// Placeholder with the same shape as [FleetCard], shown while the fleet
/// list loads for the first time (nothing cached yet).
class FleetCardSkeleton extends StatelessWidget {
  const FleetCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.maxFinite,
            margin: const EdgeInsets.only(top: 40, bottom: 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 50, 12, 0),
              child: _shimmer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(width: 90, height: 13),
                    const SizedBox(height: 6),
                    _bar(width: 70, height: 11),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(top: 6, left: 0, right: 0, child: _ImageShimmer()),
        ],
      ),
    );
  }
}
