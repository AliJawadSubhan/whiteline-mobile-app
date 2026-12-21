import 'package:flutter/material.dart';

class SupportTicket {
  final String id;
  final String ticketNumber;
  final String customerId;
  final String? bookingId;
  final String subject;
  final String description;
  final String category;
  final String status;
  final String? adminNotes;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.customerId,
    this.bookingId,
    required this.subject,
    required this.description,
    required this.category,
    required this.status,
    this.adminNotes,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] ?? '',
      ticketNumber: json['ticketNumber'] ?? '',
      customerId: json['customerId'] ?? '',
      bookingId: json['bookingId'],
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? 'open',
      adminNotes: json['adminNotes'],
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  // Helper method to get status display name
  String get statusDisplayName {
    switch (status) {
      case 'open':
      case 'in_progress':
        return 'Under Review';
      case 'resolved':
      case 'closed':
        return 'Resolved';
      default:
        return status;
    }
  }

  // Helper method to get status color
  Color get statusColor {
    switch (status) {
      case 'open':
        return const Color(0xFFFF9800); // Orange
      case 'in_progress':
        return const Color(0xFF2196F3); // Blue
      case 'resolved':
        return const Color(0xFF4CAF50); // Green
      case 'closed':
        return const Color(0xFF9E9E9E); // Grey
      default:
        return const Color(0xFFFF9800);
    }
  }

  // Helper method to get status background color
  Color get statusBgColor {
    switch (status) {
      case 'open':
        return const Color(0xFFFFF3E0);
      case 'in_progress':
        return const Color(0xFFE3F2FD);
      case 'resolved':
        return const Color(0xFFE8F5E9);
      case 'closed':
        return const Color(0xFFF5F5F5);
      default:
        return const Color(0xFFFFF3E0);
    }
  }

  // Helper method to format date
  String get formattedDate {
    final localTime = createdAt.toLocal();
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
    final localTime = createdAt.toLocal();

    final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;

    final minute = localTime.minute.toString().padLeft(2, '0');
    final ampm = localTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $ampm';
  }

  // Helper method to get day name
  String get dayName {
    final localTime = createdAt.toLocal();
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[localTime.weekday - 1];
  }

  // Helper method to get time of day
  String get timeOfDay {
    final hour = createdAt.toLocal().hour;
    if (hour >= 5 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Afternoon';
    if (hour >= 17 && hour < 21) return 'Evening';
    return 'Night';
  }
}

// Response wrapper
class SupportTicketsResponse {
  final bool success;
  final SupportTicketsData data;
  final String timestamp;

  SupportTicketsResponse({
    required this.success,
    required this.data,
    required this.timestamp,
  });

  factory SupportTicketsResponse.fromJson(Map<String, dynamic> json) {
    return SupportTicketsResponse(
      success: json['success'] ?? false,
      data: SupportTicketsData.fromJson(json['data']),
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class SupportTicketsData {
  final List<SupportTicket> items;
  final int total;
  final int page;
  final int limit;

  SupportTicketsData({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory SupportTicketsData.fromJson(Map<String, dynamic> json) {
    return SupportTicketsData(
      items:
          (json['items'] as List?)
              ?.map((item) => SupportTicket.fromJson(item))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
    );
  }
}
