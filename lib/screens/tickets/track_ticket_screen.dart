import 'package:customerapp/models/bookings/booking_history.dart';
import 'package:customerapp/models/support_tickets/ticket.dart';
import 'package:customerapp/screens/tickets/all_tickets_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../../utils/app_theme.dart';

class TrackTicketScreen extends StatelessWidget {
  final bool isNavigatingFromAllTickets;
  final BookingHistoryItem booking;
  final SupportTicket ticket;

  const TrackTicketScreen({
    super.key,
    this.isNavigatingFromAllTickets = false,
    required this.ticket,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('track_ticket_title'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTicketHeaderCard(),
              const SizedBox(height: 20),
              Text(
                'booking_summary'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                ),
              ),
              const SizedBox(height: 12),
              _buildBookingSummaryCard(),
              const SizedBox(height: 20),
              _buildTimeline(),
              const SizedBox(height: 32),
              if (!isNavigatingFromAllTickets) ...[
                AppButton(
                  text: 'see_all_tickets'.tr(),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SupportTicketsScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                AppButton.outlined(
                  text: 'back_to_help_center'.tr(),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppTheme.lightCyan,
                  shape: BoxShape.circle,
                ),
                child: const HeroIcon(
                  HeroIcons.ticket,
                  color: AppTheme.gradientGreenStart,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "#${ticket.ticketNumber}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ticket_id'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.greyStart,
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
                  color: const Color(0xFFE4F6FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTheme.gradientGreenStart,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'status_under_review'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.gradientGreenStart,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppTheme.greyStart.withOpacity(0.15), thickness: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'created_on_label'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '22 June, 2026, 09:45 PM',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.greyStart,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'expected_resolution_label'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'within_24_hours'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.greyStart,
                      ),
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

  Widget _buildBookingSummaryCard() {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'booking_summary'.tr(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.black,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.lightCyan,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      ' ${'view_booking'.tr()}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.gradientGreenStart,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_right_outlined,
                      color: AppTheme.gradientGreenStart,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF11A0B3).withOpacity(0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.gradientGreenStart,
                        width: 3,
                      ),
                    ),
                  ),
                  Container(width: 1, height: 30, color: Colors.grey.shade400),
                  const Icon(
                    Icons.location_on,
                    color: AppTheme.gradientGreenStart,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLocationRow(
                      label: 'pickup'.tr(),
                      location: "Heathrow Terminal 5",
                    ),
                    const SizedBox(height: 12),
                    _buildLocationRow(
                      label: 'drop_off'.tr(),
                      location: "Mayfair, London",
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: AppTheme.greyStart.withOpacity(0.15), thickness: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                value: "22 June, 2026",
              ),
              _buildInfoRow(icon: Icons.access_time, value: "02:30 PM"),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: AppTheme.greyStart.withOpacity(0.15), thickness: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightCyan,
                  image: DecorationImage(
                    image: AssetImage('assets/images/driver_avatar.jpg'),
                    fit: BoxFit.cover,
                    alignment: Alignment(0, -0.4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Michael S.",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.black,
                      ),
                    ),
                    const SizedBox(height: 1),
                    const Row(
                      children: [
                        Text('4.9', style: TextStyle(fontSize: 13)),
                        Icon(Icons.star, color: Colors.amber, size: 14),
                      ],
                    ),
                    Text(
                      'executive_chauffeur'.tr(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.greyStart,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppTheme.lightCyan,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone,
                  color: AppTheme.gradientGreenStart,
                  size: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow({required String label, required String location}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.greyStart,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          location,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.black,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({required IconData icon, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.greyStart),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeline() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
        children: [
          _TimelineItem(
            step: 1,
            title: 'ticket_created_step'.tr(),
            subtitle: '22 June 2026, 06:30 PM',
            status: _StepStatus.completed,
          ),
          _TimelineItem(
            step: 2,
            title: 'status_under_review'.tr(),
            subtitle: 'ticket_status_in_progress'.tr(),
            status: _StepStatus.current,
          ),
          _TimelineItem(
            step: 3,
            title: 'issue_resolved_step'.tr(),
            subtitle: 'reminder_30min_before_pickup'.tr(),
            status: _StepStatus.pending,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final int step;
  final String title;
  final String subtitle;
  final _StepStatus status;
  final bool isLast;

  const _TimelineItem({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.status,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: status != _StepStatus.pending
                      ? AppTheme.gradientGreenStart
                      : const Color(0xFFE4F6FA),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$step',
                    style: TextStyle(
                      color:
                          status == _StepStatus.current ||
                              status == _StepStatus.completed
                          ? Colors.white
                          : const Color(0xFF868787),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: status == _StepStatus.completed
                        ? const Color(0xFF11A0B3)
                        : const Color(0xFFE4F6FA),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF20272A),
                          height: 1.2,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF868787),
                        ),
                      ),
                      if (!isLast) const SizedBox(height: 28),
                    ],
                  ),
                ),
                _buildStatusBadge(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    switch (status) {
      case _StepStatus.completed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'ticket_status_completed'.tr(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4CAF50),
            ),
          ),
        );
      case _StepStatus.current:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'current'.tr(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFA000),
            ),
          ),
        );
      case _StepStatus.pending:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'ticket_status_pending'.tr(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9E9E9E),
            ),
          ),
        );
    }
  }
}

enum _StepStatus { completed, current, pending }
