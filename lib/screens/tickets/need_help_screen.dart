import 'package:customerapp/core/api/support_service.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/tickets/ticket_summary_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../utils/app_theme.dart';

class NeedHelpScreen extends StatefulWidget {
  final BookingData booking;

  const NeedHelpScreen({super.key, required this.booking});

  @override
  State<NeedHelpScreen> createState() => _NeedHelpScreenState();
}

class _NeedHelpScreenState extends State<NeedHelpScreen> {
  final SupportService _supportService = SupportService();
  final TextEditingController _issueController = TextEditingController();
  final int _maxChars = 500;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _issueController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _issueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('need_help_title'.tr())),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 8,
                        bottom: 20,
                        right: 19,
                      ),
                      child: Text(
                        'need_help_subtitle'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                    _buildBookingCard(),
                    const SizedBox(height: 20),
                    Text(
                      'issue_description'.tr(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildIssueTextField(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: AppButton(
                text: _isSubmitting ? 'submitting'.tr() : 'submit_request'.tr(),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_forward, size: 18),
                onPressed:
                    (_isSubmitting || _issueController.text.trim().isEmpty)
                    ? null
                    : _submitRequest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: Image.asset("assets/images/logo.png", color: Colors.white),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      'booking_id'.tr(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.greyStart,
                      ),
                    ),
                  ),
                  Text(
                    widget.booking.bookingNumber,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(Icons.person_outline, size: 18),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'driver'.tr(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.greyStart,
                          ),
                        ),
                        Text(
                          widget.booking.driver?.firstName ??
                              'not_assigned'.tr(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                color: AppTheme.greyStart.withOpacity(0.15),
                thickness: 1,
              ),
              const SizedBox(height: 12),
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
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.grey.shade400,
                      ),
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
                          location: widget.booking.pickupAddress,
                        ),
                        const SizedBox(height: 12),
                        _buildLocationRow(
                          label: 'drop_off'.tr(),
                          location: widget.booking.dropoffAddress,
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

  Widget _buildIssueTextField() {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.greyStart.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _issueController,
        maxLines: 6,
        maxLength: _maxChars,
        textAlignVertical: TextAlignVertical.top,
        enabled: !_isSubmitting,
        decoration: InputDecoration(
          fillColor: Colors.white,
          hintText: 'hint_describe_issue'.tr(),
          hintStyle: TextStyle(
            color: AppTheme.greyStart.withOpacity(0.5),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        style: const TextStyle(
          fontSize: 14,
          color: AppTheme.black,
          height: 1.5,
        ),
      ),
    );
  }

  void _submitRequest() async {
    final description = _issueController.text.trim();
    if (description.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final subject = description.length > 60
          ? '${description.substring(0, 60)}...'
          : description;

      final ticket = await _supportService.createTicket(
        bookingId: widget.booking.id,
        subject: subject,
        description: description,
        category: 'driver',
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TicketSummaryScreen(ticket: ticket, booking: widget.booking),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr('error_failed_submit_ticket_with', namedArgs: {'error': '$e'}),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
