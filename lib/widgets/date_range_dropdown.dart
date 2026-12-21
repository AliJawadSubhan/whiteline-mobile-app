import 'package:customerapp/utils/app_theme.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class DateRangeDropdown extends StatelessWidget {
  final DateRangeFilter value;
  final ValueChanged<DateRangeFilter> onChanged;

  const DateRangeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<DateRangeFilter>(
          isExpanded: false,
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
          items: DateRangeFilter.values.map((filter) {
            return DropdownItem<DateRangeFilter>(
              value: filter,
              child: Text(filter.labelKey.tr()),
            );
          }).toList(),
          customButton: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.greyStart,
              ),
              const SizedBox(width: 8),
              Text(
                'date_range'.tr(),
                style: const TextStyle(fontSize: 13, color: AppTheme.greyStart),
              ),
              const SizedBox(width: 6),
              Text(
                value.labelKey.tr(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.gradientGreenStart,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_down),
              const SizedBox(width: 6),
            ],
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            offset: const Offset(0, 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}

enum DateRangeFilter { today, last7Days, thisMonth, thisYear, allTime }

extension DateRangeFilterExtension on DateRangeFilter {
  String get labelKey {
    switch (this) {
      case DateRangeFilter.today:
        return 'date_range_today';
      case DateRangeFilter.last7Days:
        return 'date_range_last_7_days';
      case DateRangeFilter.thisMonth:
        return 'date_range_this_month';
      case DateRangeFilter.thisYear:
        return 'date_range_this_year';
      case DateRangeFilter.allTime:
        return 'date_range_all_time';
    }
  }
}
