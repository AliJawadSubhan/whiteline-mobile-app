import 'package:customerapp/models/bookings/recent_trip.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

class RecentTripItem extends StatelessWidget {
  final RecentTrip trip;
  final bool isPickup;

  const RecentTripItem({required this.trip, this.isPickup = true});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const HeroIcon(
              HeroIcons.mapPin,
              color: Color(0xFF11A0B3),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text(
                //   trip.name,
                //   style: const TextStyle(
                //     color: Color(0xFF20272A),
                //     fontSize: 15,
                //     fontWeight: FontWeight.w600,
                //   ),
                // ),
                // const SizedBox(height: 2),
                Text(
                  isPickup ? trip.pickupAddress : trip.dropoffAddress,
                  style: TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Distance
          // Text(
          //   trip.distance,
          //   style: TextStyle(
          //     color: const Color(0xFF868787),
          //     fontSize: 12,
          //     fontWeight: FontWeight.w500,
          //   ),
          // ),
        ],
      ),
    );
  }
}
