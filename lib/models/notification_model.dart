// lib/models/notification/notification_model.dart
import 'package:flutter/material.dart';

enum NotificationType {
  bookingConfirmed,
  driverEnRoute,
  driverArrived,
  tripStarted,
  tripCompleted,
  bookingCancelled,
  unknown,
}

class AppNotification {
  final String id;
  final NotificationType type;
  final String rawType;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final String? bookingId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.rawType,
    required this.title,
    required this.body,
    required this.data,
    required this.bookingId,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawType = (json['notification_type'] ?? '').toString();
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      type: _parseType(rawType),
      rawType: rawType,
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
      bookingId: json['booking_id']?.toString(),
      isRead: json['is_read'] == true,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static NotificationType _parseType(String raw) {
    switch (raw) {
      case 'booking_confirmed':
        return NotificationType.bookingConfirmed;
      case 'driver_en_route':
        return NotificationType.driverEnRoute;
      case 'driver_arrived':
        return NotificationType.driverArrived;
      case 'trip_started':
      case 'started':
        return NotificationType.tripStarted;
      case 'trip_completed':
        return NotificationType.tripCompleted;
      case 'booking_cancelled':
        return NotificationType.bookingCancelled;
      default:
        return NotificationType.unknown;
    }
  }

  /// Row icon asset + tint used by the notifications list.
  ({String asset, Color color, Color bg}) get iconSpec {
    switch (type) {
      case NotificationType.bookingConfirmed:
        return (
          asset: 'assets/icons/calendar.png',
          color: const Color(0xFF11A0B3),
          bg: const Color(0xFFE4F6FA),
        );
      case NotificationType.driverEnRoute:
      case NotificationType.driverArrived:
        return (
          asset: 'assets/icons/driver.png',
          color: const Color(0xFFD4A843),
          bg: const Color(0xFFFDF6E3),
        );
      case NotificationType.tripStarted:
      case NotificationType.tripCompleted:
        return (
          asset: 'assets/icons/card.png',
          color: const Color(0xFFE67E22),
          bg: const Color(0xFFFDF2E9),
        );
      case NotificationType.bookingCancelled:
        return (
          asset: 'assets/icons/close.png',
          color: const Color(0xFFE53935),
          bg: const Color(0xFFFDECEA),
        );
      default:
        return (
          asset: 'assets/icons/bell.png',
          color: const Color(0xFF7E57C2),
          bg: const Color(0xFFEDE7F6),
        );
    }
  }

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    rawType: rawType,
    title: title,
    body: body,
    data: data,
    bookingId: bookingId,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
  );
}

class NotificationsPage {
  final List<AppNotification> items;
  final int total;
  final int unread;
  final int page;
  final int limit;

  const NotificationsPage({
    required this.items,
    required this.total,
    required this.unread,
    required this.page,
    required this.limit,
  });

  factory NotificationsPage.fromJson(Map<String, dynamic> json) {
    final raw = (json['items'] as List?) ?? const [];
    return NotificationsPage(
      items: raw
          .whereType<Map>()
          .map((e) => AppNotification.fromJson(e.cast<String, dynamic>()))
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      unread: (json['unread'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}
