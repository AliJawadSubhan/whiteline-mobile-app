import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:customerapp/core/api/booking_service.dart';
import 'package:customerapp/main.dart';
import 'package:customerapp/models/bookings/booking_details.dart';
import 'package:customerapp/screens/AppScaffold.dart';
import 'package:customerapp/screens/contact_us_screen.dart';
import 'package:customerapp/screens/trip/cancel_ride/confirm_cancellation.dart';
import 'package:customerapp/screens/trip/trip_completed_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:customerapp/utils/date_formatter.dart';
import 'package:customerapp/widgets/cancel_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:customerapp/widgets/driver_rating_badge.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class TripInProgressScreen extends StatefulWidget {
  final String bookingId;
  const TripInProgressScreen({super.key, required this.bookingId});

  @override
  State<TripInProgressScreen> createState() => _TripInProgressScreenState();
}

class _TripInProgressScreenState extends State<TripInProgressScreen> {
  GoogleMapController? _mapController;

  BookingData? _booking;
  bool _isLoading = true;
  String? _errorMessage;

  Timer? _pollingTimer;
  static const Duration _pollingInterval = Duration(seconds: 10);
  String? _lastKnownStatus;

  LatLng _pickupLocation = const LatLng(24.7136, 46.6753);
  LatLng _dropoffLocation = const LatLng(24.7743, 46.7386);
  LatLng _driverLocation = const LatLng(24.7450, 46.7100);

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  List<LatLng> _routePoints = [];
  bool _isLoadingRoute = true;
  String? _error;

  double _carRotation = 0;

  BitmapDescriptor? _carMarker;
  BitmapDescriptor? _pickupMarker;
  BitmapDescriptor? _dropoffMarker;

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
        _driverLocation = LatLng(
          double.parse(newBooking.driver?.currentLat.toString() ?? "24.7280"),
          double.parse(newBooking.driver?.currentLong.toString() ?? "46.6800"),
        );
        _pickupLocation = LatLng(
          double.parse(newBooking.pickupLat) + 0.1,
          double.parse(newBooking.pickupLng) - 0.1,
        );
        _dropoffLocation = LatLng(
          double.parse(newBooking.dropoffLat),
          double.parse(newBooking.dropoffLng),
        );

        await _loadMarkerIcons();
        _startPolling();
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
        Navigator.pop(context);
        break;

