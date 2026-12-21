import 'package:customerapp/core/api/auth_service.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/core/api/api_client.dart';
import 'package:customerapp/models/auth/auth_models.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/home/widgets/logout_confirmation_bottomsheet.dart';
import 'package:customerapp/screens/settings/delete_account_screen.dart';
import 'package:customerapp/screens/settings/webview_screen.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  String _selectedLanguage = 'en';
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  final AuthService _authService = AuthService();
  bool _isUpdatingLanguage = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onLanguageChanged(String lang) async {
    if (context.locale.languageCode == lang) return; // no-op
    if (_isUpdatingLanguage) return; // prevent double taps

    setState(() => _isUpdatingLanguage = true);

    try {
      // 1. Call the API first
      await _authService.updatePreferredLanguage(lang);

      // 2. Only update locale + prefs after API succeeds
      await context.setLocale(Locale(lang));
      await PrefsManager().setLanguageCode(lang);

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppTheme.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingLanguage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // ─── Content ────────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Language Section
                      _buildLanguageSection(),

                      const SizedBox(height: 32),

                      // Information Section
                      _buildInformationSection(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // ─── Logout Button ──────────────────────────────────────────
              _buildLogoutButton(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSection() {
    final currentLang = context.locale.languageCode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'language'.tr(),
            style: TextStyle(
              color: AppTheme.greyStart,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),

          // English Option
          _LanguageOptionCard(
            flag: 'assets/icons/usa.png',
            label: 'language_english'.tr(),
            isSelected: currentLang == 'en',
            onTap: () => _onLanguageChanged('en'),
          ),

          const SizedBox(height: 10),

          // Arabic Option
          _LanguageOptionCard(
            flag: 'assets/icons/ksa.png',
            label: 'language_arabic'.tr(),
            isSelected: currentLang == 'ar',
            onTap: () => _onLanguageChanged('ar'),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'information'.tr(),
              style: TextStyle(
                color: AppTheme.greyStart,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Divider
          Divider(color: Colors.grey.shade200, thickness: 1, height: 1),

          // Terms & Conditions
          _buildInfoTile(
            title: 'terms_and_conditions'.tr(),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WebViewScreen(
                    url: 'https://whitelineglobal.com/terms',
                    title: 'terms_and_conditions'.tr(),
                  ),
                ),
              );
            },
          ),

          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
            height: 1,
            indent: 20,
          ),

          // Privacy Policy
          _buildInfoTile(
            title: 'privacy_policy'.tr(),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WebViewScreen(
                    url: 'https://whitelineglobal.com/privacy',
                    title: 'privacy_policy'.tr(),
                  ),
                ),
              );
            },
          ),

          Divider(
            color: Colors.grey.shade200,
            thickness: 1,
            height: 1,
            indent: 20,
          ),

          // Delete Account
          _buildInfoTile(
            title: 'delete_account'.tr(),
            titleColor: AppTheme.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (builder) => DeleteAccountScreen()),
              );
            },
          ),

          Divider(color: Colors.grey.shade200, thickness: 1, height: 1),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onTap();
        },
        splashColor: AppTheme.primary.withOpacity(0.05),
        highlightColor: AppTheme.primary.withOpacity(0.02),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor ?? AppTheme.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => LogoutBottomSheet.show(context),
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'logout'.tr(),
                  style: TextStyle(
                    color: AppTheme.red,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.logout_rounded, color: AppTheme.red, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Language Option Card Widget ────────────────────────────────────────────
class _LanguageOptionCard extends StatelessWidget {
  final String flag;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.flag,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: AppTheme.primary.withOpacity(0.08),
        highlightColor: AppTheme.primary.withOpacity(0.04),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.fillColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Flag
              Image.asset(flag, width: 20),
              const SizedBox(width: 12),
              // Label
              Text(
                label,
                style: TextStyle(
                  color: AppTheme.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // Selection Indicator
              AnimatedScale(
                scale: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
