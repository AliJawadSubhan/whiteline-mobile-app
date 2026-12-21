import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/book_for_guest_screen.dart';
import 'package:customerapp/screens/location_selector/pickup_location_selector_screen.dart';
import 'package:customerapp/screens/select_vehicle/select_vehicle_merged_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/widgets/booking_for_widget.dart';
import 'package:customerapp/widgets/pickup_datetime_widget.dart';
import 'package:customerapp/widgets/vertical_dotted_line.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class CityTripBookingScreen extends StatefulWidget {
  const CityTripBookingScreen({super.key});

  @override
  State<CityTripBookingScreen> createState() => _CityTripBookingScreenState();
}

class _CityTripBookingScreenState extends State<CityTripBookingScreen> {
  LocationResult? pickupLocation;
  LocationResult? dropOffLocation;
  String _bookingFor = 'myself';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 30);
  static const Duration _minAdvance = Duration(hours: 2);

  DateTime get _selectedDateTime => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BookingProvider>(context, listen: false);
      provider.setBookingType(BookingType.cityTrip);
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _updateBookingData();
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      initialEntryMode: TimePickerEntryMode.dialOnly,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 0.9),
          child: Center(child: SizedBox(width: 360, child: child!)),
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
      _updateBookingData();
    }
  }

  void _updateBookingData() {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    if (pickupLocation != null) provider.setPickupLocation(pickupLocation!);
    if (dropOffLocation != null) {
      provider.setDestinationLocation(dropOffLocation);
    }
    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    provider.setPickupDateTime(dateTime);
  }

  bool _isAtLeastTwoHoursInAdvance() =>
      _selectedDateTime.isAfter(DateTime.now().add(_minAdvance));

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AppScaffold(
        backgroundImage: "assets/images/bookings-bg.png",
        appBar: AppBar(title: Text('service_city_trip'.tr())),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationCard(),
                      const SizedBox(height: 16),
                      _buildDateTime(),
                      const SizedBox(height: 16),
                      _buildBookingFor(),
                      const SizedBox(height: 16),
                      _buildMeetGreetBanner(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 6,
                ),
                child: AppButton(
                  text: 'continue_btn'.tr(),
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    _updateBookingData();

                    if (pickupLocation == null) {
                      _showSnackBar('error_select_pickup'.tr());
                      return;
                    }
                    if (dropOffLocation == null) {
                      _showSnackBar('error_select_destination'.tr());
                      return;
                    }
                    if (pickupLocation?.address == dropOffLocation?.address) {
                      _showSnackBar('error_pickup_destination_same'.tr());
                      return;
                    }
                    if (!_isAtLeastTwoHoursInAdvance()) {
                      _showSnackBar('error_booking_min_2h_advance'.tr());
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (builder) => _bookingFor == "guest"
                            ? const BookForGuestScreen()
                            : const SelectVehicleMergedScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Pickup
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final result = await Navigator.push<LocationResult?>(
                context,
                MaterialPageRoute(
                  builder: (builder) =>
                      PickupDropoffLocationScreen(isCityTrip: true),
                ),
              );
              if (result != null) {
                setState(() => pickupLocation = result);
                _updateBookingData();
              }
            },
            child: SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const HeroIcon(
                      HeroIcons.mapPin,
                      color: AppTheme.gradientGreenStart,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'pickup_location'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF868787),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pickupLocation != null
                              ? pickupLocation?.address ?? ""
                              : 'current_location'.tr(),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.my_location,
                      color: AppTheme.gradientGreenStart,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                const VerticalDottedLineWithCenterDot(),
                const SizedBox(width: 20),
                Expanded(
                  child: Divider(
                    color: const Color(0xFFE4F6FA),
                    thickness: 1,
                    endIndent: 40,
                  ),
                ),
              ],
            ),
          ),

          // Destination
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final result = await Navigator.push<LocationResult?>(
                context,
                MaterialPageRoute(
                  builder: (builder) => PickupDropoffLocationScreen(
                    isDropoff: true,
                    isCityTrip: true,
                  ),
                ),
              );
              if (result != null) {
                setState(() => dropOffLocation = result);
                _updateBookingData();
              }
            },
            child: SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.flag_outlined,
                      color: AppTheme.gradientGreenStart,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'destination'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF868787),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dropOffLocation != null
                              ? dropOffLocation?.address ?? ""
                              : 'enter_destination'.tr(),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF868787),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTime() {
    return PickupDateTime(
      selectedDate: _selectedDate,
      selectedTime: _selectedTime,
      onPickDate: () => _pickDate(context),
      onPickTime: () => _pickTime(context),
    );
  }

  Widget _buildBookingFor() {
    return BookingFor(
      selected: _bookingFor,
      onChanged: (val) => setState(() => _bookingFor = val),
    );
  }

  Widget _buildMeetGreetBanner() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage('assets/images/one-way-banner.jpg'),
          fit: BoxFit.cover,
          alignment: AlignmentGeometry.xy(0, -0.04),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF20272A).withOpacity(0.9),
              const Color(0xFF20272A).withOpacity(0.6),
              Colors.transparent,
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.gradientGreenStart,
                        const Color(0xFF01626D),
                      ],
                      stops: const [0.0, 1],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(11.0),
                    child: Image.asset(
                      "assets/icons/crown.png",
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'executive_one_way_service'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'one_way_enjoy_newline'.tr(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Divider(color: Color(0xFF699297)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFeatureChip(
                  Icons.directions_car_filled,
                  'feature_luxury_vehicle'.tr(),
                ),
                _buildFeatureChip(
                  Icons.access_time,
                  'feature_scheduled_pickup_short'.tr(),
                ),
                _buildFeatureChip(
                  Icons.person_2_outlined,
                  'feature_executive_chauffeur'.tr(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.7), size: 17),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
        ),
      ],
    );
  }
}
