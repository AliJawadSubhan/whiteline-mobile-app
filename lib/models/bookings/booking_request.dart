// lib/models/booking/booking_request.dart
import 'package:customerapp/models/booking_duration.dart';
import 'package:customerapp/models/bookings/guest_info.dart';
import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:customerapp/models/bookings/vehicle_model.dart';
import 'package:customerapp/screens/location_selector/pickup_location_selector_screen.dart';
import 'package:equatable/equatable.dart';
import 'booking_type.dart';

class BookingRequest extends Equatable {
  // Common fields
  final BookingType bookingType;
  final LocationResult pickupLocation;
  final LocationResult? destinationLocation;
  final DateTime pickupDateTime;
  final bool isForGuest;
  final GuestInfo? guestInfo;
  final Vehicle? selectedVehicle;
  final VehicleClass? selectedVehicleClass;

  // Airport specific
  final String? flightNumber;
  final String? terminal;

  /// Airport only: true = arrival (pickup at airport), false = departure.
  final bool? isAirportArrival;
  final bool? isReturnTrip;
  final DateTime? returnDateTime;

  // Hourly/Day Service specific
  final DayServiceType? dayServiceType;

  /// Hourly only: number of hours booked.
  final int? durationHours;

  const BookingRequest({
    required this.bookingType,
    required this.pickupLocation,
    this.destinationLocation,
    required this.pickupDateTime,
    this.isForGuest = false,
    this.guestInfo,
    this.selectedVehicle,
    this.selectedVehicleClass,
    this.flightNumber,
    this.terminal,
    this.isAirportArrival,
    this.isReturnTrip,
    this.returnDateTime,
    this.dayServiceType,
    this.durationHours,
  });

  // Factory methods for each booking type
  factory BookingRequest.airport({
    required LocationResult pickupLocation,
    required LocationResult destinationLocation,
    required DateTime pickupDateTime,
    required String flightNumber,
    String? terminal,
    bool isAirportArrival = true,
    bool isReturnTrip = false,
    DateTime? returnDateTime,
    bool isForGuest = false,
    GuestInfo? guestInfo,
    Vehicle? selectedVehicle,
    VehicleClass? selectedVehicleClass,
  }) {
    return BookingRequest(
      bookingType: BookingType.airport,
      pickupLocation: pickupLocation,
      destinationLocation: destinationLocation,
      pickupDateTime: pickupDateTime,
      isForGuest: isForGuest,
      guestInfo: guestInfo,
      selectedVehicle: selectedVehicle,
      selectedVehicleClass: selectedVehicleClass,
      flightNumber: flightNumber,
      terminal: terminal,
      isAirportArrival: isAirportArrival,
      isReturnTrip: isReturnTrip,
      returnDateTime: returnDateTime,
    );
  }

  factory BookingRequest.hourly({
    required LocationResult pickupLocation,
    LocationResult? destinationLocation,
    required DateTime pickupDateTime,
    int? durationHours,
    bool isForGuest = false,
    GuestInfo? guestInfo,
    Vehicle? selectedVehicle,
    VehicleClass? selectedVehicleClass,
  }) {
    return BookingRequest(
      bookingType: BookingType.hourly,
      pickupLocation: pickupLocation,
      destinationLocation: destinationLocation,
      pickupDateTime: pickupDateTime,
      durationHours: durationHours,
      isForGuest: isForGuest,
      guestInfo: guestInfo,
      selectedVehicle: selectedVehicle,
      selectedVehicleClass: selectedVehicleClass,
    );
  }

  factory BookingRequest.oneWay({
    required LocationResult pickupLocation,
    required LocationResult destinationLocation,
    required DateTime pickupDateTime,
    bool isForGuest = false,
    GuestInfo? guestInfo,
    Vehicle? selectedVehicle,
    VehicleClass? selectedVehicleClass,
  }) {
    return BookingRequest(
      bookingType: BookingType.cityTrip,
      pickupLocation: pickupLocation,
      destinationLocation: destinationLocation,
      pickupDateTime: pickupDateTime,
      isForGuest: isForGuest,
      guestInfo: guestInfo,
      selectedVehicle: selectedVehicle,
      selectedVehicleClass: selectedVehicleClass,
    );
  }

  factory BookingRequest.cityToCity({
    required LocationResult pickupLocation,
    required LocationResult destinationLocation,
    required DateTime pickupDateTime,
    bool isForGuest = false,
    GuestInfo? guestInfo,
    Vehicle? selectedVehicle,
    VehicleClass? selectedVehicleClass,
    String? notes,
  }) {
    return BookingRequest(
      bookingType: BookingType.cityToCity,
      pickupLocation: pickupLocation,
      destinationLocation: destinationLocation,
      pickupDateTime: pickupDateTime,
      isForGuest: isForGuest,
      guestInfo: guestInfo,
      selectedVehicle: selectedVehicle,
      selectedVehicleClass: selectedVehicleClass,
    );
  }

  factory BookingRequest.dayService({
    required LocationResult pickupLocation,
    required LocationResult destinationLocation,
    required DateTime pickupDateTime,
    required DayServiceType dayServiceType,
    bool isForGuest = false,
    GuestInfo? guestInfo,
    Vehicle? selectedVehicle,
    VehicleClass? selectedVehicleClass,
    String? notes,
  }) {
    return BookingRequest(
      bookingType: BookingType.dayService,
      pickupLocation: pickupLocation,
      destinationLocation: destinationLocation,
      pickupDateTime: pickupDateTime,
      isForGuest: isForGuest,
      guestInfo: guestInfo,
      selectedVehicle: selectedVehicle,
      selectedVehicleClass: selectedVehicleClass,
      dayServiceType: dayServiceType,
    );
  }

  // Convert to JSON for API
  Map<String, dynamic> toJson() {
    final json = {
      'booking_type': bookingType == BookingType.dayService
          ? dayServiceType?.apiValue
          : bookingType.apiValue,
      'pickup_location': pickupLocation.address,
      'pickup_date_time': pickupDateTime.toIso8601String(),
      'is_for_guest': isForGuest,
    };

    if (destinationLocation != null) {
      json['destination_location'] = destinationLocation!.address;
    }

    if (guestInfo != null) {
      json['guest_info'] = guestInfo!.toJson();
    }

    if (selectedVehicle != null) {
      json['selected_vehicle'] = selectedVehicle!.toJson();
    }

    if (selectedVehicleClass != null) {
      json['selected_vehicle_class'] = selectedVehicleClass!.id;
    }

    // Airport specific
    if (flightNumber != null) json['flight_number'] = flightNumber ?? "";
    if (terminal != null) json['terminal'] = terminal ?? "";

    // Booking duration
    if (dayServiceType != null) {
      json['day_service_type'] = dayServiceType == DayServiceType.halfDay
          ? "half_day"
          : "full_day";
    }

    return json;
  }

  @override
  List<Object?> get props => [
    bookingType,
    pickupLocation,
    destinationLocation,
    pickupDateTime,
    isForGuest,
    guestInfo,
    selectedVehicle,
    selectedVehicleClass,
    flightNumber,
    terminal,
    isReturnTrip,
    returnDateTime,
    dayServiceType,
  ];
}
