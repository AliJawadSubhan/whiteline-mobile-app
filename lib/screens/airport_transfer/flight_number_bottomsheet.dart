import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class FlightNumberBottomSheet {
  static Future<FlightData?> show(BuildContext context) {
    return showModalBottomSheet<FlightData>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const _FlightNumberSheet(),
      ),
    );
  }
}

class _FlightNumberSheet extends StatefulWidget {
  const _FlightNumberSheet();

  @override
  State<_FlightNumberSheet> createState() => _FlightNumberSheetState();
}

class _FlightNumberSheetState extends State<_FlightNumberSheet> {
  final TextEditingController _flightController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  DateTime? _selectedDate;
  bool _showCalendar = false;
  bool _flightFound = false;

  FlightData? _selectedFlight;

  final Map<String, FlightData> _mockFlights = {
    'PK753': FlightData(
      flightNumber: 'PK753',
      from: 'Islamabad',
      fromCode: 'ISB',
      fromTerminal: 'T',
      to: 'Riyadh',
      toCode: 'RUH',
      toTerminal: 'T5',
      departureTime: '9:15 AM',
      arrivalTime: '12:45 PM',
      date: DateTime.now().add(const Duration(days: 3)),
    ),
    'PK754': FlightData(
      flightNumber: 'PK754',
      from: 'Riyadh',
      fromCode: 'RUH',
      fromTerminal: 'T5',
      to: 'Islamabad',
      toCode: 'ISB',
      toTerminal: 'T',
      departureTime: '2:30 PM',
      arrivalTime: '8:45 PM',
      date: DateTime.now().add(const Duration(days: 2)),
    ),
    'EK231': FlightData(
      flightNumber: 'EK231',
      from: 'Dubai',
      fromCode: 'DXB',
      fromTerminal: '3',
      to: 'London',
      toCode: 'LHR',
      toTerminal: 'T4',
      departureTime: '7:00 AM',
      arrivalTime: '11:30 AM',
      date: DateTime.now().add(const Duration(days: 3)),
    ),
    'SV101': FlightData(
      flightNumber: 'SV101',
      from: 'Jeddah',
      fromCode: 'JED',
      fromTerminal: '1',
      to: 'Riyadh',
      toCode: 'RUH',
      toTerminal: 'T5',
      departureTime: '10:00 AM',
      arrivalTime: '11:30 AM',
      date: DateTime.now().add(const Duration(days: 2)),
    ),
  };

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDate(
      DateTime.now().add(const Duration(days: 2)),
    );
    _selectedDate = DateTime.now().add(const Duration(days: 2));
  }

  void _toggleCalendar() => setState(() => _showCalendar = !_showCalendar);

  void _searchFlight() {
    final flightNum = _flightController.text.trim().toUpperCase();
    final flight = _mockFlights[flightNum];

    if (flight != null) {
      setState(() {
        _selectedFlight = FlightData(
          flightNumber: flight.flightNumber,
          from: flight.from,
          fromCode: flight.fromCode,
          fromTerminal: flight.fromTerminal,
          to: flight.to,
          toCode: flight.toCode,
          toTerminal: flight.toTerminal,
          departureTime: flight.departureTime,
          arrivalTime: flight.arrivalTime,
          date: _selectedDate!,
        );
        _flightFound = true;
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error_flight_not_found'.tr())));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
  }

  void _confirmAndReturn() {
    if (_selectedFlight != null) {
      Navigator.of(context).pop(_selectedFlight);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF868787).withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                crossFadeState: _flightFound
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: _buildSearchForm(),
                secondChild: _buildFlightResult(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateField(),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(10),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'flight_information'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F6FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF11A0B3),
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'flight_tracking_included'.tr(),
                            style: const TextStyle(
                              color: Color(0xFF11A0B3),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _flightController,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'flight_number_label'.tr(),
                    hintStyle: TextStyle(
                      color: const Color(0xFF868787).withOpacity(0.5),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.flight_takeoff,
                      color: Color(0xFF11A0B3),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF11A0B3),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.maxFinite,
            height: 100,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/flight-ticket-background.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'from'.tr(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '--:--',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Image.asset("assets/icons/airplane-arrow.png", width: 75),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'to'.tr(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '--:--',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'find_flight'.tr(),
            onPressed: _flightController.text.isNotEmpty ? _searchFlight : null,
          ),
        ],
      ),
    );
  }

  Widget _buildDateField() {
    return Container(
      padding: const EdgeInsets.all(10),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _dateController,
            readOnly: true,
            onTap: _toggleCalendar,
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'hint_mm_dd_yyyy'.tr(),
              label: Text(
                'label_date'.tr(),
                style: TextStyle(color: AppTheme.greyStart),
              ),
              hintStyle: TextStyle(
                color: const Color(0xFF868787).withOpacity(0.5),
                fontSize: 14,
              ),
              suffixIcon: GestureDetector(
                onTap: _toggleCalendar,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4F6FA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF11A0B3),
                    size: 16,
                  ),
                ),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF11A0B3),
                  width: 1,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10, top: 3),
            child: Text(
              'hint_mm_dd_yyyy'.tr(),
              style: TextStyle(fontSize: 12, color: AppTheme.greyStart),
            ),
          ),
          if (_showCalendar)
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: TableCalendar(
                  firstDay: DateTime.now().add(const Duration(days: 1)),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: _selectedDate ?? DateTime.now(),
                  selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDate = selectedDay;
                      _dateController.text = _formatDate(selectedDay);
                      _showCalendar = false;
                    });
                  },
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF20272A),
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    selectedDecoration: const BoxDecoration(
                      color: Color(0xFF11A0B3),
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.gradientGreenStart,
                        width: 1,
                      ),
                    ),
                    todayTextStyle: const TextStyle(color: Colors.black),
                    disabledTextStyle: TextStyle(color: Colors.grey.shade400),
                    outsideDaysVisible: false,
                  ),
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF868787),
                      fontWeight: FontWeight.w500,
                    ),
                    weekendStyle: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF868787),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFlightResult() {
    final flight = _selectedFlight;
    if (flight == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date display (unchanged layout, translated hint/label)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                TextField(
                  controller: _dateController,
                  readOnly: true,
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'hint_mm_dd_yyyy'.tr(),
                    label: Text(
                      'label_date'.tr(),
                      style: TextStyle(color: AppTheme.greyStart),
                    ),
                    hintStyle: TextStyle(
                      color: const Color(0xFF868787).withOpacity(0.5),
                      fontSize: 14,
                    ),
                    suffixIcon: GestureDetector(
                      child: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4F6FA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF11A0B3),
                          size: 16,
                        ),
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF11A0B3)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 3),
                  child: Text(
                    'hint_mm_dd_yyyy'.tr(),
                    style: TextStyle(fontSize: 12, color: AppTheme.greyStart),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(10),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'flight_information'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F6FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppTheme.gradientGreenStart,
                            size: 11,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'flight_tracking_included'.tr(),
                            style: const TextStyle(
                              color: AppTheme.gradientGreenStart,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.flight_takeoff,
                        color: Color(0xFF11A0B3),
                        size: 20,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        flight.flightNumber,
                        style: const TextStyle(
                          color: Color(0xFF20272A),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Flight route card (unchanged, data stays English)
          Container(
            width: double.maxFinite,
            height: 100,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/flight-ticket-background.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        flight.from,
                        style: const TextStyle(
                          color: Color(0xFF20272A),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        flight.departureTime,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${flight.fromCode} · ${flight.fromTerminal}',
                        style: const TextStyle(
                          color: AppTheme.gradientGreenStart,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Image.asset("assets/icons/airplane-arrow.png", width: 75),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        flight.to,
                        style: const TextStyle(
                          color: Color(0xFF20272A),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        flight.arrivalTime,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${flight.toCode} · ${flight.toTerminal}',
                        style: const TextStyle(
                          color: AppTheme.gradientGreenStart,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: double.maxFinite),
              Text(
                tr(
                  'airport_estimated_pickup_time',
                  namedArgs: {'time': flight.arrivalTime},
                ),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'airport_flight_tracking_meet_note'.tr(),
                style: TextStyle(
                  color: AppTheme.greyStart,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          AppButton(
            text: 'confirm_and_continue'.tr(),
            onPressed: _confirmAndReturn,
          ),
        ],
      ),
    );
  }
}

// FlightData model — unchanged
class FlightData {
  final String flightNumber;
  final String from;
  final String fromCode;
  final String fromTerminal;
  final String to;
  final String toCode;
  final String toTerminal;
  final String departureTime;
  final String arrivalTime;
  final DateTime date;

  FlightData({
    required this.flightNumber,
    required this.from,
    required this.fromCode,
    required this.fromTerminal,
    required this.to,
    required this.toCode,
    required this.toTerminal,
    required this.departureTime,
    required this.arrivalTime,
    required this.date,
  });
}
