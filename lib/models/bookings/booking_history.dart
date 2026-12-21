import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:customerapp/screens/booking_history/booking_history.dart';

class BookingHistoryResponse {
  final bool success;
  final BookingHistoryData data;
  final String timestamp;

  BookingHistoryResponse({
    required this.success,
    required this.data,
    required this.timestamp,
  });

  factory BookingHistoryResponse.fromJson(Map<String, dynamic> json) {
    return BookingHistoryResponse(
      success: json['success'] ?? false,
      data: BookingHistoryData.fromJson(json['data']),
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class BookingHistoryData {
  final List<BookingHistoryItem> items;
  final int total;
  final int page;
  final int limit;

  BookingHistoryData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory BookingHistoryData.fromJson(Map<String, dynamic> json) {
    return BookingHistoryData(
      items:
          (json['items'] as List?)
              ?.map((item) => BookingHistoryItem.fromJson(item))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
    );
  }
}

enum BookingStatus { inProgress, confirmed, completed, cancelled }

class BookingHistoryItem {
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
  final DriverInfo? driver;
  final VehicleInfo? vehicle;
  final VehicleClass vehicleClass;

  BookingHistoryItem({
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

  factory BookingHistoryItem.fromJson(Map<String, dynamic> json) {
    return BookingHistoryItem(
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
      driver: json['driver'] != null
          ? DriverInfo.fromJson(json['driver'])
          : null,
      vehicle: json['vehicle'] != null
          ? VehicleInfo.fromJson(json['vehicle'])
          : null,
      vehicleClass: VehicleClass.fromJson(json['vehicleClass']),
    );
  }

  // Helper method to map status to BookingStatus enum
  BookingStatus get bookingStatus {
    switch (status) {
      case 'pending':
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'driver_assigned':
      case 'trip_started':
      case 'started':
      case 'arrived':
      case 'en_route':
      case 'in_progress':
        return BookingStatus.inProgress;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.confirmed;
    }
  }

  // Helper method to format date
  String get formattedDate {
    final localTime = scheduledDatetime.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[localTime.month - 1];
    final day = localTime.day;
    final year = localTime.year;
    return '$month $day, $year';
  }

  // Helper method to format time
  String get formattedTime {
    final localTime = scheduledDatetime.toLocal();
    final hour = localTime.hour > 12 ? localTime.hour - 12 : localTime.hour;
    final minute = localTime.minute.toString().padLeft(2, '0');
    final ampm = localTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}

class DriverInfo {
  final String id;
  final String fullName;
  final String serviceTier;
  final String phone;
  final String currentLat;
  final String currentLong;
  final String averageRating;
  final String? profileImage;
  final String? vehicleImage;
  final double? rating;

  DriverInfo({
    required this.id,
    required this.fullName,
    required this.serviceTier,
    required this.phone,
    required this.currentLat,
    required this.averageRating,
    required this.currentLong,
    this.profileImage,
    this.vehicleImage,
    this.rating,
  });

  factory DriverInfo.fromJson(Map<String, dynamic> json) {
    return DriverInfo(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['mobile'] ?? '',
      serviceTier: json['serviceTier'] ?? '',
      currentLat: json['currentLat'].toString() ?? '',
      currentLong: json['currentLng'].toString() ?? '',
      averageRating: json['average_rating'].toString() ?? '0',
      profileImage: json['profile_photo_url'],
      vehicleImage: json['vehicleFrontPhotoUrl'],
      rating: json['rating'] != null
          ? double.parse(json['rating'].toString())
          : null,
    );
  }
}

class VehicleInfo {
  final String id;
  final String? licensePlate;
  final String? color;
  final String? image;
  final String? make;
  final String? year;
  final String? model;

  VehicleInfo({
    required this.id,
    this.licensePlate,
    this.color,
    this.image,
    this.make,
    this.year,
    this.model,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      id: json['id'] ?? '',
      licensePlate: json['plateNumber'],
      color: json['color'],
      image: json['imageUrl'],
      make: json['make'],
      year: json['year'].toString(),
      model: json['model'],
    );
  }
}
