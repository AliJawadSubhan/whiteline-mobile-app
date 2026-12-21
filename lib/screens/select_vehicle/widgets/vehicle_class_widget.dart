// ─── Vehicle Class Card Widget ───────────────────────────────────────

import 'package:customerapp/models/bookings/vehicle_class.dart';
import 'package:flutter/material.dart';

class VehicleClassCard extends StatelessWidget {
  final VehicleClass vehicleClass;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const VehicleClassCard({
    required this.vehicleClass,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  Color get _bgColor =>
      isDark ? const Color(0xFFF1F4F8) : const Color(0xFFE4F6FA);

  Color get _circleColor =>
      isDark ? const Color(0xFFDFE3E9) : const Color(0xFFBEE0E8);

  Color get _selectedBorderColor =>
      isDark ? const Color(0xFF20272A) : const Color(0xFF11A0B3);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: _bgColor),
          child: Stack(
            children: [
              // Decorative circle
              Positioned(
                right: -70,
                top: 10,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _circleColor,
                  ),
                ),
              ),

              // Main content with border
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? _selectedBorderColor
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category name
                              Text(
                                vehicleClass.name,
                                style: const TextStyle(
                                  color: Color(0xFF20272A),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Fleet info row
                              Text(
                                vehicleClass.description ?? "",
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Car image - single hardcoded image
                        Image.asset(
                          'assets/images/car_first_class.png',
                          width: 145,
                          height: 90,
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.bottomCenter,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 145,
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.directions_car,
                                color: Colors.grey,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
