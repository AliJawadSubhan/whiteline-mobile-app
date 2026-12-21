import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/models/bookings/vehicle_model.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/trip/cancel_ride/confirm_cancellation.dart';
import 'package:customerapp/screens/trip/trip_completed_screen.dart';
import 'package:customerapp/screens/trip/trip_inprogress_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/cancel_button.dart';
import 'package:customerapp/widgets/help_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:customerapp/widgets/driver_rating_badge.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class TripStartedScreen extends StatefulWidget {
  final String bookingId;
  const TripStartedScreen({super.key, required this.bookingId});

  @override
  State<TripStartedScreen> createState() => _TripStartedScreenState();
}

class _TripStartedScreenState extends State<TripStartedScreen> {
  GoogleMapController? _mapController;

  BookingData? _booking;
  bool _isLoading = true;
  String? _errorMessage;

  Timer? _pollingTimer;
  static const Duration _pollingInterval = Duration(seconds: 10);
  String? _lastKnownStatus;

  LatLng _pickupLocation = const LatLng(24.7136, 46.6753);
  LatLng _driverLocation = const LatLng(24.7280, 46.6800);

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = true;
  String? _error;

  double _carRotation = 0;

  BitmapDescriptor? _carMarker;
  BitmapDescriptor? _pickupMarker;

  bool _hasDriverLocation = false;
  bool get _isArrived => _booking?.status == 'arrived';

