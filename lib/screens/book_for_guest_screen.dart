import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/models/bookings/guest_info.dart';
import 'package:customerapp/models/country_code_item.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/select_vehicle/select_vehicle_merged_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/saudi_phone_formatter.dart';
import 'package:customerapp/widgets/country_code_dropdown.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookForGuestScreen extends StatefulWidget {
  const BookForGuestScreen({super.key});

  @override
  State<BookForGuestScreen> createState() => _BookForGuestScreenState();
}

class _BookForGuestScreenState extends State<BookForGuestScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isFormValid = false;
  bool _isPhoneValid = false;

  String _countryCode = '+966';
  late CountryCodeItem selectedCountry;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_validateForm);
    _phoneController.addListener(_onPhoneChanged);
    _emailController.addListener(_validateForm);
    selectedCountry = countryItems.firstWhere((e) => e.countryCode == "SA");
    _onPhoneChanged();
  }

  void _onPhoneChanged() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final rules = PhoneRules.rulesForCountry(selectedCountry);

    setState(() {
      _isPhoneValid =
          digits.length >= rules.minLength && digits.length <= rules.maxLength;
    });
    _validateForm();
  }

  void _validateForm() {
    final email = _emailController.text.trim();
    final isEmailValid = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(email);

    setState(() {
      _isFormValid =
          _nameController.text.trim().isNotEmpty &&
          _isPhoneValid &&
          email.isNotEmpty &&
          isEmailValid;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('book_for_guest'.tr())),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildHeroBanner(),
                    const SizedBox(height: 24),
                    _buildFieldLabel('guest_name'.tr()),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _nameController,
                      hintText: 'enter_guest_full_name'.tr(),
                    ),
                    const SizedBox(height: 20),
                    _buildFieldLabel('phone_number'.tr()),
                    const SizedBox(height: 8),
                    _buildPhoneField(),
                    const SizedBox(height: 20),
                    _buildFieldLabel('email_address'.tr()),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'enter_guest_email'.tr(),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    _buildInfoBox(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildConfirmButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 160,
      width: double.maxFinite,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/images/book-for-guest.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.center,
            colors: [
              Colors.black.withOpacity(0.6),
              Colors.black.withOpacity(0.3),
              Colors.black.withOpacity(0.1),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'guest_details'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'guest_contact_note'.tr(),
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF20272A),
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: const Color(0xFF868787).withOpacity(0.5),
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    final rules = PhoneRules.rulesForCountry(selectedCountry);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CountryCodeDropdown(
            value: selectedCountry,
            onChanged: (country) {
              final newRules = PhoneRules.rulesForCountry(country);

              final raw = _phoneController.text.replaceAll(RegExp(r'\D'), '');

              final trimmed = raw.length > newRules.maxLength
                  ? raw.substring(0, newRules.maxLength)
                  : raw;

              setState(() {
                selectedCountry = country;
                _countryCode = "+${country.phoneCode}";
                _phoneController.value = TextEditingValue(
                  text: trimmed,
                  selection: TextSelection.collapsed(offset: trimmed.length),
                );

                _isPhoneValid =
                    trimmed.length >= newRules.minLength &&
                    trimmed.length <= newRules.maxLength;
              });

              _validateForm();
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: ValueKey(selectedCountry.countryCode),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                PhoneNumberFormatter(
                  maxLength: rules.maxLength,
                  groupPositions: rules.groupPositions,
                ),
              ],
              style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
              decoration: InputDecoration(
                hintText: 'enter_guest_phone'.tr(),
                hintStyle: TextStyle(
                  color: const Color(0xFF868787).withOpacity(0.5),
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EEEB),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: const Icon(
              Icons.info_outline,
              color: Colors.black87,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'guest_share_info_note'.tr(),
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: AppButton(
        text: 'confirm_schedule'.tr(),
        icon: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
        onPressed: _isFormValid ? _onConfirm : null,
      ),
    );
  }

  void _onConfirm() {
    final provider = Provider.of<BookingProvider>(context, listen: false);

    final guestInfo = GuestInfo(
      name: _nameController.text.trim(),
      phoneNumber: '$_countryCode${_phoneController.text.replaceAll('-', '')}',
      email: _emailController.text.trim(),
    );

    provider.setGuestInfo(guestInfo, true);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (builder) => const SelectVehicleMergedScreen(),
      ),
    );
  }
}
