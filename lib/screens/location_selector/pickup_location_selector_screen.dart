import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/bookings/recent_trip.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/city_validator.dart';
import 'package:customerapp/widgets/recent_trips_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:heroicons/heroicons.dart';

class LocationResult {
  final LatLng location;
  final String name;
  final String address;

  const LocationResult({
    required this.location,
    required this.name,
    required this.address,
  });
}

class PickupDropoffLocationScreen extends StatefulWidget {
  final bool isDropoff;
  final bool isCityToCity;
  final bool isCityTrip;

  /// For city-to-city: which cities are valid for this field.
  /// If null, all allowed cities are valid.
  final List<String>? allowedCities;

  /// For city-to-city: the opposite side's detected city. The user
  /// must not pick a location inside this city.
  final String? excludedCity;
  const PickupDropoffLocationScreen({
    super.key,
    this.isDropoff = false,
    this.isCityToCity = false,
    this.isCityTrip = false,
    this.allowedCities,
    this.excludedCity,
  });

  @override
  State<PickupDropoffLocationScreen> createState() =>
      _PickupDropoffLocationScreenState();
}

class _PickupDropoffLocationScreenState
    extends State<PickupDropoffLocationScreen> {
  int _selectedTab = 1; // 0 = Recent, 1 = Map
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  LatLng _currentPosition = const LatLng(24.7136, 46.6753);
  LatLng? _pickedLocation;

  /// Static fallback used before reverse-geocoding resolves.
  String? _placeNameKey; // null means use dynamic name
  String _placeName = '';
  String _placeAddress = '';

  bool _isLocating = false;
  Set<Marker> _markers = {};

  final BookingService _bookingService = BookingService();
  List<RecentTrip> _recentTrips = [];
  List<RecentTrip> get _uniqueRecentTrips {
    final seen = <String>{};
    final result = <RecentTrip>[];
    for (final trip in _recentTrips) {
      final address = widget.isDropoff
          ? trip.dropoffAddress.trim().toLowerCase()
          : trip.pickupAddress.trim().toLowerCase();
      if (address.isEmpty) continue;
      if (seen.add(address)) result.add(trip);
    }
    return result;
  }

  bool _isLoadingRecent = false;
  String? _recentError;

  bool get _needsCityValidation => widget.isCityToCity || widget.isCityTrip;

  bool get _isCurrentPickValid {
    final p = _pickedLocation;
    if (p == null) return false;

    // City trip: pickup AND dropoff must be inside Riyadh.
    if (widget.isCityTrip) {
      return CityValidator.isInsideAllowedCityAt(p, cities: const ['Riyadh']);
    }

    // City-to-city: inside one of the allowed cities, and not in the
    // opposite side's city.
    if (widget.isCityToCity) {
      final ok = CityValidator.isInsideAllowedCityAt(
        p,
        cities: widget.allowedCities,
      );
      if (!ok) return false;

      final detected = CityValidator.detectCityAt(p.latitude, p.longitude);
      if (detected == null) return false;
      if (widget.excludedCity != null && detected == widget.excludedCity) {
        return false;
      }
      return true;
    }

    return true;
  }

  String _validationErrorMessage() {
    if (widget.isCityTrip) {
      return widget.isDropoff
          ? 'dropoff_must_be_within_riyadh'.tr()
          : 'pickup_must_be_within_riyadh'.tr();
    }

    // City-to-city: if the allowed list is exactly ['Riyadh'], use the
    // dedicated Riyadh-only message.
    final allowed = widget.allowedCities ?? CityValidator.allowedCities;
    final isRiyadhOnly = allowed.length == 1 && allowed.first == 'Riyadh';

    if (isRiyadhOnly) {
      return widget.isDropoff
          ? 'dropoff_must_be_within_riyadh'.tr()
          : 'pickup_must_be_within_riyadh'.tr();
    }

    if (widget.isDropoff) {
      return tr(
        'dropoff_destination_must_be',
        namedArgs: {'cities': allowed.join(', ')},
      );
    }
    return tr(
      'pickup_must_be_in_cities',
      namedArgs: {'cities': allowed.join(', ')},
    );
  }

  @override
  void initState() {
    // Fallback values until the user picks something.
    _placeNameKey = widget.isDropoff ? 'dropoff_location' : 'pickup_location';
    _placeAddress = ''; // shown only when picked; placeholder handled in build
    _loadRecentTrips();
    super.initState();
  }

  Future<void> _loadRecentTrips() async {
    setState(() {
      _isLoadingRecent = true;
      _recentError = null;
    });
    try {
      final trips = await _bookingService.getRecentLocations(limit: 10);
      if (!mounted) return;
      setState(() {
        _recentTrips = trips;
        _isLoadingRecent = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingRecent = false;
        _recentError = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  // ─── PERMISSIONS ───────────────────────────────────────────────────

  Future<bool> _handlePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack('error_location_services_disabled'.tr());
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnack('error_location_permission_denied'.tr());
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      _showSnack('error_location_permission_permanently_denied'.tr());
      return false;
    }
    return true;
  }

  // ─── CURRENT LOCATION ──────────────────────────────────────────────

  Future<void> _getCurrentLocation() async {
    final ok = await _handlePermission();
    if (!ok) return;

    setState(() => _isLocating = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      await _setLocation(latLng, source: 'current');
    } catch (e) {
      _showSnack('${'error_current_location'.tr()} $e');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  // ─── REVERSE GEOCODE ───────────────────────────────────────────────

  Future<void> _setLocation(LatLng latLng, {required String source}) async {
    String name = source == 'current'
        ? 'current_location'.tr()
        : 'pinned_location'.tr();
    String address =
        '${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}';

    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        name = (p.name?.isNotEmpty == true ? p.name : p.locality) ?? name;
        address = [
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
        ].where((s) => s != null && s.isNotEmpty).join(', ');
      }
    } catch (e) {
      debugPrint('Reverse geocoding failed: $e');
    }

    if (!mounted) return;
    setState(() {
      _pickedLocation = latLng;
      _currentPosition = latLng;
      _placeNameKey = null; // now using a real name
      _placeName = name;
      _placeAddress = address;
      _markers = {
        Marker(
          markerId: const MarkerId('picked'),
          position: latLng,
          infoWindow: InfoWindow(title: name),
        ),
      };
    });

    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
  }

  void _selectFromSearch(double lat, double lng, String? description) {
    final latLng = LatLng(lat, lng);
    final parts = description?.split(',') ?? [];
    setState(() {
      _pickedLocation = latLng;
      _currentPosition = latLng;
      _placeNameKey = null;
      _placeName = parts.isNotEmpty
          ? parts.first.trim()
          : 'selected_location'.tr();
      _placeAddress = description ?? 'unknown_address'.tr();
      _markers = {
        Marker(
          markerId: const MarkerId('picked'),
          position: latLng,
          infoWindow: InfoWindow(title: _placeName),
        ),
      };
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    setState(() => _selectedTab = 1);
  }

  void _selectRecent(RecentTrip trip) {
    // Use dropoff coords if this screen is for dropoff, otherwise pickup.
    final lat = widget.isDropoff ? trip.dropoffLat : trip.pickupLat;
    final lng = widget.isDropoff ? trip.dropoffLng : trip.pickupLng;
    final name = widget.isDropoff
        ? trip.dropoffAddress.split(',').first.trim()
        : trip.pickupAddress.split(',').first.trim();
    final address = widget.isDropoff ? trip.dropoffAddress : trip.pickupAddress;

    final result = LocationResult(
      location: LatLng(lat, lng),
      name: name,
      address: address,
    );
    Navigator.of(context).pop(result);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  // ─── BUILD ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final title = widget.isDropoff
        ? 'dropoff_location'.tr()
        : 'pickup_location'.tr();

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Column(
            children: [
              _buildCityHintBanner(),
              _buildSearchField(),
              _buildTabSwitcher(),
              Expanded(
                child: _selectedTab == 0 ? _buildRecentList() : _buildMapView(),
              ),
              _buildConfirmButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityHintBanner() {
    if (!_needsCityValidation) return const SizedBox.shrink();

    final allowed = widget.allowedCities ?? CityValidator.allowedCities;
    final isRiyadhOnly = allowed.length == 1 && allowed.first == 'Riyadh';

    String message;
    if (widget.isCityTrip) {
      message = widget.isDropoff
          ? 'dropoff_must_be_within_riyadh'.tr()
          : 'pickup_must_be_within_riyadh'.tr();
    } else if (isRiyadhOnly) {
      message = widget.isDropoff
          ? 'dropoff_must_be_within_riyadh'.tr()
          : 'pickup_must_be_within_riyadh'.tr();
    } else if (widget.isDropoff) {
      message = tr(
        'dropoff_destination_must_be',
        namedArgs: {'cities': allowed.join(', ')},
      );
    } else {
      message = tr(
        'pickup_must_be_in_cities',
        namedArgs: {'cities': allowed.join(', ')},
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F6FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 16, color: Color(0xFF11A0B3)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Color(0xFF20272A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final hint = widget.isDropoff
        ? 'dropoff_hint_search'.tr()
        : 'pickup_hint_search'.tr();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: const BoxDecoration(color: Colors.white),
        child: GooglePlaceAutoCompleteTextField(
          textEditingController: _searchController,
          googleAPIKey: googleMapsApiKey,
          textStyle: const TextStyle(fontSize: 14, color: Color(0xFF20272A)),
          inputDecoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: const Color(0xFF868787).withOpacity(0.5),
              fontSize: 14,
            ),
            fillColor: Colors.white,
            prefixIcon: const Icon(
              Icons.search,
              color: Color(0xFF868787),
              size: 20,
            ),
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          debounceTime: 600,
          countries: const ['sa'],
          isLatLngRequired: true,
          getPlaceDetailWithLatLng: (Prediction prediction) {
            final lat = double.tryParse(prediction.lat ?? '');
            final lng = double.tryParse(prediction.lng ?? '');
            if (lat != null && lng != null) {
              _selectFromSearch(lat, lng, prediction.description);
            }
          },
          itemClick: (Prediction prediction) {
            _searchController.text = prediction.description ?? '';
            _searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchController.text.length),
            );
            setState(() {});
          },
        ),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F4F8),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [_tabButton('recent'.tr(), 0), _tabButton('map'.tr(), 1)],
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: selected ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF868787),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'recent_trips'.tr(),
            style: const TextStyle(
              color: Color(0xFF20272A),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildRecentContent()),
        ],
      ),
    );
  }

  Widget _buildRecentContent() {
    final trips = _uniqueRecentTrips;

    if (_isLoadingRecent) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF11A0B3)),
      );
    }

    if (_recentError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFF868787), size: 40),
            const SizedBox(height: 12),
            Text(
              'failed_to_load_recent'.tr(),
              style: const TextStyle(color: Color(0xFF868787)),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: _loadRecentTrips, child: Text('retry'.tr())),
          ],
        ),
      );
    }

    if (_recentTrips.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history, color: Color(0xFF868787), size: 40),
            const SizedBox(height: 12),
            Text(
              'no_recent_trips'.tr(),
              style: const TextStyle(color: Color(0xFF868787)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: trips.length,
      separatorBuilder: (_, __) =>
          const Divider(color: Color(0xFFF1F4F8), height: 1),
      itemBuilder: (context, index) {
        final trip = trips[index];
        return InkWell(
          onTap: () => _selectRecent(trip),
          borderRadius: BorderRadius.circular(8),
          child: RecentTripItem(trip: trip, isPickup: !widget.isDropoff),
        );
      },
    );
  }

  Widget _buildMapView() {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _currentPosition,
            zoom: 14,
          ),
          onMapCreated: (c) => _mapController = c,
          onTap: (latLng) => _setLocation(latLng, source: 'tap'),
          onLongPress: (latLng) => _setLocation(latLng, source: 'tap'),
          zoomControlsEnabled: false,
          markers: _markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
        ),
        Positioned(
          bottom: 6,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              spacing: 7,
              children: [
                GestureDetector(
                  onTap: _isLocating ? null : _getCurrentLocation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isLocating)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF11A0B3),
                            ),
                          )
                        else
                          const Icon(
                            Icons.my_location,
                            color: Color(0xFF11A0B3),
                            size: 16,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          _isLocating
                              ? 'getting_location'.tr()
                              : 'pin_your_location'.tr(),
                          style: const TextStyle(
                            color: Color(0xFF20272A),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildLocationCard(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationCard() {
    final displayName = _placeNameKey != null
        ? _placeNameKey!.tr()
        : _placeName;
    final displayAddress = _placeAddress.isEmpty
        ? 'tap_map_search_current'.tr()
        : _placeAddress;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4F6FA), width: 1),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayAddress,
                  style: const TextStyle(
                    color: Color(0xFF868787),
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AppButton(
        text: widget.isDropoff
            ? 'confirm_dropoff_location_btn'.tr()
            : 'confirm_pickup_location_btn'.tr(),
        onPressed: _pickedLocation == null
            ? null
            : () {
                if (_needsCityValidation && !_isCurrentPickValid) {
                  _showSnack(_validationErrorMessage());
                  return;
                }

                final result = LocationResult(
                  location: _pickedLocation ?? _currentPosition,
                  name: _placeNameKey != null
                      ? _placeNameKey!.tr()
                      : _placeName,
                  address: _placeAddress.isEmpty
                      ? 'tap_map_search_current'.tr()
                      : _placeAddress,
                );
                Navigator.of(context).pop(result);
              },
      ),
    );
  }
}
