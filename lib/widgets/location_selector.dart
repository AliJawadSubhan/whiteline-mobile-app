import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LocationSelector extends StatelessWidget {
  final String? pickupLocation;
  final String? destination;
  final VoidCallback? onPickupTap;
  final VoidCallback? onDestinationTap;
  final bool isDestinationOptional;

  const LocationSelector({
    super.key,
    this.pickupLocation,
    this.destination,
    this.onPickupTap,
    this.onDestinationTap,
    this.isDestinationOptional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'pickup_location'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _LocationCard(
          icon: Icons.location_on_outlined,
          iconColor: const Color(0xFF11A0B3),
          iconBgColor: const Color(0xFFF6F6F6),
          label: 'pickup_location'.tr(),
          value: pickupLocation ?? 'current_location'.tr(),
          showTargetIcon: true,
          onTap: onPickupTap,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            spacing: 6,
            children: [
              Text(
                'destination'.tr(),
                style: const TextStyle(
                  color: Color(0xFF20272A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isDestinationOptional)
                Text(
                  'optional'.tr(),
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    letterSpacing: 1.3,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _LocationCard(
          icon: Icons.flag_outlined,
          iconColor: const Color(0xFF11A0B3),
          iconBgColor: const Color(0xFFF6F6F6),
          label: 'destination'.tr(),
          value: destination ?? 'enter_destination'.tr(),
          subtitle: null,
          showArrow: true,
          onTap: onDestinationTap,
        ),
      ],
    );
  }
}

class _LocationCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String? label;
  final String value;
  final String? subtitle;
  final bool showTargetIcon;
  final bool showArrow;
  final VoidCallback? onTap;

  const _LocationCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.label,
    required this.value,
    this.subtitle,
    this.showTargetIcon = false,
    this.showArrow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null) ...[
                    Text(
                      label!,
                      style: TextStyle(
                        color: const Color(0xFF868787).withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: const Color(0xFF868787).withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showTargetIcon)
              const Icon(
                Icons.my_location_outlined,
                color: Color(0xFF11A0B3),
                size: 22,
              ),
            if (showArrow)
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF868787),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
