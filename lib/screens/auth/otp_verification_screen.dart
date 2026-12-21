import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/screens/auth/complete_your_profile_screen.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final int otpLength;
  final int resendTimeoutSeconds;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.otpLength = 4,
    this.resendTimeoutSeconds = 45,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  late List<String> _otpValues;
  int _remainingSeconds = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool _isResendLoading = false;

  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.otpLength,
      (_) => TextEditingController(),
    );
    _focusNodes = List.generate(widget.otpLength, (_) => FocusNode());
    _otpValues = List.generate(widget.otpLength, (_) => '');
    _remainingSeconds = widget.resendTimeoutSeconds;
    _startTimer();

    _sendOtpOnInit();
  }

  void _sendOtpOnInit() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.sendOtp(
      widget.phoneNumber.replaceAll('-', ''),
    );

    if (!success && mounted) {
      setState(() {
        _errorMessage = authProvider.error;
      });
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
        _startTimer();
      }
    });
  }

  void _onOtpChanged(int index, String value) {
    setState(() {
      _errorMessage = null;
      _otpValues[index] = value;
    });

    if (value.length == 1) {
      if (index < widget.otpLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
      _controllers[index - 1].selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controllers[index - 1].text.length,
      );
    }

    if (_otpValues.every((v) => v.isNotEmpty)) {
      _verifyOtp();
    }
  }

  KeyEventResult _handleOtpKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _controllers[index - 1].clear();
        _otpValues[index - 1] = '';
        _focusNodes[index - 1].requestFocus();
        setState(() {
          _errorMessage = null;
        });
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Future<void> _verifyOtp() async {
    if (_otpValues.any((v) => v.isEmpty)) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final enteredOtp = _otpValues.join();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.verifyOtp(
      mobile: widget.phoneNumber.replaceAll('-', ''),
      otpCode: enteredOtp,
      fcmToken: PrefsManager().getString(PrefsManager.fcmToken),
    );

    if (mounted) {
      if (success) {
        final isProfileCompleted = PrefsManager().isProfileCompleted();

        try {
          final currentLang = context.locale.languageCode; // 'en' or 'ar'
          await _authService.updatePreferredLanguage(currentLang);
        } catch (e) {
          debugPrint('Failed to sync preferred language: $e');
        }

        // ────────────────────────────────────────────────────────────────

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (builder) => isProfileCompleted
                ? const HomeScreen()
                : const CompleteProfileScreen(),
          ),
          (route) => false,
        );
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = authProvider.error ?? 'otp_invalid'.tr();
          for (int i = 0; i < widget.otpLength; i++) {
            _controllers[i].clear();
            _otpValues[i] = '';
          }
          _focusNodes[0].requestFocus();
        });
      }
    }
  }

  Future<void> _resendOtp() async {
    if (_remainingSeconds > 0) return;

    setState(() {
      _isResendLoading = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.resendOtp(
      widget.phoneNumber.replaceAll('-', ''),
    );

    if (mounted) {
      setState(() {
        _isResendLoading = false;
        if (success) {
          _remainingSeconds = widget.resendTimeoutSeconds;
          for (int i = 0; i < widget.otpLength; i++) {
            _controllers[i].clear();
            _otpValues[i] = '';
          }
          _focusNodes[0].requestFocus();
          _startTimer();
        } else {
          _errorMessage = authProvider.error ?? 'otp_failed_resend'.tr();
        }
      });
    }
  }

  String get _formattedPhoneNumber => widget.phoneNumber;

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      'verify_otp'.tr(),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppTheme.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'otp_enter_code_sent_to'.tr(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppTheme.greyStart,
                                height: 1.5,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Directionality(
                              textDirection: ui.TextDirection.ltr,
                              child: Text(
                                _formattedPhoneNumber,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: AppTheme.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'edit'.tr(),
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(widget.otpLength, (index) {
                          final bool hasError = _errorMessage != null;
                          final bool isFilled = _otpValues[index].isNotEmpty;

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: SizedBox(
                              width: 50,
                              height: 60,
                              child: Focus(
                                onKeyEvent: (node, event) =>
                                    _handleOtpKeyEvent(index, event),
                                child: TextField(
                                  controller: _controllers[index],
                                  focusNode: _focusNodes[index],
                                  textAlign: TextAlign.center,
                                  textAlignVertical: TextAlignVertical.center,
                                  keyboardType: TextInputType.number,
                                  maxLength: 1,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (value) =>
                                      _onOtpChanged(index, value),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 0,
                                      vertical: 18,
                                    ),
                                    counterText: '',
                                    filled: true,
                                    fillColor: AppTheme.white,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: hasError
                                            ? AppTheme.redText
                                            : AppTheme.greyStart.withOpacity(
                                                0.4,
                                              ),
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
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 3,
                            children: [
                              Text(
                                'otp_didnt_get_code'.tr(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.greyStart,
                                ),
                              ),
                              if (_remainingSeconds > 0)
                                Text(
                                  'otp_resend_in'.tr() +
                                      _remainingSeconds.toString().padLeft(
                                        2,
                                        '0',
                                      ),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.greyStart,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _isResendLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.gradientGreenStart,
                                  ),
                                )
                              : TextButton(
                                  onPressed: _remainingSeconds == 0
                                      ? _resendOtp
                                      : null,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'resend_otp'.tr(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _remainingSeconds == 0
                                          ? AppTheme.gradientGreenStart
                                          : AppTheme.gradientGreenStart
                                                .withOpacity(0.5),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    const Spacer(),
                    if (_errorMessage != null)
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppTheme.redText,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _errorMessage!.replaceAll("Exception:", ''),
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
                            Text(
                              _successMessage!,
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    AppButton.primary(
                      text: 'verify_and_continue'.tr(),
                      isLoading: _isLoading,
                      onPressed: _otpValues.every((v) => v.isNotEmpty)
                          ? _verifyOtp
                          : null,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
