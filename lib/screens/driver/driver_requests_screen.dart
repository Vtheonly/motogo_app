import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/trip_provider.dart';
import '../../models/trip_model.dart';
import 'driver_active_trip_screen.dart';

class DriverRequestsScreen extends StatelessWidget {
  const DriverRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tripProv = Provider.of<TripProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Pending Job Offers', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildJobCard(
            context: context,
            tripProv: tripProv,
            jobId: 'offer_1',
            title: 'Ride Match to Sidi M\'Hamed',
            pickup: 'Belcourt Terminal',
            pickupLatLng: const LatLng(36.7538, 3.0588),
            dest: 'Sidi M\'Hamed Market',
            destLatLng: const LatLng(36.7410, 3.0520),
            price: 380.0,
            distance: '1.8 km',
          ),
          _buildJobCard(
            context: context,
            tripProv: tripProv,
            jobId: 'offer_2',
            title: 'Package Delivery Request',
            pickup: 'Place Audin Office',
            pickupLatLng: const LatLng(36.7620, 3.0490),
            dest: 'Port d\'Alger Warehouse',
            destLatLng: const LatLng(36.7538, 3.0588),
            price: 600.0,
            distance: '3.2 km',
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard({
    required BuildContext context,
    required TripProvider tripProv,
    required String jobId,
    required String title,
    required String pickup,
    required LatLng pickupLatLng,
    required String dest,
    required LatLng destLatLng,
    required double price,
    required String distance,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text('${price.toStringAsFixed(0)} DZD', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF6F6BFF))),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(child: Text('Pickup: $pickup', style: const TextStyle(color: Colors.grey, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 12, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(child: Text('Destination: $dest', style: const TextStyle(color: Colors.grey, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Distance: $distance', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6F6BFF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final simulatedTrip = TripModel(
                    id: jobId,
                    riderId: 'rider_abc',
                    driverId: 'driver_me',
                    driverName: 'Kamal Mansouri (You)',
                    driverPhone: '+213550445566',
                    pickupName: pickup,
                    pickupLatLng: pickupLatLng,
                    destinationName: dest,
                    destinationLatLng: destLatLng,
                    status: TripStatus.accepted,
                    price: price,
                    vehicleType: 'motorcycle',
                    timestamp: DateTime.now(),
                    routePoints: [pickupLatLng, destLatLng],
                  );
                  tripProv.acceptJobOffer(simulatedTrip);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DriverActiveTripScreen()),
                  );
                },
                child: const Text('Accept', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}