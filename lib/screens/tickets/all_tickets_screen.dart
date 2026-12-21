import 'package:customerapp/core/api/support_service.dart';
import 'package:customerapp/models/support_tickets/ticket.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/tickets/ticket_details_screen.dart';
import 'package:customerapp/widgets/date_range_dropdown.dart';
import 'package:customerapp/widgets/skeleton_loading.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_theme.dart';
import 'dart:ui' as ui;

class SupportTicketsScreen extends StatefulWidget {
  const SupportTicketsScreen({super.key});

  @override
  State<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<SupportTicketsScreen>
    with SingleTickerProviderStateMixin {
  final SupportService _supportService = SupportService();

  /// Internal filter key — never displayed.
  String _selectedFilterKey = 'all';
  DateRangeFilter _selectedDateFilter = DateRangeFilter.allTime;

  List<SupportTicket> _tickets = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalItems = 0;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;

  final ScrollController _scrollController = ScrollController();
  late AnimationController _shimmerAnimationController;
  late Animation<double> _shimmerAnimation;

  /// key = internal; labelKey = translation key
  final List<({String key, String labelKey})> _filters = const [
    (key: 'all', labelKey: 'ticket_filter_all'),
    (key: 'under_review', labelKey: 'ticket_filter_under_review'),
    (key: 'resolved', labelKey: 'ticket_filter_resolved'),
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

    _fetchTickets();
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
      _fetchTickets(loadMore: true);
    }
  }

  Future<void> _fetchTickets({bool loadMore = false}) async {
    if (loadMore && !_hasMoreData) return;
    if (loadMore) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _tickets = [];
        _currentPage = 1;
        _hasMoreData = true;
      });
    }

    try {
      final status = _getStatusForFilter(_selectedFilterKey);
      final response = await _supportService.getTickets(
        page: loadMore ? _currentPage + 1 : 1,
        limit: 10,
        status: status,
        dateFilter: _selectedDateFilter,
      );

      setState(() {
        if (loadMore) {
          _tickets.addAll(response.data.items);
          _currentPage = response.data.page;
        } else {
          _tickets = response.data.items;
          _currentPage = response.data.page;
        }
        _totalItems = response.data.total;
        _hasMoreData = _tickets.length < _totalItems;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = '${'error_failed_load_tickets'.tr()}$e';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  String? _getStatusForFilter(String filterKey) {
    switch (filterKey) {
      case 'under_review':
        return 'open';
      case 'resolved':
        return 'resolved';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('support_tickets_title'.tr())),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterChips(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildDateRangeDropdown(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _errorMessage != null
                  ? _buildErrorWidget()
                  : _isLoading
                  ? _buildSkeletonList()
                  : _tickets.isEmpty
                  ? _buildEmptyWidget()
                  : ListView.separated(
                      controller: _scrollController,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _tickets.length + (_hasMoreData ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _tickets.length) {
                          return _buildLoadMoreIndicator();
                        }
                        return _buildTicketCard(_tickets[index]);
                      },
                    ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: 3,
      itemBuilder: (context, index) {
        return SkeletonTicketCard(animation: _shimmerAnimation);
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
              onPressed: () => _fetchTickets(),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HeroIcon(HeroIcons.ticket, color: Colors.grey.shade400, size: 64),
          const SizedBox(height: 16),
          Text(
            'no_tickets_found'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'tickets_empty_message'.tr(),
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

  Widget _buildDateRangeDropdown() {
    return DateRangeDropdown(
      value: _selectedDateFilter,
      onChanged: (value) {
        setState(() => _selectedDateFilter = value);
        _fetchTickets();
      },
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: _filters.map((filter) {
          final isSelected = _selectedFilterKey == filter.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedFilterKey = filter.key);
                _fetchTickets();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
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
                  filter.labelKey.tr(),
                  style: TextStyle(
                    fontSize: 13,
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

  Widget _buildTicketCard(SupportTicket ticket) {
    final bool isResolved =
        ticket.status == 'resolved' || ticket.status == 'closed';
    final statusColor = isResolved
        ? AppTheme.greenAccent
        : AppTheme.orangeAccent;
    final statusBgColor = isResolved
        ? AppTheme.greenLight
        : AppTheme.orangeLight;
    final statusLabel = isResolved
        ? 'status_resolved'.tr()
        : 'status_under_review'.tr();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (builder) => SupportDetailsScreen(ticket: ticket),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: statusColor,
        ),
        child: Container(
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: HeroIcon(
                        HeroIcons.ticket,
                        color: statusColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ticket.ticketNumber,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppTheme.greyStart,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Divider(
                  color: AppTheme.greyStart.withOpacity(0.1),
                  thickness: 1,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: AppTheme.greyStart,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ticket.formattedDate,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                ticket.dayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.greyStart,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time_outlined,
                            size: 18,
                            color: AppTheme.greyStart,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Directionality(
                                textDirection: ui.TextDirection.ltr,
                                child: Text(
                                  ticket.formattedTime,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              Text(
                                ticket.timeOfDay,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.greyStart,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
