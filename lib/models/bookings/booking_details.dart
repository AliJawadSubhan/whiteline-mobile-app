import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:customerapp/models/bookings/vehicle_model.dart';

class BookingDetailsResponse {
  final bool success;
  final BookingData data;
  final String timestamp;

  BookingDetailsResponse({
    required this.success,
    required this.data,
    required this.timestamp,
  });

  factory BookingDetailsResponse.fromJson(Map<String, dynamic> json) {
    return BookingDetailsResponse(
      success: json['success'] ?? false,
      data: BookingData.fromJson(json['data']),
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class BookingData {
  final String id;
  final String bookingNumber;
  final String bookingType;
  final String serviceType;
  final String? customerId;
  final String? driverId;
  final String? vehicleId;
  final String vehicleClassId;
  final bool isGuestBooking;
  final String? guestPassengerId;
  final String pickupAddress;
  final String pickupLat;
  final String pickupLng;
  final String dropoffAddress;
  final String dropoffLat;
  final String dropoffLng;
  final String? terminal;
  final String? flightNumber;
  final DateTime scheduledDatetime;
  final int? durationHours;
  final double? distanceKm;
  final int? durationMinutes;
  final String status;
  final String baseFare;
  final String distanceFare;
  final String serviceFee;
  final String taxesAndLevies;
  final String vatAmount;
  final String totalFare;
  final String paymentStatus;
  final String? paymentMethod;
  final String? paymentCardLast4;
  final String? paymentTransactionId;
  final DateTime? paidAt;
  final DateTime? driverAcceptedAt;
  final DateTime? driverArrivedAt;
  final DateTime? tripStartedAt;
  final DateTime? tripCompletedAt;
  final String? cancelledBy;
  final String? cancellationReason;
  final double? customerRating;
  final String? customerFeedback;
  final String? specialNotes;
  final String? pickupNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Driver? driver;
  final Vehicle? vehicle;
  final VehicleClass vehicleClass;

  BookingData({
    required this.id,
    required this.bookingNumber,
    required this.bookingType,
    required this.serviceType,
    this.customerId,
    this.driverId,
    this.vehicleId,
    required this.vehicleClassId,
    required this.isGuestBooking,
    this.guestPassengerId,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffAddress,
    required this.dropoffLat,
    required this.dropoffLng,
    this.terminal,
    this.flightNumber,
    required this.scheduledDatetime,
    this.durationHours,
    this.distanceKm,
    this.durationMinutes,
    required this.status,
    required this.baseFare,
    required this.distanceFare,
    required this.serviceFee,
    required this.taxesAndLevies,
    required this.vatAmount,
    required this.totalFare,
    required this.paymentStatus,
    this.paymentMethod,
    this.paymentCardLast4,
    this.paymentTransactionId,
    this.paidAt,
    this.driverAcceptedAt,
    this.driverArrivedAt,
    this.tripStartedAt,
    this.tripCompletedAt,
    this.cancelledBy,
    this.cancellationReason,
    this.customerRating,
    this.customerFeedback,
    this.specialNotes,
    this.pickupNotes,
    required this.createdAt,
    required this.updatedAt,
    this.driver,
    this.vehicle,
    required this.vehicleClass,
  });

  factory BookingData.fromJson(Map<String, dynamic> json) {
    return BookingData(
      id: json['id'] ?? '',
      bookingNumber: json['bookingNumber'] ?? '',
      bookingType: json['bookingType'] ?? '',
      serviceType: json['serviceType'] ?? '',
      customerId: json['customerId'],
      driverId: json['driverId'],
      vehicleId: json['vehicleId'],
      vehicleClassId: json['vehicleClassId'] ?? '',
      isGuestBooking: json['isGuestBooking'] ?? false,
      guestPassengerId: json['guestPassengerId'],
      pickupAddress: json['pickupAddress'] ?? '',
      pickupLat: json['pickupLat'] ?? '',
      pickupLng: json['pickupLng'] ?? '',
      dropoffAddress: json['dropoffAddress'] ?? '',
      dropoffLat: json['dropoffLat'] ?? '',
      dropoffLng: json['dropoffLng'] ?? '',
      terminal: json['terminal'],
      flightNumber: json['flightNumber'],
      scheduledDatetime: DateTime.parse(json['scheduledDatetime']),
      durationHours: json['durationHours'],
      distanceKm: json['distanceKm'] != null
          ? double.parse(json['distanceKm'].toString())
          : null,
      durationMinutes: json['durationMinutes'],
      status: json['status'] ?? '',
      baseFare: json['baseFare'] ?? '',
      distanceFare: json['distanceFare'] ?? '',
      serviceFee: json['serviceFee'] ?? '',
      taxesAndLevies: json['taxesAndLevies'] ?? '',
      vatAmount: json['vatAmount'] ?? '',
      totalFare: json['totalFare'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      paymentMethod: json['paymentMethod'],
      paymentCardLast4: json['paymentCardLast4'],
      paymentTransactionId: json['paymentTransactionId'],
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
      driverAcceptedAt: json['driverAcceptedAt'] != null
          ? DateTime.parse(json['driverAcceptedAt'])
          : null,
      driverArrivedAt: json['driverArrivedAt'] != null
          ? DateTime.parse(json['driverArrivedAt'])
          : null,
      tripStartedAt: json['tripStartedAt'] != null
          ? DateTime.parse(json['tripStartedAt'])
          : null,
      tripCompletedAt: json['tripCompletedAt'] != null
          ? DateTime.parse(json['tripCompletedAt'])
          : null,
      cancelledBy: json['cancelledBy'],
      cancellationReason: json['cancellationReason'],
      customerRating: json['customerRating'] != null
          ? double.parse(json['customerRating'].toString())
          : null,
      customerFeedback: json['customerFeedback'],
      specialNotes: json['specialNotes'],
      pickupNotes: json['pickupNotes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      driver: json['driver'] != null ? Driver.fromJson(json['driver']) : null,
      vehicle: json['vehicle'] != null
          ? Vehicle.fromJson(json['vehicle'])
          : null,
      vehicleClass: VehicleClass.fromJson(json['vehicleClass']),
    );
  }
}

class Driver {
  final String id;
  final String firstName;
  final String lastName;
  final String? profileImage;
  final double? rating;
  final double? currentLat;
  final double? currentLong;
  final String? phoneNumber;

  Driver({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.profileImage,
    this.rating,
    required this.currentLat,
    required this.currentLong,
    this.phoneNumber,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'] ?? '',
      firstName: json['full_name'] ?? '',
      lastName: json['lastName'] ?? '',
      profileImage: json['profile_photo_url'],
      currentLat: json['current_lat'] != null
          ? double.tryParse(json['current_lat'].toString())
          : null,
      currentLong: json['current_lng'] != null
          ? double.tryParse(json['current_lng'].toString())
          : null,
      rating: json['average_rating'] != null
          ? double.parse(json['average_rating'].toString())
          : null,
      phoneNumber: json['mobile'],
    );
  }
}
