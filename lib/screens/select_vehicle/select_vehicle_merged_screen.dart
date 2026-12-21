import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/core/providers/app_config_provider.dart';
import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:customerapp/models/bookings/vehicle_model.dart';
import 'package:customerapp/screens/select_vehicle/widgets/skeleton_card.dart';
import 'package:customerapp/screens/select_vehicle/widgets/vehicle_skeleton_card.dart';
import 'package:customerapp/screens/summary_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SelectVehicleMergedScreen extends StatefulWidget {
  const SelectVehicleMergedScreen({super.key});

  @override
  State<SelectVehicleMergedScreen> createState() =>
      _SelectVehicleMergedScreenState();
}

class _SelectVehicleMergedScreenState extends State<SelectVehicleMergedScreen> {
  bool _isLoadingClasses = true;
  String? _errorMessage;
  List<VehicleClass> _vehicleClasses = [];
  final Map<String, List<Vehicle>> _vehiclesCache = {};
  final Map<String, bool> _loadingVehicles = {};
  final Map<String, String?> _vehicleErrors = {};
  String? bookingType;

  int? _expandedIndex;
  Vehicle? _selectedVehicle;
  VehicleClass? _selectedVehicleClass;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<BookingProvider>(context, listen: false);

    bookingType = provider.selectedBookingType == BookingType.dayService
        ? provider.dayServiceType?.apiValue
        : provider.selectedBookingType?.apiValue;
    _loadVehicleClasses();
    _vehiclesCache.clear();
  }

  Future<void> _loadVehicleClasses() async {
    setState(() {
      _isLoadingClasses = true;
      _errorMessage = null;
    });

    try {
      final classes = await _apiService.getVehicleClasses(bookingType ?? "");
      final activeClasses = classes.where((c) => c.isActive).toList();

      setState(() {
        _vehicleClasses = activeClasses;
        _isLoadingClasses = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingClasses = false;
        _errorMessage = _handleError(e);
      });
    }
  }

  Future<void> _loadVehiclesForClass(int index) async {
    final vehicleClass = _vehicleClasses[index];
    final classId = vehicleClass.id;

    if (_vehiclesCache.containsKey(classId)) return;

    setState(() => _loadingVehicles[classId] = true);

    try {
      // Send the trip so each vehicle's total_price is the full quote
      // (distance/duration + fees + VAT), matching the summary screen.
      final booking = Provider.of<BookingProvider>(context, listen: false);
      final pickup = booking.pickupLocation?.location;
      final dropoff = booking.destinationLocation?.location;
      final vehicles = await _apiService.getVehiclesByClassId(
        classId,
        bookingType ?? "",
        pickupLat: pickup?.latitude,
        pickupLng: pickup?.longitude,
        dropoffLat: dropoff?.latitude,
        dropoffLng: dropoff?.longitude,
        durationHours: booking.selectedBookingType == BookingType.hourly
            ? booking.durationHours
            : null,
        fullDayHours: booking.dayServiceType == DayServiceType.fullDay
            ? context.read<AppConfigProvider>().fullDayHours
            : null,
      );
      setState(() {
        _vehiclesCache[classId] = vehicles;
        _loadingVehicles[classId] = false;
      });
    } catch (e) {
      setState(() {
        _vehicleErrors[classId] = _handleError(e);
        _loadingVehicles[classId] = false;
      });
    }
  }

  void _onCategoryTap(int index) {
    if (_expandedIndex == index) {
      setState(() => _expandedIndex = null);
    } else {
      setState(() {
        _expandedIndex = index;
        _selectedVehicle = null;
        _selectedVehicleClass = null;
      });
      _loadVehiclesForClass(index);
    }
  }

  void _onVehicleSelected(VehicleClass vehicleClass, Vehicle vehicle) {
    setState(() {
      _selectedVehicle = vehicle;
      _selectedVehicleClass = vehicleClass;
    });
    final provider = Provider.of<BookingProvider>(context, listen: false);
    provider.setSelectedVehicle(vehicle, vehicleClass);
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response?.statusCode == 401) {
        return 'error_session_expired'.tr();
      } else if (error.response?.statusCode == 404) {
        return 'no_vehicles_found_category'.tr();
      } else if (error.response?.statusCode == 500) {
        return 'error_server'.tr();
      } else if (error.error?.toString().contains('timeout') ?? false) {
        return 'error_connection_timeout'.tr();
      }
      return error.message ?? 'error_failed_load_data'.tr();
    }
    return 'error_something_wrong'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('select_category_title'.tr()),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: _isLoadingClasses
            ? _buildSkeletonLoader()
            : _errorMessage != null
            ? _buildErrorWidget()
            : _vehicleClasses.isEmpty
            ? _buildEmptyWidget()
            : _buildContent(),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          ...List.generate(4, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SkeletonCard(isDark: index % 2 == 0),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadVehicleClasses,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF11A0B3),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
              ),
              child: Text(
                'retry'.tr(),
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.car_crash, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'no_vehicle_categories'.tr(),
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadVehicleClasses,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF11A0B3),
              ),
              child: Text(
                'refresh'.tr(),
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                ...List.generate(_vehicleClasses.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CategoryExpansionCard(
                      vehicleClass: _vehicleClasses[index],
                      isExpanded: _expandedIndex == index,
                      isDark: index % 2 == 0,
                      onTap: () => _onCategoryTap(index),
                      vehicles: _vehiclesCache[_vehicleClasses[index].id],
                      isLoadingVehicles:
                          _loadingVehicles[_vehicleClasses[index].id] ?? false,
                      vehicleError: _vehicleErrors[_vehicleClasses[index].id],
                      selectedVehicle: _selectedVehicle,
                      onVehicleSelected: _onVehicleSelected,
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        if (_expandedIndex != null && _selectedVehicle != null)
          _buildNextButton(),
      ],
    );
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: AppButton(
        text: 'next'.tr(),
        icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
        onPressed: () {
          if (_selectedVehicle != null && _selectedVehicleClass != null) {
            final provider = Provider.of<BookingProvider>(
              context,
              listen: false,
            );
            final bookingRequest = provider.buildBooking();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SummaryScreen(bookingRequest: bookingRequest!),
              ),
            );
          }
        },
      ),
    );
  }
}

