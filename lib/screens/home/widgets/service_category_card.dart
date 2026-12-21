import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ServiceCard extends StatelessWidget {
  final String image;
  final IconData icon;
  final String title;
  final String subtitle;
  final Alignment alignment;
  final VoidCallback onTap;
  final bool comingSoon;

  /// Service disabled by the backend (`/home/config`). Shows an
  /// "Unavailable" chip, dims the tile and blocks navigation.
  final bool unavailable;

  const ServiceCard({
    required this.image,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.alignment = const Alignment(0, 0),
    required this.onTap,
    this.comingSoon = false,
    this.unavailable = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: unavailable
          ? () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'service_unavailable_message'.tr(
                        namedArgs: {'service': title},
                      ),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            }
          : comingSoon
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title is coming soon!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          : onTap,
      child: Stack(
        children: [
          // ── Main card ────────────────────────────────────────────
          Container(
            height: 110,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: AssetImage(image),
                alignment: alignment,
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  stops: const [0.1, 1.0],
                ),
              ),
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.gradientGreenStart,
                      size: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!comingSoon && !unavailable)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.8),
                              size: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Dimming overlay ──────────────────────────────────────
          if (comingSoon)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(color: Colors.black.withOpacity(0.35)),
              ),
            ),

          // ── Unavailable: greyed out + chip ───────────────────────
          if (unavailable)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(color: Colors.black.withOpacity(0.45)),
              ),
            ),
          if (unavailable)
            PositionedDirectional(
              top: 8,
              end: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // const Icon(Icons.block, size: 12, color: Color(0xFFD32F2F)),
                    // const SizedBox(width: 4),
                    Text(
                      'unavailable'.tr(),
                      style: const TextStyle(
                        // color: Color(0xFFD32F2F),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── "Coming Soon" banner pinned to the top ───────────────
          if (comingSoon)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    // Primary gradient from AppTheme
                    gradient: AppTheme.primaryGradient,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'COMING SOON',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
