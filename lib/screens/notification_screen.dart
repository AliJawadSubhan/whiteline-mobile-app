import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/models/notification_model.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationsProvider>().loadNotifications(refresh: true);
      context.read<NotificationsProvider>().markAllRead();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<NotificationsProvider>().loadNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('notifications'.tr())),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _buildHeaderNotification(),
            ),
            Expanded(
              child: Consumer<NotificationsProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.items.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.status == NotificationsStatus.error &&
                      provider.items.isEmpty) {
                    return _buildErrorState(
                      provider.error ?? 'error_failed_load_notifications'.tr(),
                      () => provider.loadNotifications(refresh: true),
                    );
                  }

                  if (provider.isEmpty) {
                    return _buildEmptyState();
                  }

                  final items = provider.items;
                  final showLoader = provider.hasMore;

                  return RefreshIndicator(
                    onRefresh: () => provider.loadNotifications(refresh: true),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: items.length + (showLoader ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return _buildNotificationCard(items[index]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderNotification() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: HeroIcon(
            HeroIcons.bell,
            color: AppTheme.primary,
            size: 20,
            style: HeroIconStyle.solid,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'notifications_note'.tr(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(AppNotification notification) {
    final spec = notification.iconSpec;

    return GestureDetector(
      onTap: () {
        final provider = context.read<NotificationsProvider>();
        if (!notification.isRead) provider.markRead(notification.id);

        final bookingId = notification.bookingId;
        if (bookingId != null && bookingId.isNotEmpty) {
          BookingNavigation.open(Navigator.of(context), bookingId);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(color: spec.bg, shape: BoxShape.circle),
              child: Image.asset(
                spec.asset,
                color: spec.color,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.notifications, color: spec.color, size: 20),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: const TextStyle(
                            color: Color(0xFF20272A),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        _formatTime(notification.createdAt),
                        style: TextStyle(
                          color: const Color(0xFF868787).withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      color: Color(0xFF868787),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text(
          'no_notifications'.tr(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF868787),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.black,
              ),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return 'time_just_now'.tr();
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} ${'time_min_ago'.tr()}';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} ${'time_hr_ago'.tr()}';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} ${'time_day_ago'.tr()}';
    }
    return '${t.day}/${t.month}/${t.year}';
  }
}
