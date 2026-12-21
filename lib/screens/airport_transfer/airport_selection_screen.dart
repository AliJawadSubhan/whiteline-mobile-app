import 'package:customerapp/models/airport.dart';
import 'package:customerapp/screens/airport_transfer/airport_data.dart';
import 'package:customerapp/screens/location_selector/pickup_location_selector_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AirportSelectionScreen extends StatefulWidget {
  const AirportSelectionScreen({super.key});

  @override
  State<AirportSelectionScreen> createState() => _AirportSelectionScreenState();
}

class _AirportSelectionScreenState extends State<AirportSelectionScreen> {
  List<Airport> _filteredAirports = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filteredAirports = AirportsData.airports;
  }

  void _filterAirports(String query) {
    setState(() {
      _searchQuery = query;
      _filteredAirports = AirportsData.searchAirports(query);
    });
  }

  void _selectAirport(Airport airport) {
    final result = LocationResult(
      location: LatLng(airport.lat, airport.lng),
      name: airport.name,
      address: airport.fullAddress,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text('select_pickup_airport'.tr()),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: _buildSearchBar(),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: _filteredAirports.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredAirports.length,
                        separatorBuilder: (_, __) =>
                            const Divider(color: Color(0xFFF1F4F8), height: 1),
                        itemBuilder: (context, index) =>
                            _buildAirportItem(_filteredAirports[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: TextField(
          onChanged: _filterAirports,
          decoration: InputDecoration(
            fillColor: AppTheme.white,
            hintText: 'search_airports'.tr(),
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () => _filterAirports(''),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ),
    );
  }

  // Optional: keep disabled. If you re-enable it, replace the
  // hardcoded 'All'/'Riyadh'/... labels with .tr() calls while keeping
  // the filter keys raw.
  Widget _buildCityChips() {
    final cities = <Map<String, String>>[
      {'key': 'All', 'label': 'filter_all'.tr()},
      {'key': 'Riyadh', 'label': 'city_riyadh'.tr()},
      {'key': 'Jeddah', 'label': 'city_jeddah'.tr()},
      {'key': 'Dammam', 'label': 'city_dammam'.tr()},
      {'key': 'Medina', 'label': 'city_medina'.tr()},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: cities.map((c) {
          final city = c['key']!;
          final isSelected =
              city == 'All' && _searchQuery.isEmpty ||
              (city != 'All' &&
                  _searchQuery.toLowerCase() == city.toLowerCase());
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => _filterAirports(city == 'All' ? '' : city),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.gradientGreenStart
                      : AppTheme.offWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.gradientGreenStart
                        : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  c['label']!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppTheme.black,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Text(
            'no_airports_found'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'try_different_airport'.tr(),
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildAirportItem(Airport airport) {
    return InkWell(
      onTap: () => _selectAirport(airport),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.airplanemode_active,
                color: Color(0xFF11A0B3),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    airport.name,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    airport.fullAddress,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
