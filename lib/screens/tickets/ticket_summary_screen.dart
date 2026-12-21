import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/models/support_tickets/ticket.dart';
import 'package:customerapp/screens/tickets/all_tickets_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heroicons/heroicons.dart';
import 'dart:ui' as ui;

import 'package:url_launcher/url_launcher.dart';

class TicketSummaryScreen extends StatelessWidget {
  final BookingData booking;
  final SupportTicket ticket;

  const TicketSummaryScreen({
    super.key,
    required this.ticket,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ticket_summary'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              _buildSuccessHeader(),
              const SizedBox(height: 24),
              _buildTicketIdRow(context),
              const SizedBox(height: 24),
              _buildBookingSummaryCard(context),
              const SizedBox(height: 16),
              _buildResponseBanner(),
              const SizedBox(height: 24),
              _buildTimeline(),
              const SizedBox(height: 32),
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
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Column(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Image.asset("assets/icons/success.png", width: 70),
        ),
        const SizedBox(height: 16),
        Text(
          'ticket_submitted_success_title'.tr(),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppTheme.black,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            tr(
              'ticket_created_message_with_id',
              namedArgs: {'ticketId': ticket.ticketNumber},
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppTheme.greyStart,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTicketIdRow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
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
                  ticket.ticketNumber,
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
                    fontSize: 11,
                    color: AppTheme.greyStart,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: ticket.ticketNumber));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('ticket_id_copied'.tr()),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Row(
              children: [
                const Icon(
                  Icons.copy,
                  size: 14,
                  color: AppTheme.gradientGreenStart,
                ),
                const SizedBox(width: 4),
                Text(
                  'copy'.tr(),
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
    );
  }

  Widget _buildBookingSummaryCard(BuildContext context) {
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
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 4,
                  ),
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
                        Icons.chevron_right,
                        color: AppTheme.gradientGreenStart,
                        size: 15,
                      ),
                    ],
                  ),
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
                      location: booking.pickupAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildLocationRow(
                      label: 'drop_off'.tr(),
                      location: booking.dropoffAddress,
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
                value: DateTimeFormatter.formatDate(booking.scheduledDatetime),
              ),
              _buildInfoRow(
                icon: Icons.access_time,
                value: DateTimeFormatter.formatTime(booking.scheduledDatetime),
              ),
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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightCyan,
                  image: DecorationImage(
                    image: NetworkImage(booking.driver?.profileImage ?? ""),
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  booking.driver?.firstName ?? "",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.black,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () =>
                    _callDriver(context, booking.driver?.phoneNumber ?? ""),
                child: Container(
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _callDriver(BuildContext context, String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('phone_not_available'.tr()),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone.trim());

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {
      // fall through to clipboard fallback
    }

    // Fallback: copy the phone to clipboard
    await Clipboard.setData(ClipboardData(text: phone.trim()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('phone_copied', namedArgs: {'phone': phone.trim()})),
        duration: const Duration(seconds: 2),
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
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.black,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponseBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1FDFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF11A0B3).withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.access_time_rounded,
            size: 20,
            color: AppTheme.gradientGreenStart,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'expected_response_24h'.tr(),
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'cancel_charges_note'.tr(),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
            subtitle: DateTimeFormatter.formatDateTime(ticket.createdAt),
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
  final String? subtitle;
  final _StepStatus status;
  final bool isLast;

  const _TimelineItem({
    required this.step,
    required this.title,
    this.subtitle,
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
                      fontWeight: FontWeight.w600,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      if (subtitle != null)
                        Text(
                          subtitle!,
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
