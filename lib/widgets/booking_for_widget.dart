import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookingFor extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const BookingFor({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text(
            'booking_for'.tr(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: _OptionTile(
                  selected: selected == 'myself',
                  title: 'myself'.tr(),
                  subtitle: 'i_am_primary_passenger'.tr(),
                  onTap: () => onChanged('myself'),
                ),
              ),
              const SizedBox(width: 10),
              Container(height: 80, width: 1, color: const Color(0xFFE4F6FA)),
              const SizedBox(width: 10),
              Expanded(
                child: _OptionTile(
                  selected: selected == 'guest',
                  title: 'for_guest'.tr(),
                  subtitle: 'booking_for_someone_else'.tr(),
                  onTap: () => onChanged('guest'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.lightCyan : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF84D0DA)
                    : const Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.person_2_outlined,
                color: selected ? Colors.white : const Color(0xFF868787),
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: selected
                          ? const Color(0xFF20272A)
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                size: 16,
                color: AppTheme.gradientGreenStart,
              ),
          ],
        ),
      ),
    );
  }
}
