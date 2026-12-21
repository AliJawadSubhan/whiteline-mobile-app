import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/social_auth.dart';
import 'package:customerapp/models/country_code_item.dart';
import 'package:customerapp/screens/auth/complete_your_profile_screen.dart';
import 'package:customerapp/screens/auth/otp_verification_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/settings/webview_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/saudi_phone_formatter.dart';
import 'package:customerapp/widgets/country_code_dropdown.dart';
import 'package:customerapp/widgets/tappable_terms_text.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isChecked = true;
  bool _isPhoneValid = false;
  String _countryCode = '+966';
  late CountryCodeItem selectedCountry;

  final AuthService _authService = AuthService();
  bool _isSsoLoading = false;

  OverlayEntry? _loaderOverlay;

  void _showLoader() {
    if (_loaderOverlay != null) return; // already showing
    _loaderOverlay = OverlayEntry(
      builder: (context) => const _FullScreenLoader(),
    );
    Overlay.of(context, rootOverlay: true).insert(_loaderOverlay!);
  }

  void _hideLoader() {
    _loaderOverlay?.remove();
    _loaderOverlay = null;
  }

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);
    selectedCountry = countryItems.firstWhere((e) => e.countryCode == "SA");
  }

  @override
  void dispose() {
    _hideLoader();
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    super.dispose();
  }

  void _onPhoneChanged() {
    final text = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
    final rules = PhoneRules.rulesForCountry(selectedCountry);
    setState(() {
      _isPhoneValid =
          text.length >= rules.minLength && text.length <= rules.maxLength;
    });
  }

  void _onContinue() {
    if (_isPhoneValid && _isChecked) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (builder) => OtpVerificationScreen(
            phoneNumber: _countryCode == "+966"
                ? "$_countryCode-${_phoneController.text}"
                : "$_countryCode${_phoneController.text}",
          ),
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSsoLoading = true);
    _showLoader();
    try {
      final idToken = await SocialAuth.instance.signInWithGoogle();
      if (idToken == null) return;
      await _processSso(provider: 'google', token: idToken);
    } finally {
      _hideLoader();
      if (mounted) setState(() => _isSsoLoading = false);
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _isSsoLoading = true);
    _showLoader();
    try {
      final apple = await SocialAuth.instance.signInWithAppleWithNonce();
      if (apple == null) return;
      final fullName = [
        apple.givenName,
        apple.familyName,
      ].where((p) => p != null && p.trim().isNotEmpty).join(' ').trim();
      await _processSso(
        provider: 'apple',
        token: apple.identityToken,
        fullName: fullName.isEmpty ? null : fullName,
        email: apple.email,
      );
    } finally {
      _hideLoader();
      if (mounted) setState(() => _isSsoLoading = false);
    }
  }

  Future<void> _processSso({
    required String provider,
    required String token,
    String? fullName,
    String? email,
  }) async {
    try {
      final result = await _authService.ssoLogin(
        provider: provider,
        token: token,
        fullName: fullName,
        email: email,
      );
      try {
        final currentLang = context.locale.languageCode; // 'en' or 'ar'
        await _authService.updatePreferredLanguage(currentLang);
      } catch (e) {
        debugPrint('Failed to sync preferred language: $e');
      }

      if (!mounted) return;

      if (result.isProfileCompleted == 1) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const CompleteProfileScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_ssoError(e))));
    }
  }

  String _ssoError(dynamic e) {
    if (e is ApiMessageException) return e.message;
    if (e is DioException) {
      if (e.response?.statusCode == 400) {
        return 'error_sso_failed'.tr();
      }
      return e.message ?? 'error_something_wrong'.tr();
    }
    return 'error_something_wrong'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/login_bg.png',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.5),
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.0, 0.3, 0.6],
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/logo.png',
                              color: Colors.white,
                              width: 25,
                              height: 25,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'app_name'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'welcome'.tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          'login_book_luxury_ease'.tr(),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 30),
                              Text(
                                'phone_number'.tr(),
                                style: const TextStyle(
                                  color: Color(0xFF20272A),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  CountryCodeDropdown(
                                    value: selectedCountry,
                                    onChanged: (country) {
                                      setState(() {
                                        selectedCountry = country;
                                        _countryCode = "+${country.phoneCode}";

                                        final raw = _phoneController.text
                                            .replaceAll(RegExp(r'\D'), '');
                                        final rules =
                                            PhoneRules.rulesForCountry(country);
                                        final trimmed =
                                            raw.length > rules.maxLength
                                            ? raw.substring(0, rules.maxLength)
                                            : raw;

                                        _phoneController.text = trimmed;
                                        _phoneController.selection =
                                            TextSelection.collapsed(
                                              offset: trimmed.length,
                                            );

                                        _isPhoneValid =
                                            trimmed.length >= rules.minLength;
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: TextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        PhoneNumberFormatter(
                                          maxLength: PhoneRules.rulesForCountry(
                                            selectedCountry,
                                          ).maxLength,
                                          groupPositions:
                                              PhoneRules.rulesForCountry(
                                                selectedCountry,
                                              ).groupPositions,
                                        ),
                                      ],
                                      style: const TextStyle(
                                        color: Color(0xFF20272A),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'enter_phone_number'.tr(),
                                        hintStyle: TextStyle(
                                          color: const Color(
                                            0xFF868787,
                                          ).withOpacity(0.5),
                                          fontSize: 14,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 14,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFE4F6FA),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFE4F6FA),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppTheme.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _isChecked = !_isChecked;
                                      });
                                    },
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: _isChecked
                                            ? AppTheme.primary
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: _isChecked
                                              ? AppTheme.primary
                                              : const Color(0xFFE4F6FA),
                                          width: 2,
                                        ),
                                      ),
                                      child: _isChecked
                                          ? const Icon(
                                              Icons.check,
                                              size: 14,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TappableTermsText(
                                      onTermsTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => WebViewScreen(
                                              url:
                                                  'https://whitelineglobal.com/terms',
                                              title: 'terms_and_conditions'
                                                  .tr(),
                                            ),
                                          ),
                                        );
                                      },
                                      onPrivacyTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => WebViewScreen(
                                              url:
                                                  'https://whitelineglobal.com/privacy',
                                              title: 'privacy_policy'.tr(),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const SizedBox(height: 10),
                              AppButton(
                                text: 'continue_with_phone'.tr(),
                                onPressed: (_isPhoneValid && _isChecked)
                                    ? _onContinue
                                    : null,
                              ),
                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  const Expanded(
                                    child: Divider(
                                      color: Colors.black12,
                                      thickness: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: Text(
                                      'or'.tr(),
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Divider(
                                      color: Colors.black12,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              _SocialButton(
                                icon: 'assets/icons/google.png',
                                text: 'continue_with_google'.tr(),
                                onPressed: _isSsoLoading
                                    ? null
                                    : _handleGoogleSignIn,
                              ),
                              const SizedBox(height: 12),

                              if (Theme.of(context).platform ==
                                  TargetPlatform.iOS)
                                _SocialButton(
                                  icon: 'assets/icons/apple.png',
                                  text: 'continue_with_apple'.tr(),
                                  onPressed: _isSsoLoading
                                      ? null
                                      : _handleAppleSignIn,
                                ),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String icon;
  final String text;
  final VoidCallback? onPressed;

  const _SocialButton({required this.icon, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF20272A),
        backgroundColor: Colors.white,
        side: const BorderSide(color: Colors.black12, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(icon, width: 20, height: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _FullScreenLoader extends StatelessWidget {
  const _FullScreenLoader();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black.withOpacity(0.45),
        child: const Center(
          child: SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
