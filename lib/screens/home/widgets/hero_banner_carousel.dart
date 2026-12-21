import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({super.key});

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  /// Static data — translation keys only. Actual strings resolved in build.
  final List<Map<String, String>> _banners = const [
    {
      'index': '0',
      'image': 'assets/images/hourly_chauffeur.jpeg',
      'titleKey': 'banner_premium_chauffeur_title',
      'subtitleKey': 'banner_premium_chauffeur_subtitle',
    },
    {
      'index': '1',
      'image': 'assets/images/service_1_banner.jpeg',
      'titleKey': 'banner_luxury_travel_title',
      'subtitleKey': 'banner_luxury_travel_subtitle',
    },
    {
      'index': '2',
      'image': 'assets/images/banner.png',
      'titleKey': 'banner_fleet_title',
      'subtitleKey': 'banner_fleet_subtitle',
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      final nextPage = (_currentPage + 1) % _banners.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 150,
        child: PageView.builder(
          controller: _pageController,
          itemCount: _banners.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            final banner = _banners[index];
            return _buildBannerItem(
              index: int.parse(banner['index']!),
              image: banner['image']!,
              title: banner['titleKey']!.tr(),
              subtitle: banner['subtitleKey']!.tr(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBannerItem({
    required int index,
    required String image,
    required String title,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: AssetImage(image),
          fit: BoxFit.cover,
          alignment: index == 1
              ? const Alignment(0, 0)
              : index == 2
              ? const Alignment(0, -0.75)
              : const Alignment(0, -0.25),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.black.withOpacity(0.7),
              Colors.black.withOpacity(0.3),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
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
    );
  }
}
