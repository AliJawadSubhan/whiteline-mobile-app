import 'package:customerapp/core/providers/app_config_provider.dart';
import 'package:customerapp/core/providers/fleet_provider.dart';
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/airport_transfer/airport_transfer_screen.dart';
import 'package:customerapp/screens/city_to_city/city_to_city_booking_screen.dart';
import 'package:customerapp/screens/city_trip_booking/city_trip_booking_screen.dart';
import 'package:customerapp/screens/day_service/day_service_screen.dart';
import 'package:customerapp/screens/home/app_drawer.dart';
import 'package:customerapp/screens/home/widgets/fleet_card.dart';
import 'package:customerapp/screens/home/widgets/hero_banner_carousel.dart';
import 'package:customerapp/screens/home/widgets/service_category_card.dart';
import 'package:customerapp/screens/hourly_chauffeur/hourly_booking_screen.dart';
import 'package:customerapp/screens/notification_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsProvider>().loadNotifications(refresh: true);
      context.read<AppConfigProvider>().load();
      // Opened by tapping a notification while the app was closed.
      BookingNavigation.openPending(Navigator.of(context));
    });
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if (!mounted) return;
      context.read<NotificationsProvider>().loadNotifications(refresh: true);
      context.read<AppConfigProvider>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      scaffoldKey: _scaffoldKey,
      drawer: AppDrawer(selectedLanguage: context.locale.languageCode),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildAppBar(context)),
            const SliverToBoxAdapter(child: HeroBannerCarousel()),
            SliverToBoxAdapter(
              child: _buildSectionTitle('where_would_you_like_to_go'.tr()),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: _buildServiceGrid(context)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 6)),
            // Fleet comes from the API (cached on device). Hidden only when
            // there is nothing to show yet and nothing is loading.
            if (_showFleetSection(context)) ...[
              SliverToBoxAdapter(
                child: _buildSectionTitle('our_premium_fleet'.tr()),
              ),
              SliverToBoxAdapter(child: _buildFleetCarousel()),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 6)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Container(
              width: 27,
              height: 27,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                "assets/icons/hamburger-menu.png",
                color: const Color(0xFF20272A),
              ),
            ),
          ),
          Consumer<NotificationsProvider>(
            builder: (context, provider, _) {
              final unread = provider.unread;
              return GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                  if (context.mounted) {
                    context.read<NotificationsProvider>().loadNotifications(
                      refresh: true,
                    );
                  }
                },
                child: Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F4F8),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: const HeroIcon(
                        HeroIcons.bell,
                        color: Color(0xFF20272A),
                        size: 20,
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        top: 3,
                        right: 3,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 12, bottom: 8, right: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF20272A),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildServiceGrid(BuildContext context) {
    final config = context.watch<AppConfigProvider>();
    return Column(
      children: [
        ServiceCard(
          image: 'assets/images/airport_transfer.jpeg',
          icon: Icons.airplanemode_active,
          title: 'service_airport_transfer_title'.tr(),
          subtitle: 'service_airport_arrivals_departures_short'.tr(),
          alignment: const Alignment(0, -0.24),
          unavailable: !config.isServiceAvailable(BookingType.airport),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (builder) => const AirportTransferScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ServiceCard(
                image: 'assets/images/one-way.jpg',
                icon: Icons.directions_car_filled,
                title: 'service_city_trip_title'.tr(),
                subtitle: 'service_city_trip_desc'.tr(),
                alignment: const Alignment(0, -0.2),
                unavailable: !config.isServiceAvailable(BookingType.cityTrip),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => const CityTripBookingScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ServiceCard(
                image: 'assets/images/day_service.jpeg',
                icon: Icons.person_outline,
                title: 'service_day_service_title'.tr(),
                subtitle: 'service_day_service_desc'.tr(),
                alignment: const Alignment(0, -0.4),
                unavailable: !config.isServiceAvailable(BookingType.dayService),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => const DayServiceBookingScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ServiceCard(
                image: 'assets/images/hourly_chauffeur.jpeg',
                icon: Icons.access_time_outlined,
                title: 'service_hourly_chauffeur_title'.tr(),
                subtitle: 'service_hourly_chauffeur_desc'.tr(),
                alignment: const Alignment(0, -0.1),
                unavailable: !config.isServiceAvailable(BookingType.hourly),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => const HourlyBookingScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ServiceCard(
                image: 'assets/images/city.jpg',
                icon: Icons.location_city_outlined,
                title: 'service_city_to_city_title'.tr(),
                subtitle: 'service_city_to_city_desc'.tr(),
                unavailable: !config.isServiceAvailable(BookingType.cityToCity),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => const CityToCityBookingScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool _showFleetSection(BuildContext context) {
    final fleet = context.watch<FleetProvider>();
    return fleet.vehicles.isNotEmpty || fleet.isLoading;
  }

  Widget _buildFleetCarousel() {
    final fleet = context.watch<FleetProvider>();
    final vehicles = fleet.vehicles;

    // First launch: nothing cached yet, list still loading.
    if (vehicles.isEmpty && fleet.isLoading) {
      return SizedBox(
        height: 138,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => const FleetCardSkeleton(),
        ),
      );
    }

    return SizedBox(
      height: 138,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        itemCount: vehicles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          return FleetCard(
            image: 'assets/images/sedan.png',
            imageUrl: vehicle.displayImage,
            title: vehicle.className,
            subtitle: vehicle.displayName,
          );
        },
      ),
    );
  }
}