class _CategoryExpansionCard extends StatelessWidget {
  final VehicleClass vehicleClass;
  final bool isExpanded;
  final bool isDark;
  final VoidCallback onTap;
  final List<Vehicle>? vehicles;
  final bool isLoadingVehicles;
  final String? vehicleError;
  final Vehicle? selectedVehicle;
  final Function(VehicleClass, Vehicle) onVehicleSelected;

  const _CategoryExpansionCard({
    required this.vehicleClass,
    required this.isExpanded,
    required this.isDark,
    required this.onTap,
    this.vehicles,
    required this.isLoadingVehicles,
    this.vehicleError,
    this.selectedVehicle,
    required this.onVehicleSelected,
  });

  Color get _bgColor =>
      isDark ? const Color(0xFFF1F4F8) : const Color(0xFFE4F6FA);

  Color get _circleColor =>
      isDark ? const Color(0xFFDFE3E9) : const Color(0xFFBEE0E8);

  Color get _selectedBorderColor =>
      isDark ? const Color(0xFF20272A) : const Color(0xFF11A0B3);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(color: _bgColor),
                child: Stack(
                  children: [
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isExpanded
                              ? _selectedBorderColor
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            vehicleClass.name,
                                            style: const TextStyle(
                                              color: Color(0xFF20272A),
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      vehicleClass.description ?? "",
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.fastOutSlowIn,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: _buildExpandedContent(context),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    if (isLoadingVehicles) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'select_vehicle_label'.tr(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: "InterNew",
                color: Color(0xFF212528),
              ),
            ),
          ),
          ...List.generate(2, (index) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: VehicleSkeletonCard(),
            );
          }),
        ],
      );
    }

    if (vehicleError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              vehicleError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onTap,
              child: Text(
                'retry'.tr(),
                style: const TextStyle(color: Color(0xFF11A0B3)),
              ),
            ),
          ],
        ),
      );
    }

    if (vehicles == null || vehicles!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'no_vehicles_in_category'.tr(),
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 8),
          child: Text(
            'select_vehicle_label'.tr(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontFamily: "InterNew",
              color: Color(0xFF212528),
            ),
          ),
        ),
        ...List.generate(vehicles!.length, (index) {
          final vehicle = vehicles![index];
          final isSelected = selectedVehicle?.id == vehicle.id;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (index * 80)),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: _VehicleCard(
                vehicleClass: vehicleClass,
                vehicle: vehicle,
                isSelected: isSelected,
                onTap: () => onVehicleSelected(vehicleClass, vehicle),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleClass vehicleClass;
  final Vehicle vehicle;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleCard({
    required this.vehicleClass,
    required this.vehicle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = vehicle.vehicleFrontPhotoUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xffF4F3F3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF20272A) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Image takes a share of the width instead of a fixed 165px so
            // the details column never gets pushed off narrow screens.
            Expanded(
              flex: 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 165 / 100,
                  child: imageUrl == null || imageUrl.isEmpty
                      ? Container(color: Colors.grey.shade300)
                      : Image.network(
                          imageUrl,
                          // contain, not cover: cover zooms in and cuts the
                          // car's front/back off on wide photos.
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade100,
                              period: const Duration(milliseconds: 1400),
                              child: Container(color: Colors.white),
                            );
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.displayName,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.person_outline,
                    text: tr(
                      'vehicle_up_to_passengers',
                      namedArgs: {
                        'count':
                            '${vehicle.passengerCapacity ?? vehicleClass.passengerCapacity}',
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    assetImage: "assets/icons/luggage.png",
                    text: tr(
                      'vehicle_luggage_pieces',
                      namedArgs: {
                        'count':
                            '${vehicle.luggageCapacity ?? vehicleClass.luggageCapacity}',
                      },
                    ),
                  ),
                  // Full trip price when the API could quote it; otherwise
                  // fall back to the starting fare (not shown for
                  // city-to-city, where the base fare is misleading).
                  if (vehicle.totalPrice != null ||
                      Provider.of<BookingProvider>(
                            context,
                            listen: false,
                          ).selectedBookingType !=
                          BookingType.cityToCity) ...[
                    const SizedBox(height: 6),
                    _InfoRow(
                      assetImage: "assets/icons/riyal.png",
                      text: tr(
                        'vehicle_fare_sar',
                        namedArgs: {
                          'amount': vehicle.totalPrice != null
                              ? vehicle.totalPrice!.toStringAsFixed(2)
                              : '${vehicle.baseFare}',
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData? icon;
  final String? assetImage;
  final String text;

  const _InfoRow({this.icon, this.assetImage, required this.text})
    : assert(
        icon != null || assetImage != null,
        'Either icon or assetImage must be provided',
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            color: Color(0xffDFE3E9),
            shape: BoxShape.circle,
          ),
          child: assetImage != null
              ? Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(assetImage!, width: 8),
                )
              : Icon(icon, size: 14, color: const Color(0xff3F3F3F)),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: _buildTextSpans(text),
              style: const TextStyle(color: Color(0xFF666666), fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  List<TextSpan> _buildTextSpans(String text) {
    final regex = RegExp(r'\d+');
    final matches = regex.allMatches(text);
    if (matches.isEmpty) return [TextSpan(text: text)];

    final spans = <TextSpan>[];
    int start = 0;
    for (final match in matches) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    return spans;
  }
}
