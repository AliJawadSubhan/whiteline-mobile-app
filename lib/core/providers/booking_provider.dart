// lib/providers/booking_provider.dart
import 'package:customerapp/models/booking_duration.dart';
import 'package:customerapp/models/bookings/booking_request.dart';
import 'package:customerapp/models/bookings/booking_type.dart';
import 'package:customerapp/models/bookings/guest_info.dart';
import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:customerapp/models/bookings/vehicle_model.dart';
import 'package:customerapp/screens/location_selector/pickup_location_selector_screen.dart';
import 'package:flutter/material.dart';

class BookingProvider extends ChangeNotifier {
  // Current booking
  BookingRequest? _currentBooking;

  // Common fields
  BookingType? _selectedBookingType;
  LocationResult? _pickupLocation;
  LocationResult? _destinationLocation;
  DateTime? _pickupDateTime;
  bool _isForGuest = false;
  GuestInfo? _guestInfo;
  Vehicle? _selectedVehicle;
  VehicleClass? _selectedVehicleClass;

  // Airport specific
  String? _flightNumber;
  String? _terminal;
  bool _isAirportArrival = true;

  // Hourly/Day Service specific
  DayServiceType? _dayServiceType;
  int? _durationHours;

  // Getters
  BookingType? get selectedBookingType => _selectedBookingType;
  LocationResult? get pickupLocation => _pickupLocation;
  LocationResult? get destinationLocation => _destinationLocation;
  DateTime? get pickupDateTime => _pickupDateTime;
  bool get isForGuest => _isForGuest;
  GuestInfo? get guestInfo => _guestInfo;
  Vehicle? get selectedVehicle => _selectedVehicle;
  VehicleClass? get selectedVehicleClass => _selectedVehicleClass;
  String? get flightNumber => _flightNumber;
  String? get terminal => _terminal;
  bool get isAirportArrival => _isAirportArrival;
  DayServiceType? get dayServiceType => _dayServiceType;
  int? get durationHours => _durationHours;

  // Validation
  bool get isBookingComplete {
    if (_pickupLocation == null || _pickupDateTime == null) return false;

    switch (_selectedBookingType) {
      case BookingType.airport:
        return _destinationLocation != null &&
            _flightNumber != null &&
            _flightNumber!.isNotEmpty;
      case BookingType.cityTrip:
      case BookingType.cityToCity:
      case BookingType.dayService:
        return _destinationLocation != null;
      case BookingType.hourly:
        return true;
      case null:
        return false;
    }
  }

  // Setters
  void setBookingType(BookingType type) {
    _selectedBookingType = type;
    _resetBookingSpecificFields();
    notifyListeners();
  }

  void setPickupLocation(LocationResult location) {
    _pickupLocation = location;
    notifyListeners();
  }

  void setDestinationLocation(LocationResult? location) {
    _destinationLocation = location;
    notifyListeners();
  }

  void setPickupDateTime(DateTime dateTime) {
    _pickupDateTime = dateTime;
    notifyListeners();
  }

  void setGuestInfo(GuestInfo? info, bool isForGuest) {
    _isForGuest = isForGuest;
    _guestInfo = info;
    notifyListeners();
  }

  void setSelectedVehicle(Vehicle vehicle, VehicleClass vehicleClass) {
    _selectedVehicle = vehicle;
    _selectedVehicleClass = vehicleClass;
    notifyListeners();
  }

  // Airport specific
  void setFlightNumber(String flightNumber) {
    _flightNumber = flightNumber;
    notifyListeners();
  }

  void setTerminal(String? terminal) {
    _terminal = terminal;
    notifyListeners();
  }

  void setAirportArrival(bool isArrival) {
    _isAirportArrival = isArrival;
    notifyListeners();
  }

  // Hourly duration
  void setDurationHours(int hours) {
    _durationHours = hours;
    notifyListeners();
  }

  // Booking duration
  void setDayServiceType(DayServiceType dayServiceType) {
    _dayServiceType = dayServiceType;
    notifyListeners();
  }

  // Build booking request
  BookingRequest? buildBooking() {
    if (!isBookingComplete || _selectedBookingType == null) return null;

    switch (_selectedBookingType!) {
      case BookingType.airport:
        return BookingRequest.airport(
          pickupLocation: _pickupLocation!,
          destinationLocation: _destinationLocation!,
          pickupDateTime: _pickupDateTime!,
          flightNumber: _flightNumber!,
          terminal: _terminal,
          isAirportArrival: _isAirportArrival,
          isForGuest: _isForGuest,
          guestInfo: _guestInfo,
          selectedVehicle: _selectedVehicle,
          selectedVehicleClass: _selectedVehicleClass,
        );

      case BookingType.hourly:
        return BookingRequest.hourly(
          pickupLocation: _pickupLocation!,
          destinationLocation: _destinationLocation,
          pickupDateTime: _pickupDateTime!,
          durationHours: _durationHours,
          isForGuest: _isForGuest,
          guestInfo: _guestInfo,
          selectedVehicle: _selectedVehicle,
          selectedVehicleClass: _selectedVehicleClass,
        );

      case BookingType.cityTrip:
        return BookingRequest.oneWay(
          pickupLocation: _pickupLocation!,
          destinationLocation: _destinationLocation!,
          pickupDateTime: _pickupDateTime!,
          isForGuest: _isForGuest,
          guestInfo: _guestInfo,
          selectedVehicle: _selectedVehicle,
          selectedVehicleClass: _selectedVehicleClass,
        );

      case BookingType.cityToCity:
        return BookingRequest.cityToCity(
          pickupLocation: _pickupLocation!,
          destinationLocation: _destinationLocation!,
          pickupDateTime: _pickupDateTime!,
          isForGuest: _isForGuest,
          guestInfo: _guestInfo,
          selectedVehicle: _selectedVehicle,
          selectedVehicleClass: _selectedVehicleClass,
        );

      case BookingType.dayService:
        return BookingRequest.dayService(
          pickupLocation: _pickupLocation!,
          destinationLocation: _destinationLocation!,
          pickupDateTime: _pickupDateTime!,
          dayServiceType: _dayServiceType!,
          isForGuest: _isForGuest,
          guestInfo: _guestInfo,
          selectedVehicle: _selectedVehicle,
          selectedVehicleClass: _selectedVehicleClass,
        );
    }
  }

  // Reset specific fields when switching booking types
  void _resetBookingSpecificFields() {
    _destinationLocation = null;
    _flightNumber = null;
    _terminal = null;
    _dayServiceType = null;
    _selectedVehicle = null;
    _selectedVehicleClass = null;
  }

  // Clear all booking data
  void clearBooking() {
    _selectedBookingType = null;
    _pickupLocation = null;
    _destinationLocation = null;
    _pickupDateTime = null;
    _isForGuest = false;
    _guestInfo = null;
    _selectedVehicle = null;
    _selectedVehicleClass = null;
    _flightNumber = null;
    _terminal = null;
    _dayServiceType = null;
    notifyListeners();
  }
}
