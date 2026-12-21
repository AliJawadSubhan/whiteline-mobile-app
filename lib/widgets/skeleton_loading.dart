import 'package:flutter/material.dart';

class SkeletonLoading extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? baseColor;
  final Color? highlightColor;
  final Animation<double>? animation;

  const SkeletonLoading({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.baseColor,
    this.highlightColor,
    this.animation,
  });

  factory SkeletonLoading.circular({
    double? size,
    Color? baseColor,
    Color? highlightColor,
    Animation<double>? animation,
  }) {
    return SkeletonLoading(
      width: size ?? 40,
      height: size ?? 40,
      borderRadius: BorderRadius.circular((size ?? 40) / 2),
      baseColor: baseColor,
      highlightColor: highlightColor,
      animation: animation,
    );
  }

  factory SkeletonLoading.rectangular({
    double? width,
    double? height,
    double? radius,
    Color? baseColor,
    Color? highlightColor,
    Animation<double>? animation,
  }) {
    return SkeletonLoading(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(radius ?? 8),
      baseColor: baseColor,
      highlightColor: highlightColor,
      animation: animation,
    );
  }

  factory SkeletonLoading.text({
    double? width,
    double? height = 16,
    Color? baseColor,
    Color? highlightColor,
    Animation<double>? animation,
  }) {
    return SkeletonLoading(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(4),
      baseColor: baseColor,
      highlightColor: highlightColor,
      animation: animation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = this.baseColor ?? Colors.grey.shade300;
    final highlightColor = this.highlightColor ?? Colors.grey.shade100;
    final animation = this.animation ?? const AlwaysStoppedAnimation(0.0);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(animation.value * 2 * 3.14159),
            ),
          ),
        );
      },
    );
  }
}

// Skeleton Booking Card
class SkeletonBookingCard extends StatelessWidget {
  final Animation<double>? animation;

  const SkeletonBookingCard({super.key, this.animation});

  @override
  Widget build(BuildContext context) {
    final anim = animation ?? const AlwaysStoppedAnimation(0.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top row: Status + Date/Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonLoading.text(width: 80, height: 24, animation: anim),
              SkeletonLoading.text(width: 120, height: 16, animation: anim),
            ],
          ),
          const SizedBox(height: 12),

          // Middle row: Locations + Vehicle
          Row(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location dots and addresses
              Expanded(
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Location indicator
                        Column(
                          children: [
                            SkeletonLoading.circular(size: 10, animation: anim),
                            const SizedBox(height: 4),
                            SkeletonLoading(
                              width: 2,
                              height: 30,
                              animation: anim,
                            ),
                            SkeletonLoading.circular(size: 20, animation: anim),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Addresses
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonLoading.text(
                                width: 40,
                                height: 12,
                                animation: anim,
                              ),
                              const SizedBox(height: 2),
                              SkeletonLoading.text(
                                width: double.infinity,
                                height: 16,
                                animation: anim,
                              ),
                              const SizedBox(height: 8),
                              SkeletonLoading.text(
                                width: 40,
                                height: 12,
                                animation: anim,
                              ),
                              const SizedBox(height: 2),
                              SkeletonLoading.text(
                                width: double.infinity,
                                height: 16,
                                animation: anim,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Vehicle image placeholder
              Column(
                children: [
                  SkeletonLoading.rectangular(
                    width: 74,
                    height: 60,
                    animation: anim,
                  ),
                  const SizedBox(height: 2),
                  SkeletonLoading.text(width: 60, height: 28, animation: anim),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
// ─── Skeleton Ticket Card ──────────────────────────────────────────────────

class SkeletonTicketCard extends StatelessWidget {
  final Animation<double>? animation;

  const SkeletonTicketCard({super.key, this.animation});

  @override
  Widget build(BuildContext context) {
    final anim = animation ?? const AlwaysStoppedAnimation(0.0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Icon + Ticket ID + Status
              Row(
                children: [
                  SkeletonLoading.circular(size: 36, animation: anim),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SkeletonLoading.text(
                      width: double.infinity,
                      height: 16,
                      animation: anim,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SkeletonLoading.text(width: 80, height: 24, animation: anim),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              SkeletonLoading.text(
                width: double.infinity,
                height: 14,
                animation: anim,
              ),
              const SizedBox(height: 4),
              SkeletonLoading.text(
                width: double.infinity,
                height: 14,
                animation: anim,
              ),
              const SizedBox(height: 12),

              // Divider
              Container(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 10),

              // Date & Time row
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        SkeletonLoading.circular(size: 18, animation: anim),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLoading.text(
                              width: 80,
                              height: 14,
                              animation: anim,
                            ),
                            const SizedBox(height: 2),
                            SkeletonLoading.text(
                              width: 60,
                              height: 12,
                              animation: anim,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        SkeletonLoading.circular(size: 18, animation: anim),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLoading.text(
                              width: 60,
                              height: 14,
                              animation: anim,
                            ),
                            const SizedBox(height: 2),
                            SkeletonLoading.text(
                              width: 50,
                              height: 12,
                              animation: anim,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
