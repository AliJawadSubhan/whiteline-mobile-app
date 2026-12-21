import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/models/country_code_item.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/auth/verify_phone_bottom_sheet.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/helper_functions.dart';
import 'package:customerapp/utils/saudi_phone_formatter.dart';
import 'package:customerapp/widgets/country_code_dropdown.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  /// True only if the phone was already saved (verified) before this screen.
  /// Drives which phone UI to show.
  bool _isPhoneVerified = false;

  /// Name + email already came from the sign-in provider (e.g. Sign in with
  /// Apple). App Store guideline 4.0 forbids asking for them again, so the
  /// screen only asks for the phone number in that case.
  bool _hasProviderDetails = false;

  /// E.164 form of the entered phone (used for OTP flow).
  String _e164Phone = '';

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();

  final AuthService _authService = AuthService();

  late CountryCodeItem _selectedCountry;

  @override
  void initState() {
    super.initState();

    _selectedCountry = countryItems.firstWhere((e) => e.countryCode == 'SA');

    final prefs = PrefsManager();
    _nameController.text = prefs.getUserName();
    _emailController.text = prefs.getUserEmail();
    _hasProviderDetails =
        _nameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty;

    final savedPhone = prefs.getUserPhone();
    if (savedPhone.isNotEmpty) {
      _phoneController.text = HelperFunctions.formatPhoneNumber(savedPhone);
      _isPhoneVerified = true;
      _e164Phone = savedPhone;
    }
  }

  // ---------------------------------------------------------------------------
  // Continue
  // ---------------------------------------------------------------------------
  Future<void> _onContinue() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // If a phone was typed and not verified → must verify OTP first.
    final typedDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (!_isPhoneVerified && typedDigits.isNotEmpty) {
      final verified = await _openVerifyPhoneBottomSheet();
      if (!mounted) return;
      if (verified == null) return; // user cancelled → stay on screen
      // Once verified, fall through to profile completion.
    }

    await _submitProfile();
  }

  Future<String?> _openVerifyPhoneBottomSheet() async {
    final rules = PhoneRules.rulesForCountry(_selectedCountry);
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < rules.minLength || digits.length > rules.maxLength) {
      setState(() => _errorMessage = 'error_invalid_phone'.tr());
      return null;
    }

    final e164 = '+${_selectedCountry.phoneCode}$digits';
    final display = '+${_selectedCountry.phoneCode}-$digits';

    final result = await VerifyPhoneBottomSheet.show(
      context,
      e164Phone: e164,
      displayPhone: display,
    );

    if (result != null) {
      setState(() {
        _e164Phone = e164;
        _phoneController.text = display;
        _isPhoneVerified = true;
      });
    }
    return result;
  }

  Future<void> _submitProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await _authService.completeProfile(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (success) {
        final prefs = PrefsManager();
        await prefs.saveString(
          PrefsManager.userNameKey,
          _nameController.text.trim(),
        );
        await prefs.saveString(
          PrefsManager.userEmailKey,
          _emailController.text.trim(),
        );
        await prefs.saveInt(PrefsManager.isProfileCompletedKey, 1);

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() {
          _errorMessage = 'error_complete_profile_failed'.tr();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _handleError(e);
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Error handling (unchanged)
  // ---------------------------------------------------------------------------
  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response?.statusCode == 400) {
        final data = error.response?.data;
        if (data is Map && data.containsKey('message')) {
          return data['message'];
        }
        return 'error_invalid_data'.tr();
      }
      if (error.response?.statusCode == 401) {
        return 'error_session_expired'.tr();
      }
      if (error.response?.statusCode == 500) {
        return 'error_server'.tr();
      }
      if (error.error?.toString().contains('timeout') ?? false) {
        return 'error_connection_timeout'.tr();
      }
      return error.message ?? 'error_something_wrong'.tr();
    }
    return 'error_something_wrong'.tr();
  }

  // ---------------------------------------------------------------------------
  // Validators (unchanged)
  // ---------------------------------------------------------------------------
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'error_enter_full_name'.tr();
    }
    if (value.trim().length < 3) return 'error_name_min_length'.tr();
    if (value.trim().length > 20) return 'error_name_max_length'.tr();
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'error_enter_email'.tr();
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'error_invalid_email'.tr();
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'complete_your_profile'.tr(),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.black,
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hasProviderDetails
                        ? 'add_phone_for_driver_note'.tr()
                        : 'error_enter_details'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.greyStart,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (!_hasProviderDetails) ...[
                    _buildFieldLabel('full_name'.tr()),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _nameController,
                      hintText: 'hint_full_name_example'.tr(),
                      focusNode: _nameFocusNode,
                      validator: _validateName,
                      textInputType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 16),

                    _buildFieldLabel('email'.tr()),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'hint_email_example'.tr(),
                      focusNode: _emailFocusNode,
                      validator: _validateEmail,
                      textInputType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                  ],

                  _buildFieldLabel('phone_number'.tr()),
                  const SizedBox(height: 6),
                  _isPhoneVerified
                      ? _buildVerifiedPhoneField()
                      : _buildEditablePhoneField(),
                  const SizedBox(height: 16),

                  const Spacer(),
                  if (_errorMessage != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppTheme.redText,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: AppTheme.redText,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  AppButton(
                    text: 'continue_btn'.tr(),
                    isLoading: _isLoading,
                    onPressed: _onContinue,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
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
    FocusNode? focusNode,
    String? Function(String?)? validator,
    TextInputType textInputType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      keyboardType: textInputType,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
      decoration: InputDecoration(hintText: hintText),
    );
  }

  // ---------------------------------------------------------------------------
  // Verified phone → current read-only field with "Change" (goes to login)
  // ---------------------------------------------------------------------------
  Widget _buildVerifiedPhoneField() {
    final isArabic = context.locale.languageCode == 'ar';

    return TextField(
      controller: _phoneController,
      focusNode: _phoneFocusNode,
      readOnly: true,
      textAlign: isArabic ? TextAlign.right : TextAlign.left,
      textDirection: ui.TextDirection.ltr,
      style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
      decoration: InputDecoration(
        hintText: 'hint_phone_optional'.tr(),
        suffixIcon: TextButton(
          onPressed: () async {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (builder) => const LoginScreen()),
              (route) => false,
            );
          },
          child: Text(
            'change'.tr(),
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Not verified → country dropdown + 10-digit formatter
  // ---------------------------------------------------------------------------
  Widget _buildEditablePhoneField() {
    final rules = PhoneRules.rulesForCountry(_selectedCountry);

    return Row(
      children: [
        CountryCodeDropdown(
          value: _selectedCountry,
          onChanged: (country) {
            setState(() {
              _selectedCountry = country;
              final raw = _phoneController.text.replaceAll(RegExp(r'\D'), '');
              final newRules = PhoneRules.rulesForCountry(country);
              final trimmed = raw.length > newRules.maxLength
                  ? raw.substring(0, newRules.maxLength)
                  : raw;
              _phoneController.text = trimmed;
              _phoneController.selection = TextSelection.collapsed(
                offset: trimmed.length,
              );
            });
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _phoneController,
            focusNode: _phoneFocusNode,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              PhoneNumberFormatter(
                maxLength: rules.maxLength,
                groupPositions: rules.groupPositions,
              ),
            ],
            style: const TextStyle(color: Color(0xFF20272A), fontSize: 15),
            decoration: InputDecoration(hintText: 'hint_phone_optional'.tr()),
          ),
        ),
      ],
    );
  }
}