      case 'driver_assigned':
      case 'en_route':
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
    _dropoffMarker = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(25, 30)),
      'assets/icons/pin.png',
    );

    _initializeMarkers();
    _fetchRealRoute();
  }

  void _initializeMarkers() {
    _markers = {
      Marker(
        markerId: const MarkerId('driver'),
        position: _driverLocation,
        icon:
            _carMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        rotation: _carRotation - 90,
        flat: true,
        anchor: const Offset(0.4, 0.4),
        infoWindow: InfoWindow(title: 'your_chauffeur'.tr()),
      ),
      Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLocation,
        icon:
            _pickupMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'pickup'.tr()),
      ),
      Marker(
        markerId: const MarkerId('dropoff'),
        position: _dropoffLocation,
        icon:
            _dropoffMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'drop_off'.tr()),
      ),
    };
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

  Future<void> _fetchRealRoute() async {
    try {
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
                "latitude": _pickupLocation.latitude,
                "longitude": _pickupLocation.longitude,
              },
            },
          },
          "destination": {
            "location": {
              "latLng": {
                "latitude": _dropoffLocation.latitude,
                "longitude": _dropoffLocation.longitude,
              },
            },
          },
          "intermediates": [
            {
              "location": {
                "latLng": {
                  "latitude": _driverLocation.latitude,
                  "longitude": _driverLocation.longitude,
                },
              },
            },
          ],
          "travelMode": "DRIVE",
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        final encoded = data['routes'][0]['polyline']['encodedPolyline'];
        final decodedPoints = _decodePolyline(encoded);
        if (decodedPoints.length > 1) {
          _carRotation = _calculateBearing(decodedPoints[0], decodedPoints[1]);
        }

        setState(() {
          _routePoints = decodedPoints;
          _polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              points: decodedPoints,
              color: const Color(0xFF11A0B3),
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
          _error = '${'error_failed_get_route'.tr()} ${data['status'] ?? ''}';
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

  void _fitBounds() {
    if (_mapController == null || _routePoints.isEmpty) return;

    double minLat = _routePoints.first.latitude;
    double maxLat = _routePoints.first.latitude;
    double minLng = _routePoints.first.longitude;
    double maxLng = _routePoints.first.longitude;

    for (final point in _routePoints) {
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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: Text('trip_in_progress'.tr()),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (builder) => const ContactUsScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 23),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "assets/icons/support.png",
                    width: 16,
                    color: AppTheme.gradientGreenStart,
                  ),
                  Text(
                    'support'.tr(),
                    style: const TextStyle(
                      color: AppTheme.gradientGreenStart,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildMapCard(booking),
                  const SizedBox(height: 16),
                  _buildDriverInfoRow(booking),
                  const SizedBox(height: 16),
                  _buildRouteFareSummary(booking),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          CancelButton(
            title: 'cancel_ride'.tr(),
            onPressed: () => _showCancelSheet(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildMapCard(BookingData booking) {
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
                  child: CircularProgressIndicator(color: Color(0xFF11A0B3)),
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
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'dropoff'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF868787),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      '${booking.dropoffAddress.split(' ').take(3).join(' ')}'
                      '${booking.dropoffAddress.split(' ').length > 3 ? '...' : ''}',
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'pickup'.tr(),
                      style: const TextStyle(
                        color: Color(0xFF868787),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      '${booking.pickupAddress.split(' ').take(3).join(' ')}'
                      '${booking.pickupAddress.split(' ').length > 3 ? '...' : ''}',
                      style: const TextStyle(
                        color: Color(0xFF20272A),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildDriverInfoRow(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F6FA),
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: NetworkImage(
                            booking.driver?.profileImage ?? "",
                          ),
                          fit: BoxFit.cover,
                          alignment: const Alignment(0, -0.4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'your_driver'.tr(),
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${booking.driver?.firstName} ${booking.driver?.lastName}',
                            style: const TextStyle(
                              color: Color(0xFF20272A),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          DriverRatingBadge(rating: booking.driver?.rating),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    booking.vehicleClass.name ?? '',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
                  ),
                  Image.network(
                    booking.vehicle?.vehicleFrontPhotoUrl ?? "",
                    width: 80,
                    height: 60,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => _callDriver(booking.driver?.phoneNumber ?? ""),
                child: Row(
                  children: [
                    const Icon(Icons.phone, color: Color(0xFF11A0B3), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      booking.driver?.phoneNumber ?? "",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: Image.asset("assets/icons/safety.png"),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'safety'.tr(),
                    style: const TextStyle(
                      color: Color(0xFF2ECC71),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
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

  Widget _buildRouteFareSummary(BookingData booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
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
                  Container(width: 1, height: 30, color: Colors.grey.shade400),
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
                            fontWeight: FontWeight.w500,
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
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE4F6FA)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: Color(0xFF868787),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        DateTimeFormatter.formatDate(booking.scheduledDatetime),
                        style: const TextStyle(
                          color: Color(0xFF868787),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Color(0xFF868787),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        DateTimeFormatter.formatTime(booking.scheduledDatetime),
                        style: const TextStyle(
                          color: Color(0xFF868787),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.money, color: Color(0xFF868787), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'fare'.tr(),
                    style: const TextStyle(
                      color: Color(0xFF868787),
                      fontSize: 13,
                      height: 2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    booking.totalFare,
                    style: const TextStyle(
                      color: AppTheme.gradientGreenStart,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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
}
