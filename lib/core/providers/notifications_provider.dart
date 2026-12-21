// lib/core/providers/notifications_provider.dart
import 'package:customerapp/core/api/notifications_service.dart';
import 'package:customerapp/models/notification_model.dart';
import 'package:flutter/foundation.dart';

enum NotificationsStatus { idle, loading, error, success }

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({NotificationsService? service})
    : _service = service ?? NotificationsService();

  final NotificationsService _service;

  final List<AppNotification> _items = [];
  List<AppNotification> get items => List.unmodifiable(_items);

  int _unread = 0;
  int get unread => _unread;

  int _total = 0;
  int get total => _total;

  int _page = 1;
  final int _limit = 20;
  bool _hasMore = true;
  bool get hasMore => _hasMore;

  NotificationsStatus _status = NotificationsStatus.idle;
  NotificationsStatus get status => _status;

  String? _error;
  String? get error => _error;

  bool get isLoading => _status == NotificationsStatus.loading;
  bool get isEmpty => _items.isEmpty && _status == NotificationsStatus.success;

  Future<void> loadNotifications({bool refresh = false}) async {
    if (_status == NotificationsStatus.loading) return;
    if (!refresh && !_hasMore) return;

    if (refresh) {
      _page = 1;
      _hasMore = true;
      _error = null;
    }

    _status = NotificationsStatus.loading;
    notifyListeners();

    try {
      final page = await _service.fetchNotifications(
        page: _page,
        limit: _limit,
      );

      if (refresh) {
        _items
          ..clear()
          ..addAll(page.items);
      } else {
        final existingIds = _items.map((e) => e.id).toSet();
        _items.addAll(page.items.where((e) => !existingIds.contains(e.id)));
      }

      _total = page.total;
      _unread = page.unread;
      _hasMore = _items.length < _total;
      if (_hasMore) _page += 1;

      _status = NotificationsStatus.success;
    } catch (e) {
      _error = e.toString();
      _status = NotificationsStatus.error;
    }
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1) return;

    final wasUnread = !_items[idx].isRead;
    _items[idx] = _items[idx].copyWith(isRead: true);
    if (wasUnread && _unread > 0) _unread -= 1;
    notifyListeners();

    try {
      await _service.markRead(id: id);
    } catch (e) {
      _items[idx] = _items[idx].copyWith(isRead: false);
      if (wasUnread) _unread += 1;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    _unread = 0;
    notifyListeners();

    try {
      await _service.markAllRead();
    } catch (e) {
      _error = e.toString();
      await loadNotifications(refresh: true);
    }
  }
}
