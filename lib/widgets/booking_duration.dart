import 'package:customerapp/core/providers/app_config_provider.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookingDuration extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const BookingDuration({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfigProvider>();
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
          const SizedBox(height: 4),
          Text(
            'booking_duration_title'.tr(),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: _OptionTile(
                  selected: selected == 'half',
                  enabled: config.isHalfDayEnabled,
                  title: 'half_day'.tr(),
                  subtitle: 'upto_n_hours'.plural(config.halfDayHours),
                  onTap: () => onChanged('half'),
                ),
              ),
              const SizedBox(width: 10),
              Container(height: 80, width: 1, color: const Color(0xFFE4F6FA)),
              const SizedBox(width: 10),
              Expanded(
                child: _OptionTile(
                  selected: selected == 'full',
                  enabled: config.isFullDayEnabled,
                  title: 'full_day'.tr(),
                  subtitle: 'upto_n_hours'.plural(config.fullDayHours),
                  onTap: () => onChanged('full'),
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
  final bool enabled;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.selected,
    this.enabled = true,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE4F6FA) : Colors.white,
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
                  Icons.access_time,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? const Color(0xFF20272A)
                            : Colors.black87,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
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
      ),
    );
  }
}
