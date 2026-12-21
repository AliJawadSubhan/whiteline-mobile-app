import 'dart:async';

import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VerifyPhoneBottomSheet {
  /// Returns the verified display phone string (e.g. "+966-5xxxxxxxx")
  /// or null if the user cancelled.
  static Future<String?> show(
    BuildContext context, {
    required String e164Phone,
    required String displayPhone,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          _VerifyPhoneFlow(e164Phone: e164Phone, displayPhone: displayPhone),
    );
  }
}

class _VerifyPhoneFlow extends StatefulWidget {
  final String e164Phone; // e.g. "+966512345678"
  final String displayPhone; // e.g. "+966-512345678"

  const _VerifyPhoneFlow({required this.e164Phone, required this.displayPhone});

  @override
  State<_VerifyPhoneFlow> createState() => _VerifyPhoneFlowState();
}

class _VerifyPhoneFlowState extends State<_VerifyPhoneFlow> {
  final AuthService _authService = AuthService();
  final PageController _pageController = PageController();

  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());

  bool _canVerify = false;
  int _resendSeconds = 45;
  bool _isResendActive = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool _otpSent = false;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Send OTP immediately on open
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendCode());
  }

  void _onOtpChanged(int index, String value) {
    if (value.length == 1 && index < 3) {
      _otpFocusNodes[index + 1].requestFocus();
    }
    final otp = _otpControllers.map((c) => c.text).join();
    setState(() {
      _canVerify = otp.length == 4;
      if (_errorMessage != null) _errorMessage = null;
    });
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() {
      _resendSeconds = 45;
      _isResendActive = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        setState(() => _isResendActive = true);
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _sendCode() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await _authService.requestPhoneChange(widget.e164Phone);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _otpSent = true;
        _successMessage = 'otp_sent_success_msg'.tr();
      });
      _startResendTimer();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _handleError(e);
      });
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 4) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await _authService.verifyPhoneChange(mobile: widget.e164Phone, otp: otp);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _successMessage = 'phone_updated_success_msg'.tr();
      });
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _handleError(e);
      });
    }
  }

  Future<void> _resendOtp() async {
    if (!_isResendActive) return;
    await _sendCode();
  }

  String _handleError(dynamic error) {
    if (error is String) return error;
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'error_something_wrong'.tr();
  }

  KeyEventResult _handleOtpKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_otpControllers[index].text.isEmpty && index > 0) {
        _otpControllers[index - 1].clear();
        _otpFocusNodes[index - 1].requestFocus();
        setState(() {
          _errorMessage = null;
          _canVerify = false;
        });
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            topLeft: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF868787).withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Flexible(
              child: SizedBox(
                height: 420,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_buildOtpPage(), _buildSuccessPage()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            'verify_otp'.tr(),
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                color: Color(0xFF868787),
                fontSize: 14,
                height: 1.5,
              ),
              children: [
                TextSpan(text: '${'otp_enter_code_sent_to'.tr()}\n'),
                TextSpan(
                  text: widget.displayPhone,
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final bool hasError = _errorMessage != null;
              return Container(
                width: 50,
                height: 60,
                margin: EdgeInsets.only(right: index < 3 ? 12 : 0),
                child: Focus(
                  onKeyEvent: (node, event) => _handleOtpKeyEvent(index, event),
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _otpFocusNodes[index],
                    keyboardType: TextInputType.number,
                    textInputAction: index == 3
                        ? TextInputAction.done
                        : TextInputAction.next,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: hasError
                              ? AppTheme.redText
                              : AppTheme.greyStart.withOpacity(0.4),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: hasError
                              ? AppTheme.redText
                              : AppTheme.gradientGreenStart,
                          width: hasError ? 1 : 2,
                        ),
                      ),
                    ),
                    onChanged: (value) => _onOtpChanged(index, value),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Text(
            _isResendActive
                ? 'didnt_get_code'.tr()
                : tr(
                    'otp_didnt_get_code_resend_in',
                    namedArgs: {
                      'seconds': _resendSeconds.toString().padLeft(2, '0'),
                    },
                  ),
            style: TextStyle(
              color: const Color(0xFF868787).withOpacity(0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: (_isResendActive && !_isLoading) ? _resendOtp : null,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              _isLoading ? 'resending'.tr() : 'resend_otp'.tr(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _isResendActive && !_isLoading
                    ? AppTheme.gradientGreenStart
                    : AppTheme.gradientGreenStart.withOpacity(0.5),
              ),
            ),
          ),
          const Spacer(),
          if (_errorMessage != null)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppTheme.redText,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppTheme.redText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_successMessage != null)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _successMessage!,
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          AppButton(
            text: _isLoading ? 'verifying'.tr() : 'verify'.tr(),
            onPressed: (_canVerify && !_isLoading && _otpSent)
                ? _verifyOtp
                : null,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSuccessPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: Image.asset(
              "assets/icons/success.png",
              color: const Color(0xFF2ECC71),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'phone_verified_title'.tr(),
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.displayPhone,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF868787),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const Spacer(),
          AppButton(
            text: 'go_back'.tr(),
            onPressed: () => Navigator.of(context).pop(widget.displayPhone),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
