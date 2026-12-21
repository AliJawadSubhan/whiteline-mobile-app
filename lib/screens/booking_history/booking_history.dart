import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/models/bookings/booking_history.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/booking_history/cancelled_ride_details_screen.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/date_range_dropdown.dart';
import 'package:customerapp/widgets/location_pickup_dropoff.dart';
import 'package:customerapp/widgets/skeleton_loading.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_theme.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen>
    with SingleTickerProviderStateMixin {
  final BookingService _bookingService = BookingService();

  // Internal tab key — never displayed, only used for API filtering
  String _selectedTabKey = 'in_progress';
  DateRangeFilter _selectedFilter = DateRangeFilter.allTime;

  List<BookingHistoryItem> _bookings = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalItems = 0;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;

  final ScrollController _scrollController = ScrollController();
  late AnimationController _shimmerAnimationController;
  late Animation<double> _shimmerAnimation;

  /// Tab definitions: internal key + translation key for the label
  final List<({String key, String labelKey})> _tabs = const [
    (key: 'in_progress', labelKey: 'status_in_progress'),
    (key: 'scheduled', labelKey: 'status_scheduled'),
    (key: 'completed', labelKey: 'status_completed'),
    (key: 'cancelled', labelKey: 'status_cancelled'),
  ];

  @override
  void initState() {
    super.initState();
    _shimmerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _shimmerAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    _fetchBookings();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _shimmerAnimationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreIfNeeded();
    }
  }

  void _loadMoreIfNeeded() {
    if (!_isLoadingMore && _hasMoreData && !_isLoading) {
      _fetchBookings(loadMore: true);
    }
  }

  Future<void> _fetchBookings({bool loadMore = false}) async {
    if (loadMore && !_hasMoreData) return;
    if (loadMore) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _bookings = [];
        _currentPage = 1;
        _hasMoreData = true;
      });
    }

    try {
      final statuses = _getStatusesForTab(_selectedTabKey);

      final response = await _bookingService.getBookingHistory(
        page: loadMore ? _currentPage + 1 : 1,
        limit: 10,
        statuses: statuses,
        dateRange: _selectedFilter,
      );

      setState(() {
        if (loadMore) {
          _bookings.addAll(response.data.items);
          _currentPage = response.data.page;
        } else {
          _bookings = response.data.items;
          _currentPage = response.data.page;
        }
        _totalItems = response.data.total;
        _hasMoreData = _bookings.length < _totalItems;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '$e';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  List<String> _getStatusesForTab(String tabKey) {
    switch (tabKey) {
      case 'in_progress':
        return ['in_progress'];
      case 'scheduled':
        return ['scheduled'];
      case 'completed':
        return ['completed'];
      case 'cancelled':
        return ['cancelled'];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('booking_history'.tr())),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterTabs(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildDateRangeDropdown(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? _buildSkeletonList()
                  : _errorMessage != null
                  ? _buildErrorWidget()
                  : _bookings.isEmpty
                  ? _buildEmptyWidget()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _bookings.length + (_hasMoreData ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _bookings.length) {
                          return _buildLoadMoreIndicator();
                        }
                        return _buildBookingCard(_bookings[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 5,
      itemBuilder: (context, index) {
        return SkeletonBookingCard(animation: _shimmerAnimation);
      },
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _fetchBookings(),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    final tabLabel = _tabs
        .firstWhere((t) => t.key == _selectedTabKey)
        .labelKey
        .tr();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'no_bookings_found'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('your_bookings_empty', namedArgs: {'tab': tabLabel}),
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: _isLoadingMore
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _tabs.map((tab) {
          final isSelected = _selectedTabKey == tab.key;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedTabKey = tab.key);
                _fetchBookings();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.gradientGreenStart
                      : Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.gradientGreenStart
                        : AppTheme.greyStart.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  tab.labelKey.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppTheme.greyStart,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateRangeDropdown() {
    return DateRangeDropdown(
      value: _selectedFilter,
      onChanged: (value) {
        setState(() => _selectedFilter = value);
        _fetchBookings();
      },
    );
  }

  Widget _buildBookingCard(BookingHistoryItem booking) {
    final statusConfig = _getStatusConfig(booking.bookingStatus);

    return GestureDetector(
      onTap: () => _navigateToBookingDetail(booking),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.offWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusConfig.bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (booking.bookingStatus == BookingStatus.cancelled)
                        HeroIcon(
                          HeroIcons.xCircle,
                          color: statusConfig.dotColor,
                          size: 14,
                        )
                      else
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusConfig.dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        statusConfig.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusConfig.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${booking.formattedDate} • ${booking.formattedTime}',
                  style: TextStyle(fontSize: 12, color: AppTheme.black),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LocationPickupDropoff(
                    pickupAddress: booking.pickupAddress,
                    dropoffAddress: booking.dropoffAddress,
                    pickupLabel: 'pickup'.tr(),
                    dropoffLabel: 'drop_off'.tr(),
                  ),
                ),
                Column(
                  children: [
                    Container(
                      width: 74,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.offWhite,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.network(
                        width: 74,
                        height: 60,
                        booking.vehicle?.image ?? "",
                        fit: BoxFit.fitWidth,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'details'.tr(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.gradientGreenStart,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right,
                            size: 16,
                            color: AppTheme.gradientGreenStart,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToBookingDetail(BookingHistoryItem booking) {
    final result = Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => bookingScreenForStatus(
          status: booking.status,
          bookingId: booking.id,
          cancelledScreen: () => CancelledRideScreen(
            bookingId: booking.bookingNumber,
            pickupLocation: booking.pickupAddress,
            dropoffLocation: booking.dropoffAddress,
            vehicleType: booking.vehicleClass.className,
            scheduledDate: booking.formattedDate,
            scheduledTime: booking.formattedTime,
            cancellationDate: DateTimeFormatter.formatDateTime(
              booking.updatedAt,
            ),
            cancellationTime: '',
            paymentStatus: booking.paymentStatus,
            totalFare: booking.totalFare,
          ),
        ),
      ),
    );

    // An open booking may have changed while it was on screen.
    if (booking.bookingStatus == BookingStatus.confirmed ||
        booking.bookingStatus == BookingStatus.inProgress) {
      result.then((_) {
        if (mounted) _fetchBookings();
      });
    }
  }

  _StatusConfig _getStatusConfig(BookingStatus status) {
    switch (status) {
      case BookingStatus.inProgress:
        return _StatusConfig(
          label: 'status_in_progress'.tr(),
          bgColor: AppTheme.lightCyan,
          dotColor: AppTheme.gradientGreenStart,
          textColor: AppTheme.gradientGreenStart,
        );
      case BookingStatus.confirmed:
        return _StatusConfig(
          label: 'status_confirmed'.tr(),
          bgColor: const Color(0xFFECFDAF),
          dotColor: Colors.black87,
          textColor: Colors.black87,
        );
      case BookingStatus.completed:
        return _StatusConfig(
          label: 'status_completed'.tr(),
          bgColor: const Color(0xFF9CF6B3),
          dotColor: Colors.black87,
          textColor: Colors.black87,
        );
      case BookingStatus.cancelled:
        return _StatusConfig(
          label: 'status_cancelled'.tr(),
          bgColor: const Color(0xFFFDECEC),
          dotColor: AppTheme.red,
          textColor: AppTheme.red,
        );
    }
  }
}

class BookingModel {
  final BookingStatus status;
  final String date;
  final String time;
  final String pickup;
  final String dropoff;
  final String vehicleType;
  final String vehicleImage;

  BookingModel({
    required this.status,
    required this.date,
    required this.time,
    required this.pickup,
    required this.dropoff,
    required this.vehicleType,
    required this.vehicleImage,
  });

  BookingModel copyWith({
    BookingStatus? status,
    String? date,
    String? time,
    String? pickup,
    String? dropoff,
    String? vehicleType,
    String? vehicleImage,
  }) {
    return BookingModel(
      status: status ?? this.status,
      date: date ?? this.date,
      time: time ?? this.time,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleImage: vehicleImage ?? this.vehicleImage,
    );
  }
}

class _StatusConfig {
  final String label;
  final Color bgColor;
  final Color dotColor;
  final Color textColor;

  _StatusConfig({
    required this.label,
    required this.bgColor,
    required this.dotColor,
    required this.textColor,
  });
}
