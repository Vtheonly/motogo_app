import 'package:latlong2/latlong.dart';

class DriverModel {
  final String id;
  final String name;
  final String phone;
  final LatLng position;
  final double bearing;
  final String vehicleType; // motorcycle, cargo, car
  final String vehiclePlate;
  final double rating;
  final bool isOnline;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.position,
    required this.bearing,
    required this.vehicleType,
    required this.vehiclePlate,
    required this.rating,
    required this.isOnline,
  });

  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    LatLng? position,
    double? bearing,
    String? vehicleType,
    String? vehiclePlate,
    double? rating,
    bool? isOnline,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      position: position ?? this.position,
      bearing: bearing ?? this.bearing,
      vehicleType: vehicleType ?? this.vehicleType,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      rating: rating ?? this.rating,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}