  @override
  void initState() {
    super.initState();
    _fetchBookingDetails();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _fetchBookingDetails({bool isPolling = false}) async {
    if (!isPolling) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await BookingService().getBookingDetails(
        bookingId: widget.bookingId,
      );

      if (!mounted) return;

      final newBooking = response.data;
      final previousStatus = _lastKnownStatus;

      setState(() {
        _booking = newBooking;
        _isLoading = false;
        _errorMessage = null;
        _lastKnownStatus = newBooking.status;
      });

      if (!isPolling) {
        _pickupLocation = LatLng(
          double.parse(newBooking.pickupLat),
          double.parse(newBooking.pickupLng),
        );

        final driverLat = double.tryParse(
          newBooking.driver?.currentLat?.toString() ?? '',
        );
        final driverLng = double.tryParse(
          newBooking.driver?.currentLong?.toString() ?? '',
        );

        _hasDriverLocation = driverLat != null && driverLng != null;
        if (_hasDriverLocation) {
          _driverLocation = LatLng(driverLat!, driverLng!);
        } else {
          _driverLocation = _pickupLocation;
        }

        await _loadMarkerIcons();
        _startPolling();
      } else {
        final driverLat = double.tryParse(
          newBooking.driver?.currentLat?.toString() ?? '',
        );
        final driverLng = double.tryParse(
          newBooking.driver?.currentLong?.toString() ?? '',
        );

        if (driverLat != null && driverLng != null) {
          final newLoc = LatLng(driverLat, driverLng);
          if (newLoc != _driverLocation || !_hasDriverLocation) {
            setState(() {
              _driverLocation = newLoc;
              _hasDriverLocation = true;
            });
            _initializeMarkers();
            _fetchRealRoute();
          }
        }
      }

      if (isPolling &&
          previousStatus != null &&
          previousStatus != newBooking.status) {
        _handleStatusChange(newBooking.status);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = '${'error_failed_load_booking_details'.tr()}$e';
        _isLoading = false;
      });
    }
  }

  void _refreshMapForArrived() {
    final booking = _booking;
    if (booking == null) return;

    final driverLat = double.tryParse(
      booking.driver?.currentLat?.toString() ?? '',
    );
    final driverLng = double.tryParse(
      booking.driver?.currentLong?.toString() ?? '',
    );

    setState(() {
      if (driverLat != null && driverLng != null) {
        _driverLocation = LatLng(driverLat, driverLng);
        _hasDriverLocation = true;
      } else {
        _driverLocation = _pickupLocation;
        _hasDriverLocation = false;
      }

      _carRotation = 0;
      _initializeMarkers();
      _isLoadingRoute = true;
      _error = null;
    });

    _fetchRealRoute();
  }

  void _initializeMarkers() {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLocation,
        icon:
            _pickupMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'pickup'.tr()),
      ),
    };

    if (_hasDriverLocation) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverLocation,
          icon:
              _carMarker ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          rotation: _carRotation,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          infoWindow: InfoWindow(title: 'your_chauffeur'.tr()),
        ),
      );
    }

    final booking = _booking;
    if (!_hasDriverLocation && booking != null) {
      final dLat = double.tryParse(booking.dropoffLat);
      final dLng = double.tryParse(booking.dropoffLng);
      if (dLat != null && dLng != null) {
        markers.add(
          Marker(
            markerId: const MarkerId('dropoff'),
            position: LatLng(dLat, dLng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(title: 'drop_off'.tr()),
          ),
        );
      }
    }

    _markers = markers;
  }

  Future<void> _fetchRealRoute() async {
    try {
      final booking = _booking;
      if (booking == null) return;

      final LatLng origin = _hasDriverLocation
          ? _driverLocation
          : _pickupLocation;

      LatLng destination = _pickupLocation;
      if (!_hasDriverLocation) {
        final dLat = double.tryParse(booking.dropoffLat);
        final dLng = double.tryParse(booking.dropoffLng);
        if (dLat != null && dLng != null) {
          destination = LatLng(dLat, dLng);
        }
      }

      final response = await http.post(
        Uri.parse('https://routes.googleapis.com/directions/v2:computeRoutes'),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': googleMapsApiKey,
          'X-Goog-FieldMask':
              'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
        },
        body: jsonEncode({
          "origin": {
            "location": {
              "latLng": {
                "latitude": origin.latitude,
                "longitude": origin.longitude,
              },
            },
          },
          "destination": {
            "location": {
              "latLng": {
                "latitude": destination.latitude,
                "longitude": destination.longitude,
              },
            },
          },
          "travelMode": "DRIVE",
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 &&
          data['routes'] != null &&
          (data['routes'] as List).isNotEmpty) {
        final encoded = data['routes'][0]['polyline']['encodedPolyline'];
        final decodedPoints = _decodePolyline(encoded);

        if (decodedPoints.length > 1 && _hasDriverLocation) {
          _carRotation = _calculateBearing(decodedPoints[0], decodedPoints[1]);
        }

        setState(() {
          _routePoints = decodedPoints;
          _polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              points: decodedPoints,
              color: AppTheme.gradientGreenStart,
              width: 3,
              startCap: Cap.roundCap,
              endCap: Cap.roundCap,
              jointType: JointType.round,
            ),
          };
          _initializeMarkers();
          _isLoadingRoute = false;
        });

        _fitBounds();
      } else {
        setState(() {
          _error = 'error_failed_get_route'.tr();
          _isLoadingRoute = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = '${'error_label'.tr()} $e';
        _isLoadingRoute = false;
      });
    }
  }

  void _fitBounds() {
    if (_mapController == null) return;

    final points = <LatLng>[
      if (_routePoints.isNotEmpty) ..._routePoints,
      if (_routePoints.isEmpty) ...[
        _hasDriverLocation ? _driverLocation : _pickupLocation,
        _pickupLocation,
      ],
    ];

    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (final point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.01, minLng - 0.01),
      northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
    );

    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      _fetchBookingDetails(isPolling: true);
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void _handleStatusChange(String newStatus) {
    switch (newStatus) {
      case 'arrived':
        _refreshMapForArrived();
        break;
      case 'in_progress':
      case 'trip_started':
      case 'started':
        _stopPolling();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripInProgressScreen(bookingId: widget.bookingId),
          ),
        );
        break;
      case 'completed':
        _stopPolling();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TripCompletedScreen(
              bookingId: widget.bookingId,
              showRatingPrompt: true,
            ),
          ),
        );
        break;
      case 'cancelled':
        _stopPolling();
        break;
      default:
        break;
    }
  }

  Future<void> _loadMarkerIcons() async {
    _carMarker = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(40, 40)),
      'assets/icons/car-top.png',
    );
    _pickupMarker = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(25, 30)),
      'assets/icons/pin.png',
    );
    _initializeMarkers();
    _fetchRealRoute();
  }

  double _calculateBearing(LatLng start, LatLng end) {
    double startLat = start.latitude * pi / 180;
    double startLng = start.longitude * pi / 180;
    double endLat = end.latitude * pi / 180;
    double endLng = end.longitude * pi / 180;
    double dLng = endLng - startLng;
    double y = sin(dLng) * cos(endLat);
    double x =
        cos(startLat) * sin(endLat) - sin(startLat) * cos(endLat) * cos(dLng);
    double bearing = atan2(y, x);
    return (bearing * 180 / pi + 360) % 360;
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('trip_started'.tr())),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? _buildErrorWidget()
            : _buildContent(),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchBookingDetails,
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final booking = _booking!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                _buildStatus(),
                const SizedBox(height: 24),
                _buildMapCard(),
                const SizedBox(height: 20),
                _buildRouteInfo(booking),
                const SizedBox(height: 16),
                if (booking.driver != null) _buildDriverCard(booking.driver!),
                const SizedBox(height: 12),
                if (booking.vehicle != null) _buildCarCard(booking.vehicle!),
                const SizedBox(height: 16),
                HelpCard(onPressed: () {}, booking: booking),
                const SizedBox(height: 24),
                CancelButton(
                  title: 'cancel_ride'.tr(),
                  onPressed: () => _showCancelSheet(context),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showCancelSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmCancellationSheet(
        bookingId: widget.bookingId,
        onCancelled: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildMapCard() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: _driverLocation,
                zoom: 13,
              ),
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,
              rotateGesturesEnabled: true,
              tiltGesturesEnabled: true,
              mapToolbarEnabled: false,
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
                if (_routePoints.isNotEmpty) _fitBounds();
              },
            ),
            if (_isLoadingRoute)
              Container(
                color: Colors.white.withOpacity(0.8),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.gradientGreenStart,
                  ),
                ),
              ),
            if (_error != null)
              Container(
                color: Colors.white.withOpacity(0.9),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFE74C3C),
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFF868787),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatus() {
    final arrived = _isArrived;

    return Column(
      children: [
        SizedBox(
          width: 43,
          height: 43,
          child: Image.asset(
            "assets/icons/success.png",
            color: AppTheme.gradientGreenStart,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          arrived ? 'chauffeur_arrived'.tr() : 'chauffeur_on_the_way'.tr(),
          style: const TextStyle(
            color: Color(0xFF20272A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          arrived ? 'chauffeur_arrived_msg'.tr() : 'sit_back_relax'.tr(),
          style: const TextStyle(color: Color(0xFF868787), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildRouteInfo(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF11A0B3).withOpacity(0.3),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.gradientGreenStart,
                          width: 3,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey.shade400,
                    ),
                    const Icon(
                      Icons.location_on,
                      color: AppTheme.gradientGreenStart,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'pickup'.tr(),
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            booking.pickupAddress,
                            style: const TextStyle(
                              color: Color(0xFF20272A),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'drop_off'.tr(),
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            booking.dropoffAddress,
                            style: const TextStyle(
                              color: Color(0xFF20272A),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F6FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      booking.vehicleClass.name ?? '',
                      style: const TextStyle(
                        color: AppTheme.gradientGreenStart,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF868787),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                DateTimeFormatter.formatDate(booking.scheduledDatetime),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(Icons.access_time, color: Color(0xFF868787), size: 18),
              const SizedBox(width: 8),
              Text(
                DateTimeFormatter.formatTime(booking.scheduledDatetime),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard(Driver driver) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE4F6FA),
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(driver.profileImage ?? ""),
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.4),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${driver.firstName} ${driver.lastName}',
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                DriverRatingBadge(rating: driver.rating),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _callDriver(driver.phoneNumber ?? ''),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFE4F6FA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone,
                color: AppTheme.gradientGreenStart,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callDriver(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error_open_phone_dialer'.tr())));
    }
  }

  Widget _buildCarCard(Vehicle vehicle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.network(
            vehicle.vehicleFrontPhotoUrl ?? "",
            width: 80,
            height: 50,
            fit: BoxFit.fitWidth,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${vehicle.make} ${vehicle.model}',
                  style: const TextStyle(
                    color: Color(0xFF20272A),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vehicle.color ?? "Black"} - ${vehicle.plateNumber}',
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
    );
  }
}
