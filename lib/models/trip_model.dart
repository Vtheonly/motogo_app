import 'package:latlong2/latlong.dart';

enum TripStatus { searching, accepted, arriving, pickedUp, completed, cancelled }

class TripModel {
  final String id;
  final String riderId;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final String pickupName;
  final LatLng pickupLatLng;
  final String destinationName;
  final LatLng destinationLatLng;
  final TripStatus status;
  final double price;
  final String vehicleType;
  final DateTime timestamp;
  final List<LatLng> routePoints;

  TripModel({
    required this.id,
    required this.riderId,
    this.driverId,
    this.driverName,
    this.driverPhone,
    required this.pickupName,
    required this.pickupLatLng,
    required this.destinationName,
    required this.destinationLatLng,
    required this.status,
    required this.price,
    required this.vehicleType,
    required this.timestamp,
    required this.routePoints,
  });

  TripModel copyWith({
    String? id,
    String? riderId,
    String? driverId,
    String? driverName,
    String? driverPhone,
    String? pickupName,
    LatLng? pickupLatLng,
    String? destinationName,
    LatLng? destinationLatLng,
    TripStatus? status,
    double? price,
    String? vehicleType,
    DateTime? timestamp,
    List<LatLng>? routePoints,
  }) {
    return TripModel(
      id: id ?? this.id,
      riderId: riderId ?? this.riderId,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      pickupName: pickupName ?? this.pickupName,
      pickupLatLng: pickupLatLng ?? this.pickupLatLng,
      destinationName: destinationName ?? this.destinationName,
      destinationLatLng: destinationLatLng ?? this.destinationLatLng,
      status: status ?? this.status,
      price: price ?? this.price,
      vehicleType: vehicleType ?? this.vehicleType,
      timestamp: timestamp ?? this.timestamp,
      routePoints: routePoints ?? this.routePoints,
    );
  }
}