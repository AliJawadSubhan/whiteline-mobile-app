import 'package:customerapp/core/api/api_service.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/app_theme.dart';
import 'dart:ui' as ui;

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;

  String _supportPhone = '';
  String _whatsappNumber = '';
  String _supportEmail = '';
  String _officeAddress = '';

  String _conciergeHours = '24/7';
  String _conciergeNote = 'Available around the clock';
  String _officeHours = 'Sat–Thu 9:30 AM – 5:30 PM';
  String _officeNote = 'Closed on public holidays';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getContactInfo(),
        _apiService.getBusinessHours(),
      ]);

      final contactData = results[0];
      final hoursData = results[1];

      if (mounted) {
        setState(() {
          _supportPhone = contactData['support_phone'] ?? _supportPhone;
          _whatsappNumber = contactData['whatsapp_number'] ?? _whatsappNumber;
          _supportEmail = contactData['support_email'] ?? _supportEmail;
          _officeAddress = contactData['office_address'] ?? _officeAddress;

          if (hoursData.containsKey('concierge')) {
            final concierge = hoursData['concierge'];
            _conciergeHours = concierge['hours'] ?? _conciergeHours;
            _conciergeNote = concierge['note'] ?? _conciergeNote;
          }

          // Office hours were previously hardcoded only; prefer the
          // backend value so admins can change them without an app release.
          final office = hoursData['office'] ?? hoursData['administrative'];
          if (office is Map) {
            _officeHours = office['hours'] ?? _officeHours;
            _officeNote = office['note'] ?? _officeNote;
          }

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = _handleError(e);
        });
      }
    }
  }

  String _handleError(dynamic error) {
    if (error is String) return error;
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'error_failed_load_contact'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('contact_us'.tr())),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 22),
              Text(
                'here_to_help'.tr(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.black,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'concierge_247_note'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: AppTheme.greyStart.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 28),
              _buildContactList(context),
              const SizedBox(height: 24),
              _buildWorkingHoursCard(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactList(BuildContext context) {
    return Column(
      children: [
        _buildContactItem(
          context,
          iconAsset: "assets/icons/support.png",
          label: 'call_support'.tr(),
          value: _supportPhone,
          onTap: () => _launchDialer(_supportPhone),
          forceLTR: true,
        ),
        _buildContactItem(
          context,
          iconAsset: "assets/icons/whatsapp.png",
          label: 'chat_on_whatsapp'.tr(),
          value: _whatsappNumber,
          onTap: () => _launchWhatsApp(_whatsappNumber),
          forceLTR: true,
        ),
        const SizedBox(height: 4),
        _buildContactItem(
          context,
          icon: Icons.email_outlined,
          label: 'email_us'.tr(),
          value: _supportEmail,
          onTap: () => _launchEmail(_supportEmail),
        ),
        _buildContactItem(
          context,
          icon: Icons.location_on_outlined,
          label: 'address'.tr(),
          value: _officeAddress,
          onTap: () => _launchMaps(_officeAddress),
        ),
      ],
    );
  }

  Widget _buildContactItem(
    BuildContext context, {
    IconData? icon,
    String? iconAsset,
    bool forceLTR = false,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            icon != null
                ? SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(icon, size: 18, color: AppTheme.greyStart),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Image.asset(
                      iconAsset!,
                      width: 16,
                      color: AppTheme.greyStart,
                    ),
                  ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: AppTheme.greyEnd),
                  ),
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: forceLTR
                        ? ui.TextDirection.ltr
                        : Directionality.of(context),
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.black,
                        height: 1.4,
                      ),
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

  Widget _buildWorkingHoursCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Image.asset('assets/images/logo.png', color: Colors.white),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.access_time,
                          size: 18,
                          color: AppTheme.greyStart,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'working_hours'.tr(),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildHoursRow(
                  title: 'concierge_desk'.tr(),
                  hours: 'available_247'.tr(),
                ),
                const SizedBox(height: 6),
                _buildHoursRow(
                  title: 'administrative_office'.tr(),
                  hours: _officeHours,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoursRow({required String title, required String hours}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            hours,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Launcher helpers ----------

  Future<void> _launchDialer(String phone) async {
    if (phone.isEmpty) return;
    final Uri uri = Uri(scheme: 'tel', path: phone);
    await _tryLaunch(uri, 'Could not open dialer');
  }

  Future<void> _launchWhatsApp(String phone) async {
    if (phone.isEmpty) return;
    // Strip any non-digit / plus characters
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri uri = Uri.parse('https://wa.me/$cleaned');
    await _tryLaunch(uri, 'Could not open WhatsApp');
  }

  Future<void> _launchEmail(String email) async {
    if (email.isEmpty) return;
    final Uri uri = Uri(scheme: 'mailto', path: email);
    await _tryLaunch(uri, 'Could not open email app');
  }

  Future<void> _launchMaps(String address) async {
    if (address.isEmpty) return;
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    await _tryLaunch(uri, 'Could not open maps');
  }

  Future<void> _tryLaunch(Uri uri, String errorMessage) async {
    try {
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        // Fall back to launching without canLaunch check (some platforms behave oddly)
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}
