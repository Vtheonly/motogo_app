import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import '../../providers/trip_provider.dart';
import '../../models/trip_model.dart';
import '../shared/chat_screen.dart';

class DriverActiveTripScreen extends StatelessWidget {
  const DriverActiveTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tripProv = Provider.of<TripProvider>(context);
    final trip = tripProv.currentTrip;

    if (trip == null) {
      return const Scaffold(body: Center(child: Text('No active trip assigned.')));
    }

    String actionButtonLabel = 'Arrive at Pickup';
    if (trip.status == TripStatus.arriving) actionButtonLabel = 'Start Trip';
    if (trip.status == TripStatus.pickedUp) actionButtonLabel = 'Complete Trip';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job In Progress'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: trip.pickupLatLng,
              initialZoom: 14.5,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.motogo_app',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: trip.routePoints,
                    color: const Color(0xFF6F6BFF),
                    strokeWidth: 5,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: trip.pickupLatLng,
                    child: const Icon(Icons.circle, color: Colors.blue, size: 16),
                  ),
                  Marker(
                    point: trip.destinationLatLng,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 28),
                  ),
                ],
              ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CUSTOMER INFO', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(trip.pickupName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                tripId: trip.id,
                                receiverId: 'rider_abc',
                                receiverName: 'Meriem S.',
                              ),
                            ),
                          );
                        },
                        icon: const CircleAvatar(
                          backgroundColor: Color(0xFF6F6BFF),
                          child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 18),
                        ),
                      )
                    ],
                  ),
                  const Divider(height: 32),
                  if (trip.status != TripStatus.completed)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6F6BFF),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        tripProv.advanceTripStatus();
                      },
                      child: Text(
                        actionButtonLabel,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    )
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF19C37A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        tripProv.clearActiveTrip();
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Finish Job & Exit',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}