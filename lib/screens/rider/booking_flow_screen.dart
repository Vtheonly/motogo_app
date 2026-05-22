import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../providers/map_provider.dart';
import '../../providers/trip_provider.dart';
import '../../models/trip_model.dart';
import '../shared/chat_screen.dart';

class BookingFlowScreen extends StatefulWidget {
  const BookingFlowScreen({super.key});

  @override
  State<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends State<BookingFlowScreen> {
  final _destController = TextEditingController(text: 'Belcourt, Algiers');

  void _showDriverDetailsBottomSheet(TripModel trip) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFF6F6BFF).withOpacity(0.1),
                    child: const Icon(Icons.person, color: Color(0xFF6F6BFF), size: 36),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.driverName ?? 'Ahmed Benali',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          children: [
                            Icon(Icons.star, color: Colors.orange, size: 18),
                            SizedBox(width: 4),
                            Text('4.9 (124 reviews)', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              const Text('Vehicle details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              _buildVehicleDetailTile(Icons.motorcycle, 'Suzuki GSX-R 150', 'Plate: 01294-116-16'),
              _buildVehicleDetailTile(Icons.verified_user, 'Profile Status', 'Verified MotoGo Professional'),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6F6BFF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Navigation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVehicleDetailTile(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6F6BFF)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapProv = Provider.of<MapProvider>(context);
    final tripProv = Provider.of<TripProvider>(context);
    LatLng destinationLatLng = const LatLng(36.7410, 3.0520);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Management'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: mapProv.currentLocation,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.motogo_app',
              ),
              if (tripProv.currentTrip != null) ...[
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: tripProv.currentTrip!.routePoints,
                      color: const Color(0xFF6F6BFF),
                      strokeWidth: 5,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: tripProv.currentTrip!.pickupLatLng,
                      child: const Icon(Icons.circle, color: Colors.blue, size: 16),
                    ),
                    Marker(
                      point: tripProv.currentTrip!.destinationLatLng,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                    ),
                  ],
                ),
              ],
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (tripProv.currentTrip == null) ...[
                    const Text('Where are you heading?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _destController,
                      decoration: InputDecoration(
                        hintText: 'Enter destination',
                        prefixIcon: const Icon(Icons.location_on, color: Color(0xFF6F6BFF)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6F6BFF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        tripProv.requestTrip(
                          pickupName: 'Port d\'Alger',
                          pickupLatLng: mapProv.currentLocation,
                          destinationName: _destController.text,
                          destinationLatLng: destinationLatLng,
                          vehicleType: 'motorcycle',
                          price: 450.00,
                        );
                      },
                      child: const Text('Confirm Match Request', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ] else ...[
                    _buildActiveTripUI(tripProv.currentTrip!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTripUI(TripModel trip) {
    String statusText = 'Scanning dispatch servers...';
    if (trip.status == TripStatus.accepted) statusText = 'Driver En Route';
    if (trip.status == TripStatus.arriving) statusText = 'Driver Outside Terminal!';
    if (trip.status == TripStatus.pickedUp) statusText = 'Transit Mode Engaged';
    if (trip.status == TripStatus.completed) statusText = 'Completed';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(statusText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF6F6BFF))),
                const SizedBox(height: 4),
                Text('Vehicle: ${trip.vehicleType.toUpperCase()}', style: const TextStyle(color: Colors.grey)),
              ],
            ),
            if (trip.driverName != null)
              GestureDetector(
                onTap: () => _showDriverDetailsBottomSheet(trip),
                child: Hero(
                  tag: 'driver_avatar_profile',
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xFF6F6BFF).withOpacity(0.1),
                    child: const Icon(Icons.person, color: Color(0xFF6F6BFF)),
                  ),
                ),
              )
          ],
        ),
        const Divider(height: 24),
        if (trip.driverName != null) ...[
          GestureDetector(
            onTap: () => _showDriverDetailsBottomSheet(trip),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.driverName!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const Text('View verified stats and reviews', style: TextStyle(color: Color(0xFF6F6BFF), fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          tripId: trip.id,
                          receiverId: trip.driverId ?? 'driver_1',
                          receiverName: trip.driverName ?? 'Ahmed Benali',
                        ),
                      ),
                    );
                  },
                  icon: const CircleAvatar(
                    backgroundColor: Color(0xFF6F6BFF),
                    child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            if (trip.status != TripStatus.completed)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Provider.of<TripProvider>(context, listen: false).cancelCurrentTrip();
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Cancel Dispatch', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            if (trip.status == TripStatus.completed)
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Provider.of<TripProvider>(context, listen: false).clearActiveTrip();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F6BFF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Back to Home Screen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}