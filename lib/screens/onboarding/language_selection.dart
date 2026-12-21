import 'dart:ui' as ui;

import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/screens/home/home_screen.dart';
import 'package:customerapp/screens/onboarding/onboarding_screen.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguage;
  @override
  void initState() {
    super.initState();
    // Reflect current locale if already set
    // final current = context.locale.languageCode;
    // _selectedLanguage = current;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Safe to read context here
    _selectedLanguage ??= context.locale.languageCode;
  }

  Future<void> _selectLanguage(String code) async {
    setState(() => _selectedLanguage = code);

    await context.setLocale(Locale(code));

    await PrefsManager().setLanguageCode(code); // see note below
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background image (blurred)
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Image.asset(
                'assets/images/ob-1.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: AlignmentGeometry.xy(0.5, 1),
              ),
            ),

            Container(color: Colors.black.withOpacity(0.3)),

            // Content
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Choose Your Language',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF20272A),
                            fontSize: 25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // English option
                        _LanguageOption(
                          flag: 'assets/icons/usa.png',
                          language: 'English',
                          isSelected: _selectedLanguage == 'en',
                          onTap: () => _selectLanguage('en'),
                        ),
                        const SizedBox(height: 12),
                        // Arabic option
                        // Arabic option
                        _LanguageOption(
                          flag: 'assets/icons/ksa.png',
                          language: 'Arabic',
                          isSelected: _selectedLanguage == 'ar',
                          onTap: () => _selectLanguage('ar'),
                        ),
                        const SizedBox(height: 24),
                        // Continue button
                        GestureDetector(
                          onLongPress: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => const HomeScreen(),
                              ),
                            );
                          },
                          child: AppButton(
                            text: 'CONTINUE',
                            onPressed: _selectedLanguage != null
                                ? () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const OnboardingScreen(),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.flag,
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F4F8),
              borderRadius: BorderRadius.circular(12),
              // border: isSelected
              //     ? Border.all(color: AppTheme.primary, width: 2)
              //     : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(flag, width: 20),
                const SizedBox(width: 12),
                Text(
                  language,
                  style: TextStyle(
                    color: const Color(0xFF20272A),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: const Icon(
                Icons.check_circle,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}
