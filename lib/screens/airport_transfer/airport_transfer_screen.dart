import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/airport_transfer/airport_selection_screen.dart';
import 'package:customerapp/screens/airport_transfer/flight_number_bottomsheet.dart';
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

enum TripType { arrival, departure }

class AirportTransferScreen extends StatefulWidget {
  const AirportTransferScreen({super.key});

  @override
  State<AirportTransferScreen> createState() => _AirportTransferScreenState();
}

class _AirportTransferScreenState extends State<AirportTransferScreen> {
  LocationResult? pickupLocation;
  LocationResult? dropOffLocation;
  String _bookingFor = 'myself';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 30);
  final TextEditingController _flightController = TextEditingController();
  final TextEditingController _terminalController = TextEditingController();

  TripType _tripType = TripType.arrival;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BookingProvider>(context, listen: false);
      provider.setBookingType(BookingType.airport);
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(firstDate)
          ? firstDate
          : _selectedDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _updateBookingData();
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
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
    provider.setAirportArrival(_tripType == TripType.arrival);

    if (pickupLocation != null) {
      provider.setPickupLocation(pickupLocation!);
    }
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

    if (_flightController.text.isNotEmpty) {
      provider.setFlightNumber(_flightController.text.trim());
    }
    if (_terminalController.text.isNotEmpty) {
      provider.setTerminal(_terminalController.text.trim());
    }
  }

  @override
  void dispose() {
    _flightController.dispose();
    _terminalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: AppScaffold(
        backgroundImage: "assets/images/airport-bg.png",
        appBar: AppBar(title: Text('service_airport_transfer'.tr())),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTripTypeToggle(),
                      const SizedBox(height: 16),
                      _buildLocationCard(),
                      const SizedBox(height: 16),
                      _buildFlightInfo(),
                      const SizedBox(height: 16),
                      _buildTerminal(),
                      const SizedBox(height: 16),
                      _buildDateTime(),
                      const SizedBox(height: 16),
                      BookingFor(
                        selected: _bookingFor,
                        onChanged: (val) => setState(() => _bookingFor = val),
                      ),
                      const SizedBox(height: 16),
                      _buildMeetGreetBanner(),
                      const SizedBox(height: 24),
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
                    final now = DateTime.now();
                    final isToday =
                        _selectedDate.year == now.year &&
                        _selectedDate.month == now.month &&
                        _selectedDate.day == now.day;

                    if (isToday) {
                      _showSnackBar('error_select_date_other_than_today'.tr());
                      return;
                    }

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
                    if (_flightController.text.isEmpty) {
                      _showSnackBar('error_enter_flight_number'.tr());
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

  Widget _buildTripTypeToggle() {
    const gradient = LinearGradient(
      colors: [Color(0xFF11A0B3), Color(0xFF01626D)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_tripType == TripType.arrival) return;
                setState(() {
                  _tripType = TripType.arrival;
                  pickupLocation = null;
                  dropOffLocation = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: _tripType == TripType.arrival ? gradient : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.flight_land,
                      color: _tripType == TripType.arrival
                          ? Colors.white
                          : Colors.grey.shade600,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'arrival'.tr(),
                      style: TextStyle(
                        color: _tripType == TripType.arrival
                            ? Colors.white
                            : Colors.grey.shade600,
                        fontWeight: _tripType == TripType.arrival
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_tripType == TripType.departure) return;
                setState(() {
                  _tripType = TripType.departure;
                  pickupLocation = null;
                  dropOffLocation = null;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: _tripType == TripType.departure ? gradient : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.flight_takeoff,
                      color: _tripType == TripType.departure
                          ? Colors.white
                          : Colors.grey.shade600,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'departure'.tr(),
                      style: TextStyle(
                        color: _tripType == TripType.departure
                            ? Colors.white
                            : Colors.grey.shade600,
                        fontWeight: _tripType == TripType.departure
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
            onTap: _tripType == TripType.arrival
                ? _navigateToAirportSelection
                : _navigateToPickupLocation,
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
                    child: _tripType == TripType.arrival
                        ? const Icon(
                            Icons.airplanemode_active,
                            color: AppTheme.gradientGreenStart,
                            size: 18,
                          )
                        : const HeroIcon(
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
                          _tripType == TripType.arrival
                              ? 'pickup_airport'.tr()
                              : 'pickup_location'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF868787),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pickupLocation != null
                              ? pickupLocation?.address ?? ""
                              : _tripType == TripType.arrival
                              ? 'select_airport'.tr()
                              : 'enter_pickup_location'.tr(),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _tripType == TripType.departure
                      ? const Icon(
                          Icons.my_location,
                          color: AppTheme.gradientGreenStart,
                          size: 18,
                        )
                      : const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF868787),
                          size: 20,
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
            onTap: _tripType == TripType.departure
                ? _navigateToAirportSelection
                : _navigateToDropoffLocation,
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
                    child: _tripType == TripType.departure
                        ? const Icon(
                            Icons.airplanemode_active,
                            color: AppTheme.gradientGreenStart,
                            size: 18,
                          )
                        : const HeroIcon(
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
                          _tripType == TripType.departure
                              ? 'destination_airport'.tr()
                              : 'destination'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF868787),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dropOffLocation != null
                              ? dropOffLocation?.address ?? ""
                              : _tripType == TripType.departure
                              ? 'select_airport'.tr()
                              : 'enter_destination'.tr(),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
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

  void _navigateToAirportSelection() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AirportSelectionScreen()),
    ).then((result) {
      if (result != null && result is LocationResult) {
        setState(() {
          if (_tripType == TripType.arrival) {
            pickupLocation = result;
          } else {
            dropOffLocation = result;
          }
        });
        _updateBookingData();
      }
    });
  }

  void _navigateToPickupLocation() async {
    LocationResult? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => PickupDropoffLocationScreen(isDropoff: false),
      ),
    );
    if (result != null) {
      setState(() => pickupLocation = result);
      _updateBookingData();
    }
  }

  void _navigateToDropoffLocation() async {
    LocationResult? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => PickupDropoffLocationScreen(isDropoff: true),
      ),
    );
    if (result != null) {
      setState(() => dropOffLocation = result);
      _updateBookingData();
    }
  }

  Widget _buildFlightInfo() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'flight_information'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFE4F6FA),
              //     borderRadius: BorderRadius.circular(20),
              //   ),
              //   child: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       const Icon(
              //         Icons.check_circle,
              //         color: AppTheme.gradientGreenStart,
              //         size: 11,
              //       ),
              //       const SizedBox(width: 3),
              //       Text(
              //         'flight_tracking_included'.tr(),
              //         style: const TextStyle(
              //           color: AppTheme.gradientGreenStart,
              //           fontSize: 10,
              //           fontWeight: FontWeight.w500,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _flightController,
            // readOnly: true,
            onTap: () async {
              // final flightData = await FlightNumberBottomSheet.show(context);
              // if (flightData != null) {
              //   _autoFillFlightData(flightData);
              // }
            },
            style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
            decoration: InputDecoration(
              hintText: 'flight_number_label'.tr(),
              hintStyle: TextStyle(
                color: const Color(0xFF868787).withOpacity(0.5),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.flight_takeoff,
                color: AppTheme.gradientGreenStart,
                size: 20,
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminal() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 3,
            children: [
              Text(
                'terminal'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'optional'.tr(),
                style: TextStyle(
                  color: Colors.grey.shade400,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _terminalController,
            style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
            decoration: InputDecoration(
              hintText: 'enter_terminal_optional'.tr(),
              hintStyle: TextStyle(
                color: const Color(0xFF868787).withOpacity(0.5),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.door_front_door_outlined,
                color: AppTheme.gradientGreenStart,
                size: 20,
              ),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _autoFillFlightData(FlightData flightData) {
    setState(() {
      _flightController.text = flightData.flightNumber;
      _terminalController.text = flightData.toTerminal;
      _selectedDate = flightData.date;
      _selectedTime = _parseTimeOfDay(flightData.arrivalTime);
    });
    _updateBookingData();
  }

  TimeOfDay _parseTimeOfDay(String timeString) {
    final parts = timeString.trim().split(' ');
    if (parts.length != 2) return _selectedTime;

    final timeParts = parts[0].split(':');
    if (timeParts.length != 2) return _selectedTime;

    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final amPm = parts[1].toUpperCase();

    if (amPm == 'PM' && hour != 12) {
      hour += 12;
    } else if (amPm == 'AM' && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  Widget _buildDateTime() {
    return PickupDateTime(
      selectedDate: _selectedDate,
      selectedTime: _selectedTime,
      onPickDate: () => _pickDate(context),
      onPickTime: () => _pickTime(context),
    );
  }

  Widget _buildMeetGreetBanner() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: AssetImage('assets/images/airport-meet-greet.jpg'),
          fit: BoxFit.cover,
          alignment: AlignmentGeometry.xy(0, -0.35),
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
                      'meet_greet_title'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'meet_greet_desc'.tr(),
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
                  Icons.my_location,
                  'feature_flight_monitoring'.tr(),
                ),
                _buildFeatureChip(
                  Icons.access_time,
                  'feature_complimentary_waiting'.tr(),
                ),
                _buildFeatureChip(
                  Icons.person_2_outlined,
                  'feature_professional_chauffeur'.tr(),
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
