import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/screens/booking_history/booking_history.dart';
import 'package:customerapp/screens/contact_us_screen.dart';
import 'package:customerapp/screens/home/widgets/logout_confirmation_bottomsheet.dart';
import 'package:customerapp/screens/profile/profile_screen.dart';
import 'package:customerapp/screens/settings/settings_screen.dart';
import 'package:customerapp/screens/tickets/all_tickets_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatefulWidget {
  final String? userAvatar;
  final String selectedLanguage;

  const AppDrawer({super.key, this.userAvatar, this.selectedLanguage = 'en'});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUserProfile(context),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      icon: "assets/icons/home.png",
                      label: 'home'.tr(),
                      isActive: true,
                      onTap: () => Navigator.pop(context),
                    ),
                    _buildNavItem(
                      icon: "assets/icons/history.png",
                      label: 'booking_history'.tr(),
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BookingHistoryScreen(),
                          ),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: "assets/icons/contact-us.png",
                      label: 'contact_us'.tr(),
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ContactUsScreen(),
                          ),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: "assets/icons/ticket.png",
                      label: 'support_and_tickets'.tr(),
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SupportTicketsScreen(),
                          ),
                        );
                      },
                    ),
                    _buildNavItem(
                      icon: "assets/icons/settings.png",
                      label: 'settings'.tr(),
                      isActive: false,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset('assets/images/logo-horizontal.png', height: 28),
        ],
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (builder) => const ProfileScreen()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.fillColor,
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage(
                        widget.userAvatar ?? "assets/images/default-avatar.jpg",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Image.asset(
                    "assets/icons/edit.png",
                    color: AppTheme.primary,
                    width: 12.5,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    PrefsManager().getUserName(),
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    PrefsManager().getUserEmail(),
                    style: const TextStyle(
                      color: Color(0xFF868787),
                      fontSize: 13,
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

  Widget _buildNavItem({
    required String icon,
    required String label,
    required bool isActive,
    required GestureTapCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.fillColor : Colors.transparent,
      ),
      child: ListTile(
        leading: Image.asset(
          icon,
          color: isActive ? AppTheme.primary : Colors.black87,
          width: 19,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? AppTheme.primary : Colors.black87,
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  // Kept for when you re-enable the language section in the drawer.
  Widget _buildLanguageSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'language'.tr(),
            style: const TextStyle(
              color: Color(0xFF868787),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          _LanguageOption(
            flag: 'assets/icons/usa.png',
            label: 'language_english'.tr(),
            isSelected: widget.selectedLanguage == 'en',
            onTap: () {},
          ),
          const SizedBox(height: 8),
          _LanguageOption(
            flag: 'assets/icons/ksa.png',
            label: 'language_arabic'.tr(),
            isSelected: widget.selectedLanguage == 'ar',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildPoliciesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'policies'.tr(),
            style: const TextStyle(
              color: Color(0xFF868787),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'privacy_policy'.tr(),
                style: const TextStyle(
                  color: AppTheme.gradientGreenStart,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(Icons.north_east, color: AppTheme.gradientGreenStart),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'terms_and_conditions'.tr(),
                style: const TextStyle(
                  color: AppTheme.gradientGreenStart,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(Icons.north_east, color: AppTheme.gradientGreenStart),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: OutlinedButton(
        onPressed: () => LogoutBottomSheet.show(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.red,
          side: BorderSide(color: Colors.grey.shade300, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          minimumSize: const Size(double.infinity, 50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'logout'.tr(),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.logout, size: 18),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String flag;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _LanguageOption({
    required this.flag,
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.fillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: const Color(0xFFE4F6FA), width: 1)
              : null,
        ),
        child: Row(
          children: [
            Image.asset(flag, width: 24, height: 16),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFF20272A),
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
          ],
        ),
      ),
    );
  }
}
