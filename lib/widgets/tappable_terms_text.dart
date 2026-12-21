import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class TappableTermsText extends StatefulWidget {
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;
  final TextStyle? baseStyle;
  final TextStyle? linkStyle;

  const TappableTermsText({
    super.key,
    required this.onTermsTap,
    required this.onPrivacyTap,
    this.baseStyle,
    this.linkStyle,
  });

  @override
  State<TappableTermsText> createState() => _TappableTermsTextState();
}

class _TappableTermsTextState extends State<TappableTermsText> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = widget.onTermsTap;
    _privacyRecognizer = TapGestureRecognizer()..onTap = widget.onPrivacyTap;
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base =
        widget.baseStyle ??
        const TextStyle(color: Colors.black54, fontSize: 14, height: 1.5);
    final link =
        widget.linkStyle ??
        const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
        );

    return RichText(
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: 'login_terms_prefix'.tr()),
          TextSpan(
            text: 'login_terms_link'.tr(),
            style: link,
            recognizer: _termsRecognizer,
          ),
          TextSpan(text: 'login_terms_and'.tr()),
          TextSpan(
            text: 'login_terms_privacy_link'.tr(),
            style: link,
            recognizer: _privacyRecognizer,
          ),
        ],
      ),
    );
  }
}
