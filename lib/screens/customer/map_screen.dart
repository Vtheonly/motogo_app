import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../widgets/gradient_button.dart';
import '../chat/chat_screen.dart';

// Simulated live driver data
class _SimDriver {
  String name;
  double rating;
  LatLng position;
  String vehicleType;
  bool isOnline;

  _SimDriver({
    required this.name,
    required this.rating,
    required this.position,
    required this.vehicleType,
    this.isOnline = true,
  });
}

class MapScreen extends StatefulWidget {
  final bool isCustomer;

  const MapScreen({super.key, required this.isCustomer});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  LatLng _selectedLocation = const LatLng(AppConstants.defaultLat, AppConstants.defaultLng);
  LatLng? _dropoffLocation;
  bool _pickupConfirmed = false;
  bool _rideRequested = false;
  bool _driverAssigned = false;
  bool _driverArrived = false;
  bool _rideInProgress = false;
  bool _rideCompleted = false;
  _SimDriver? _assignedDriver;
  Timer? _driverMoveTimer;
  Timer? _rideTimer;
  int _rideSeconds = 0;

  final Random _random = Random(42);

  // Simulated live drivers around Algiers center
  late final List<_SimDriver> _liveDrivers;

  @override
  void initState() {
    super.initState();
    _liveDrivers = [
      _SimDriver(name: 'Youcef B.', rating: 4.9, position: const LatLng(36.7558, 3.0618), vehicleType: 'Honda CBR'),
      _SimDriver(name: 'Karim M.', rating: 4.7, position: const LatLng(36.7508, 3.0558), vehicleType: 'Yamaha MT'),
      _SimDriver(name: 'Amine T.', rating: 4.8, position: const LatLng(36.7580, 3.0520), vehicleType: 'Suzuki GSX'),
      _SimDriver(name: 'Sofiane R.', rating: 4.6, position: const LatLng(36.7498, 3.0640), vehicleType: 'Kawasaki Z'),
      _SimDriver(name: 'Mourad D.', rating: 4.5, position: const LatLng(36.7570, 3.0680), vehicleType: 'BMW G310'),
      _SimDriver(name: 'Zakaria L.', rating: 4.9, position: const LatLng(36.7520, 3.0480), vehicleType: 'KTM Duke'),
      _SimDriver(name: 'Rami H.', rating: 4.3, position: const LatLng(36.7600, 3.0550), vehicleType: 'Honda CB'),
    ];

    // Simulate driver movement every 3 seconds
    _driverMoveTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        for (final d in _liveDrivers) {
          if (d == _assignedDriver && _driverAssigned) continue; // Don't move assigned driver randomly
          d.position = LatLng(
            d.position.latitude + (_random.nextDouble() - 0.5) * 0.001,
            d.position.longitude + (_random.nextDouble() - 0.5) * 0.001,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _driverMoveTimer?.cancel();
    _rideTimer?.cancel();
    super.dispose();
  }

  void _confirmPickup() {
    setState(() {
      _pickupConfirmed = true;
      _dropoffLocation = LatLng(
        _selectedLocation.latitude + 0.008,
        _selectedLocation.longitude + 0.005,
      );
    });
  }

  void _requestRide() {
    setState(() {
      _rideRequested = true;
    });

    // Simulate driver accepting in 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      // Pick the nearest driver
      _SimDriver? nearest;
      double minDist = double.infinity;
      for (final d in _liveDrivers) {
        final dist = _distanceBetween(d.position, _selectedLocation);
        if (dist < minDist) {
          minDist = dist;
          nearest = d;
        }
      }
      setState(() {
        _driverAssigned = true;
        _assignedDriver = nearest;
      });

      // Simulate driver arriving in 5 seconds
      _simulateDriverApproach();
    });
  }

