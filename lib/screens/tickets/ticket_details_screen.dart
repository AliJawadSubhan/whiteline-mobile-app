import 'package:customerapp/models/support_tickets/ticket.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_theme.dart';
import 'dart:ui' as ui;

class SupportDetailsScreen extends StatefulWidget {
  final SupportTicket ticket;

  const SupportDetailsScreen({super.key, required this.ticket});

  @override
  State<SupportDetailsScreen> createState() => _SupportDetailsScreenState();
}

class _SupportDetailsScreenState extends State<SupportDetailsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _copyTicketId() {
    Clipboard.setData(ClipboardData(text: widget.ticket.ticketNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ticket_id_copied'.tr()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final bool isResolved =
        ticket.status == 'resolved' || ticket.status == 'closed';

    return AppScaffold(
      appBar: AppBar(title: Text('ticket_details_title'.tr())),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildTicketInfoCard(ticket, isResolved),
                      const SizedBox(height: 20),
                      _buildTimelineCard(ticket, isResolved),
                      const SizedBox(height: 24),
                      if (!isResolved) _buildBottomNote(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketInfoCard(SupportTicket ticket, bool isResolved) {
    final statusColor = isResolved
        ? AppTheme.greenAccent
        : AppTheme.orangeAccent;
    final statusBgColor = isResolved
        ? AppTheme.greenLight
        : AppTheme.orangeLight;
    final statusLabel = isResolved
        ? 'status_resolved'.tr()
        : 'status_under_review'.tr();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusBgColor,
                  shape: BoxShape.circle,
                ),
                child: HeroIcon(HeroIcons.ticket, color: statusColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        ticket.ticketNumber,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _copyTicketId,
                      child: Icon(
                        Icons.copy_outlined,
                        color: AppTheme.greyStart,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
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
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'user_complaint_label'.tr(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            ticket.description,
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.greyStart,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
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
    );
  }

  Widget _buildTimelineCard(SupportTicket ticket, bool isResolved) {
    final List<Map<String, dynamic>> steps = [
      {
        'title': 'ticket_created_step'.tr(),
        'timestamp': '${ticket.formattedDate} ${ticket.formattedTime}',
        'status': _TimelineStepStatus.completed,
      },
      {
        'title': 'assigned_to_agent_step'.tr(),
        'timestamp': '${ticket.formattedDate} ${ticket.formattedTime}',
        'status': _TimelineStepStatus.completed,
      },
      {
        'title': 'currently_under_review_step'.tr(),
        'timestamp': isResolved
            ? 'ticket_status_completed'.tr()
            : 'ticket_status_in_progress'.tr(),
        'status': isResolved
            ? _TimelineStepStatus.completed
            : _TimelineStepStatus.current,
      },
      {
        'title': 'issue_resolved_step'.tr(),
        'timestamp': isResolved
            ? (ticket.resolvedAt != null
                  ? '${_formatDate(ticket.resolvedAt!)}'
                  : 'ticket_status_completed'.tr())
            : 'ticket_status_pending'.tr(),
        'status': isResolved
            ? _TimelineStepStatus.completed
            : _TimelineStepStatus.pending,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          return _TimelineStep(
            stepNumber: index + 1,
            title: steps[index]['title'],
            timestamp: steps[index]['timestamp'],
            status: steps[index]['status'],
            isLast: index == steps.length - 1,
          );
        }),
      ),
    );
  }

  Widget _buildBottomNote() {
    return Text(
      'ticket_under_review_note'.tr(),
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
        height: 1.5,
      ),
    );
  }

  String _formatDate(DateTime date) {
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
    final localTime = date.toLocal();
    final month = months[localTime.month - 1];
    final day = localTime.day;
    final year = localTime.year;
    return '$month $day, $year';
  }
}

enum _TimelineStepStatus { completed, current, pending }

class _TimelineStep extends StatelessWidget {
  final int stepNumber;
  final String title;
  final String timestamp;
  final _TimelineStepStatus status;
  final bool isLast;

  const _TimelineStep({
    required this.stepNumber,
    required this.title,
    required this.timestamp,
    required this.status,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = status == _TimelineStepStatus.completed;
    final bool isCurrent = status == _TimelineStepStatus.current;
    final bool isPending = status == _TimelineStepStatus.pending;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted || isCurrent
                      ? AppTheme.gradientGreenStart
                      : const Color(0xFFE4E4E4),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$stepNumber',
                    style: TextStyle(
                      color: isCompleted || isCurrent
                          ? Colors.white
                          : AppTheme.greyStart,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted || isCurrent
                        ? const Color(0xFF11A0B3)
                        : const Color(0xFFE4F6FA),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isPending ? AppTheme.greyStart : AppTheme.black,
                  ),
                ),
                if (!isLast) const SizedBox(height: 28),
                if (isLast) const SizedBox(height: 4),
              ],
            ),
          ),
          Text(
            timestamp,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isCurrent || isCompleted
                  ? AppTheme.gradientGreenStart
                  : AppTheme.greyStart,
            ),
          ),
        ],
      ),
    );
  }
}
