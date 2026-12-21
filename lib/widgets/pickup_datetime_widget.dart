import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class PickupDateTime extends StatelessWidget {
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  const PickupDateTime({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.onPickDate,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Expanded(
            child: _DateBox(selectedDate: selectedDate, onTap: onPickDate),
          ),
          const SizedBox(width: 8),
          Container(height: 80, width: 1, color: const Color(0xFFE4F6FA)),
          const SizedBox(width: 8),
          Expanded(
            child: _TimeBox(selectedTime: selectedTime, onTap: onPickTime),
          ),
        ],
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onTap;

  const _DateBox({required this.selectedDate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Use locale-aware date formatting
    final locale = context.locale.languageCode;
    final formattedDate = DateFormat('d MMM y', locale).format(selectedDate);
    final dayName = DateFormat('EEEE', locale).format(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'pickup_date'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: _Tile(
            icon: Icons.calendar_today_outlined,
            title: formattedDate,
            subtitle: dayName,
          ),
        ),
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  final TimeOfDay selectedTime;
  final VoidCallback onTap;

  const _TimeBox({required this.selectedTime, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Time formatting via intl so AM/PM becomes ص/م in Arabic
    final locale = context.locale.languageCode;
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    final formattedTime = DateFormat('h:mm a', locale).format(dt);
    final periodLabel = _timeOfDayLabelKey(selectedTime).tr();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'pickup_time'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: _Tile(
            icon: Icons.access_time,
            title: formattedTime,
            subtitle: periodLabel,
          ),
        ),
      ],
    );
  }
}

String _timeOfDayLabelKey(TimeOfDay time) {
  if (time.hour >= 5 && time.hour < 12) return 'time_of_day_morning';
  if (time.hour >= 12 && time.hour < 17) return 'time_of_day_afternoon';
  if (time.hour >= 17 && time.hour < 21) return 'time_of_day_evening';
  return 'time_of_day_night';
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppTheme.gradientGreenStart),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF868787),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: Color(0xFF868787),
          ),
        ],
      ),
    );
  }
}