  void _simulateDriverApproach() {
    if (_assignedDriver == null) return;
    int steps = 0;
    Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      steps++;
      final startLat = _assignedDriver!.position.latitude;
      final startLng = _assignedDriver!.position.longitude;
      final targetLat = _selectedLocation.latitude;
      final targetLng = _selectedLocation.longitude;

      setState(() {
        _assignedDriver!.position = LatLng(
          startLat + (targetLat - startLat) * 0.25,
          startLng + (targetLng - startLng) * 0.25,
        );
      });

      if (steps >= 6) {
        timer.cancel();
        setState(() {
          _driverArrived = true;
          _assignedDriver!.position = _selectedLocation;
        });
      }
    });
  }

  void _startRide() {
    setState(() {
      _rideInProgress = true;
      _rideSeconds = 0;
    });
    _rideTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _rideSeconds++;
        // Simulate driver moving towards dropoff
        if (_assignedDriver != null && _dropoffLocation != null) {
          final startLat = _assignedDriver!.position.latitude;
          final startLng = _assignedDriver!.position.longitude;
          final targetLat = _dropoffLocation!.latitude;
          final targetLng = _dropoffLocation!.longitude;
          _assignedDriver!.position = LatLng(
            startLat + (targetLat - startLat) * 0.08,
            startLng + (targetLng - startLng) * 0.08,
          );
        }
      });
      if (_rideSeconds >= 12) {
        timer.cancel();
        setState(() {
          _rideInProgress = false;
          _rideCompleted = true;
        });
      }
    });
  }

  double _distanceBetween(LatLng a, LatLng b) {
    return sqrt(pow(a.latitude - b.latitude, 2) + pow(a.longitude - b.longitude, 2));
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  int _estimatePrice() {
    if (_dropoffLocation == null) return 200;
    final dist = _distanceBetween(_selectedLocation, _dropoffLocation!);
    return (dist * 50000 + 200).toInt(); // rough price calc
  }

  Widget _buildBottomSheet() {
    if (_rideCompleted) {
      return _buildCompletedSheet();
    }
    if (_rideInProgress) {
      return _buildRideInProgressSheet();
    }
    if (_driverArrived) {
      return _buildDriverArrivedSheet();
    }
    if (_driverAssigned) {
      return _buildDriverAssignedSheet();
    }
    if (_rideRequested) {
      return _buildSearchingSheet();
    }
    if (_pickupConfirmed) {
      return _buildDropoffSheet();
    }
    return _buildPickupSheet();
  }

  Widget _buildPickupSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Pickup Location',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: AppTheme.successColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${_selectedLocation.latitude.toStringAsFixed(4)}, ${_selectedLocation.longitude.toStringAsFixed(4)}',
                  style: GoogleFonts.poppins(fontSize: 15, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_liveDrivers.length} drivers nearby',
            style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.primaryColor, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          GradientButton(text: 'Confirm Pickup', onPressed: _confirmPickup),
        ],
      ),
    );
  }

  Widget _buildDropoffSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Confirm Your Ride',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),
          // Route visualization
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  const Icon(Icons.circle, size: 10, color: AppTheme.successColor),
                  Container(width: 2, height: 30, color: Colors.grey.withOpacity(0.3)),
                  const Icon(Icons.circle, size: 10, color: AppTheme.errorColor),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pickup: Current Location', style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textPrimary)),
                    const SizedBox(height: 18),
                    Text('Dropoff: Destination', style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textPrimary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Price + ETA
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text('Price', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                    Text('${_estimatePrice()} DZD', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  ],
                ),
                Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.3)),
                Column(
                  children: [
                    Text('ETA', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                    Text('3-5 min', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  ],
                ),
                Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.3)),
                Column(
                  children: [
                    Text('Payment', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                    Text('Cash', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(text: 'Request Ride', onPressed: _requestRide, icon: Icons.two_wheeler_rounded),
        ],
      ),
    );
  }

  Widget _buildSearchingSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          const CircularProgressIndicator(color: AppTheme.primaryColor),
          const SizedBox(height: 20),
          Text(
            'Looking for a driver...',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we find the best match',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDriverAssignedSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                child: const Icon(Icons.person, color: AppTheme.primaryColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _assignedDriver?.name ?? 'Driver',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          '${_assignedDriver?.rating ?? 4.5}',
                          style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _assignedDriver?.vehicleType ?? 'Motorcycle',
                          style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(orderId: 'demo_ride', driverName: _assignedDriver?.name ?? 'Driver'),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.two_wheeler_rounded, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Driver is on the way...',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverArrivedSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: AppTheme.successColor),
                const SizedBox(width: 8),
                Text(
                  '${_assignedDriver?.name} has arrived!',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.successColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(orderId: 'demo_ride', driverName: _assignedDriver?.name ?? 'Driver'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.primaryColor),
                  label: Text('Chat', style: GoogleFonts.poppins(color: AppTheme.primaryColor, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.primaryColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GradientButton(text: 'Start Ride', onPressed: _startRide),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRideInProgressSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ride In Progress',
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text('Time', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                  Text(_formatDuration(_rideSeconds), style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                ],
              ),
              Column(
                children: [
                  Text('Price', style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textSecondary)),
                  Text('${_estimatePrice()} DZD', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: _rideSeconds / 12,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
            borderRadius: BorderRadius.circular(8),
            minHeight: 6,
          ),
          const SizedBox(height: 12),
          Text(
            'Heading to destination...',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedSheet() {
    return _BottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, color: AppTheme.successColor, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            'Ride Completed!',
            style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Total: ${_estimatePrice()} DZD',
            style: GoogleFonts.poppins(fontSize: 18, color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Duration: ${_formatDuration(12)}',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              return GestureDetector(
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    i < 4 ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 36,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: 'Done',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: AppConstants.defaultZoom,
              onPositionChanged: (position, hasGesture) {
                if (hasGesture && position.center != null && !_pickupConfirmed) {
                  setState(() {
                    _selectedLocation = position.center!;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.motogo.app',
              ),
              MarkerLayer(
                markers: [
                  // Current location / pickup pin
                  Marker(
                    point: _selectedLocation,
                    width: 50,
                    height: 50,
                    child: const Icon(Icons.location_on, color: AppTheme.primaryColor, size: 40),
                  ),
                  // Dropoff pin
                  if (_dropoffLocation != null)
                    Marker(
                      point: _dropoffLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.flag_rounded, color: AppTheme.errorColor, size: 36),
                    ),
                  // Live drivers
                  ..._liveDrivers.map((d) {
                    final isAssigned = d == _assignedDriver;
                    return Marker(
                      point: d.position,
                      width: isAssigned ? 60 : 46,
                      height: isAssigned ? 60 : 46,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isAssigned ? AppTheme.primaryColor : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isAssigned ? Colors.white : AppTheme.primaryColor,
                            width: isAssigned ? 3 : 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (isAssigned ? AppTheme.primaryColor : Colors.black).withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.two_wheeler_rounded,
                          color: isAssigned ? Colors.white : AppTheme.primaryColor,
                          size: isAssigned ? 28 : 20,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // Back Button & Search Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (!_rideRequested)
                    Expanded(
                      child: Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: AppTheme.textSecondary),
                            const SizedBox(width: 8),
                            Text(
                              'Search location...',
                              style: GoogleFonts.poppins(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Driver count badge
          if (!_rideRequested)
            Positioned(
              top: 100,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.successColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_liveDrivers.length} online',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom Sheet
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomSheet(),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetContainer extends StatelessWidget {
  final Widget child;
  const _BottomSheetContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: child,
    );
  }
}
