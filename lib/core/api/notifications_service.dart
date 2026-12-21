// lib/core/services/notifications_service.dart
import 'dart:developer';

import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/models/notification_model.dart';

class NotificationsService {
  final ApiClient _apiClient = ApiClient();

  /// GET /api/v1/customers/notifications
  Future<NotificationsPage> fetchNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '/api/v1/customers/notifications',
        queryParams: {'page': page, 'limit': limit},
      );

      log('fetchNotifications ${response.data}');

      // The list endpoint returns the payload directly at the top level,
      // not wrapped in a "data" key (per the OpenAPI sample).
      // If your ApiClient always unwraps "data", adjust accordingly.
      final body = response.data;
      final Map<String, dynamic> json =
          body is Map<String, dynamic> && body.containsKey('items')
          ? body
          : (body['data'] as Map<String, dynamic>);

      return NotificationsPage.fromJson(json);
    } catch (e) {
      rethrow;
    }
  }

  /// PATCH /api/v1/customers/notifications/{id}/read
  Future<bool> markRead({required String id}) async {
    try {
      final response = await _apiClient.patch(
        '/api/v1/customers/notifications/$id/read',
      );
      log('markRead $id ${response.data}');
      return response.data['is_read'] == true;
    } catch (e) {
      rethrow;
    }
  }

  /// PATCH /api/v1/customers/notifications/read-all
  Future<void> markAllRead() async {
    try {
      final response = await _apiClient.patch(
        '/api/v1/customers/notifications/read-all',
      );
      log('markAllRead ${response.data}');
    } catch (e) {
      rethrow;
    }
  }
}
